defmodule UrlShortener.Links do
  @moduledoc """
  O Bounded Context de Links.
  Orquestra as regras de negócio para geração e recuperação de URLs encurtadas.
  """

  import Ecto.Query, warn: false
  alias UrlShortener.Repo
  alias UrlShortener.Links.Link

  @doc """
  Cria um novo link encurtado.
  """
  def create_link(attrs \\ %{}) do
    hash = generate_hash()

    attrs_with_hash =
      attrs
      |> normalize_attrs()
      |> Map.put("hash", hash)

    %Link{}
    |> Link.changeset(attrs_with_hash)
    |> Repo.insert()
  end

  @doc """
  Busca um link específico pelo seu hash.
  Retorna nil se não for encontrado.
  """
  def get_link_by_hash(hash) do
    Repo.get_by(Link, hash: hash)
  end

  defp generate_hash do
    Nanoid.generate(7)
  end

  defp normalize_attrs(attrs) do
    for {key, val} <- attrs, into: %{}, do: {to_string(key), val}
  end
end
