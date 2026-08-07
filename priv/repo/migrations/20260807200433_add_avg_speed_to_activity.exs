defmodule Runny.Repo.Migrations.AddAvgSpeedToActivity do
  use Ecto.Migration

  def change do
    alter table("activities") do
      add :avg_speed, :float
    end
  end
end
