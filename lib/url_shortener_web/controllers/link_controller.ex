defmodule UrlShortenerWeb.LinkController do
  use UrlShortenerWeb, :controller

  alias UrlShortener.{Links, Analytics}

  # Delega erros genéricos (ex: changeset inválido) para o Fallback padrão do Phoenix
  action_fallback UrlShortenerWeb.FallbackController

  @doc """
  Endpoint para criar um novo link encurtado.
  Recebe: {"original_url": "https://exemplo.com"}
  """
  def create(conn, %{"original_url" => original_url}) do
    with {:ok, link} <- Links.create_link(%{"original_url" => original_url}) do

      Analytics.cache_link(link.hash, link.id, link.original_url)

      base_url = UrlShortenerWeb.Endpoint.url()
      path = ~p"/#{link.hash}"
      short_url = base_url <> path

      conn
      |> put_status(:created)
      |> json(%{
        data: %{
          hash: link.hash,
          original_url: link.original_url,
          short_url: short_url
        }
      })
    end
  end

  @doc """
  Endpoint de redirecionamento.
  Acessado via: GET /v9kL2aP
  """
  def show(conn, %{"hash" => hash}) do
    case resolve_url(hash) do
      nil ->
        conn |> put_status(:not_found) |> json(%{error: "Link não encontrado"})

      {link_id, original_url} ->
        Analytics.track_click(link_id)

        redirect(conn, external: original_url)
    end
  end


  defp resolve_url(hash) do
    case Analytics.get_cached_url(hash) do
      {link_id, original_url} ->
        {link_id, original_url}

      nil ->
        case Links.get_link_by_hash(hash) do
          nil -> nil
          link ->
            Analytics.cache_link(link.hash, link.id, link.original_url)
            {link.id, link.original_url}
        end
    end
  end
end
