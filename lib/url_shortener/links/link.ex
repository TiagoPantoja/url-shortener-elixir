defmodule UrlShortener.Links.Link do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "links" do
    field :original_url, :string
    field :hash, :string

    timestamps()
  end

  @doc false
  def changeset(link, attrs) do
    link
    |> cast(attrs, [:original_url, :hash])
    |> validate_required([:original_url, :hash])
    |> validate_url(:original_url)
    |> unique_constraint(:hash)
  end

  defp validate_url(changeset, field) do
    validate_change(changeset, field, fn current_field, value ->
      case URI.parse(value) do
        %URI{scheme: scheme, host: host} when not is_nil(scheme) and not is_nil(host) ->
          []
        _ ->
          [{current_field, "não é uma URL válida"}]
      end
    end)
  end
end
