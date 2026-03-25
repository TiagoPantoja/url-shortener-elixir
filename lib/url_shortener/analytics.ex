defmodule UrlShortener.Analytics do
  alias UrlShortener.Analytics.{Cache, ClickBatcher}

  @doc """
  Registra um clique assincronamente usando o GenServer.
  """
  def track_click(link_id) do
    ClickBatcher.record_click(link_id)
  end

  @doc """
  Salva um link no cache em memória.
  """
  def cache_link(hash, link_id, original_url) do
    Cache.put(hash, original_url)
  end

  @doc """
  Busca um link no cache.
  """
  def get_cached_url(hash) do
    Cache.get(hash)
  end
end
