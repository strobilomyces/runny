defmodule Runny.Repo.Migrations.AddFieldsToUsers do
  use Ecto.Migration

  def change do
    alter table("users") do
      add :display_name, :string, null: false
      add :role, :string
      add :photo_file, :string
    end

    create unique_index(:users, :display_name)
  end
end
