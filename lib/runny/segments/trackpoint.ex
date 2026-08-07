defmodule Runny.Segments.Trackpoint do
  use Ecto.Schema
  import Ecto.Changeset

  schema "trackpoints" do
    field :timestamp, :utc_datetime
    field :heart_rate, :integer
    field :speed, :float
    field :distance_offset, :float
    # Native wrapper for spatial coordinate structs
    field :geom, Geo.PostGIS.Geometry

    belongs_to :lap_segment, Runny.Segments.LapSegment
  end

  def changeset(trackpoint, attrs) do
    trackpoint
    |> cast(attrs, [:timestamp, :heart_rate, :speed, :distance_offset, :geom, :lap_segment_id])
    |> validate_required([:timestamp, :lap_segment_id])
  end
end
