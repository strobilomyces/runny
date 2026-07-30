defmodule Runny.Repo.Migrations.CreateActivityPhotos do
  use Ecto.Migration

  def change do
    create table(:activity_photos) do
      add :photo_filename, :string
      add :caption, :text
      add :activity_id, references(:activities, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:activity_photos, [:activity_id])
  end
end
