defmodule UrlShortener.Analytics.ClickBatcher do
  use GenServer
  require Logger
  alias UrlShortener.Repo
  alias UrlShortener.Analytics.Stat

  @flush_interval 5_000


  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def record_click(link_id) do
    GenServer.cast(__MODULE__, {:record_click, link_id})
  end


  @impl true
  def init(state) do
    schedule_flush()
    {:ok, state}
  end

  @impl true
  def handle_cast({:record_click, link_id}, state) do
    new_state = Map.update(state, link_id, 1, &(&1 + 1))
    {:noreply, new_state}
  end

  @impl true
  def handle_info(:flush, state) when state == %{}, do: {:noreply, state, schedule_flush()}
  def handle_info(:flush, state) do
    flush_to_db(state)
    {:noreply, %{}, schedule_flush()}
  end

  defp schedule_flush do
    Process.send_after(self(), :flush, @flush_interval)
  end

  defp flush_to_db(clicks_map) do
    now = NaiveDateTime.utc_now() |> NaiveDateTime.truncate(:second)

    entries = Enum.map(clicks_map, fn {link_id, count} ->
      %{link_id: link_id, clicks: count, inserted_at: now, updated_at: now}
    end)

    Repo.insert_all(
      Stat,
      entries,
      on_conflict: [inc: [clicks: 1]],
      conflict_target: :link_id
    )

    Logger.info("Flushed metrics for #{map_size(clicks_map)} links.")
  end
end
