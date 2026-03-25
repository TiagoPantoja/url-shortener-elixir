defmodule UrlShortener.Analytics.Cache do
  @moduledoc """
  Wrapper para o ETS. Mantém o mapeamento hash -> original_url em memória.
  Isso evita gargalos no PostgreSQL durante redirecionamentos.
  """

  @table_name :links_cache

  def init do
    :ets.new(@table_name, [:set, :public, :named_table, read_concurrency: true])
  end

  def put(hash, link_id, original_url) do
    :ets.insert(@table_name, {hash, link_id, original_url})
  end

  def get(hash) do
    case :ets.lookup(@table_name, hash) do
      [{^hash, link_id, original_url}] -> {link_id, original_url}
      [] -> nil
    end
  end
end
