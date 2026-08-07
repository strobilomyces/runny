defmodule Runny.Segments.LapSegment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "lap_segments" do
    field :lap_index, :integer
    field :total_distance, :float
    field :total_elapsed_time, :float
    field :avg_heart_rate, :integer
    field :max_heart_rate, :integer
    field :avg_power, :integer
    field :start_time, :utc_datetime

    belongs_to :activity, Runny.Activities.Activity
    has_many :trackpoints, Runny.Segments.Trackpoint

    timestamps()
  end

  def changeset(lap_segment, attrs) do
    lap_segment
    |> cast(attrs, [
      :lap_index,
      :total_distance,
      :total_elapsed_time,
      :avg_heart_rate,
      :max_heart_rate,
      :avg_power,
      :start_time,
      :activity_id
    ])
    |> validate_required([:lap_index, :start_time, :activity_id])
  end
end
