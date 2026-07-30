defmodule Runny.Repo.Migrations.CreateGearItems do
  use Ecto.Migration

  def change do
    create table(:gear_items) do
      add :name, :string
      add :brand, :string
      add :model, :string
      add :color, :string
      add :picture, :string
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:gear_items, [:user_id])
  end
end
