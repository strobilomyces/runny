defmodule Runny.Repo.Migrations.CreateActivities do
  use Ecto.Migration

  def change do
    create table(:activities) do
      add :type, :string
      add :start_time, :utc_datetime
      add :end_time, :utc_datetime
      add :distance, :float
      add :notes, :text
      add :data_file, :string
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:activities, [:user_id])
  end
end
