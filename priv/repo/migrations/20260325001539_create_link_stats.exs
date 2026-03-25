defmodule UrlShortener.Repo.Migrations.CreateLinkStats do
  use Ecto.Migration

  def change do
    create table(:link_stats, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :link_id, references(:links, type: :binary_id, on_delete: :delete_all), null: false
      add :clicks, :integer, default: 0, null: false

      timestamps()
    end

    create unique_index(:link_stats, [:link_id])
  end
end
