defmodule UrlShortener.Analytics.Stat do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "link_stats" do
    field :clicks, :integer, default: 0
    field :link_id, :binary_id

    timestamps()
  end

  def changeset(stat, attrs) do
    stat
    |> cast(attrs, [:clicks, :link_id])
    |> validate_required([:clicks, :link_id])
    |> unique_constraint(:link_id)
  end
end
