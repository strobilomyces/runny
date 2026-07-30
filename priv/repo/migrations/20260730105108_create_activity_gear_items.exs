defmodule Runny.Repo.Migrations.CreateActivityGearItems do
  use Ecto.Migration

  def change do
    create table("activity_gear_items") do
      add :activity_id, references(:activities, on_delete: :delete_all)
      add :gear_item_id, references(:gear_items, on_delete: :delete_all)
    end

    create unique_index(:activity_gear_items, [:activity_id, :gear_item_id])
  end
end
