defmodule Runny.Repo.Migrations.CreateLapsAndTrackpoints do
  use Ecto.Migration

  def change do
    create table(:lap_segments) do
      # References your existing integer-based primary key
      add :activity_id, references(:activities, on_delete: :delete_all), null: false
      add :lap_index, :integer, null: false
      # in meters
      add :total_distance, :float
      # in seconds
      add :total_elapsed_time, :float
      # bpm
      add :avg_heart_rate, :integer
      add :max_heart_rate, :integer
      # watts
      add :avg_power, :integer
      add :start_time, :utc_datetime, null: false

      timestamps()
    end

    create index(:lap_segments, [:activity_id])

    create table(:trackpoints) do
      add :lap_segment_id, references(:lap_segments, on_delete: :delete_all), null: false
      add :timestamp, :utc_datetime, null: false
      add :heart_rate, :integer
      add :speed, :float
      add :distance_offset, :float

      # PostGIS Geography data type tracking coordinates as a physical Point using standard WGS 84
      add :geom, :geography, options: "Point,4326"
    end

    create index(:trackpoints, [:lap_segment_id])
    # Spatial index for fast geographical map queries
    create index(:trackpoints, [:geom], using: :gist)
  end
end
