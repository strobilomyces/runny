defmodule Runny.Repo.Migrations.ChangeActivityFields do
  use Ecto.Migration

  def change do
    alter table(:activities) do
      remove :distance, :float
      add :total_distance, :float

      add :total_timer_time, :float
      add :total_elapsed_time, :float

      add :total_ascent, :float
      add :total_descent, :float

      add :device_manufacturer, :string
      add :device_model, :string

      add :avg_heart_rate, :integer
      add :max_heart_rate, :integer
      add :min_heart_rate, :integer
    end
  end
end
