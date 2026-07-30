defmodule Runny.ActivityPhotos.ActivityPhoto do
  use Ecto.Schema
  import Ecto.Changeset

  schema "activity_photos" do
    field :photo_filename, :string
    field :caption, :string
    field :activity_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(activity_photo, attrs) do
    activity_photo
    |> cast(attrs, [:photo_filename, :caption])
    |> validate_required([:photo_filename, :caption])
  end
end
