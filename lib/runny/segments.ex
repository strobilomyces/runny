defmodule Runny.Segments do
  import Ecto.Query
  alias Runny.Repo

  alias Runny.Segments.LapSegment
  alias Runny.Segments.Trackpoint

  def get_activity_geojson(activity_id) do
    query =
      from t in Trackpoint,
        join: l in assoc(t, :lap_segment),
        where: l.activity_id == ^activity_id,
        where: not is_nil(t.geom),
        order_by: [asc: t.timestamp],
        select: %{
          lng: fragment("ST_X(?::geometry)", t.geom),
          lat: fragment("ST_Y(?::geometry)", t.geom),
          lap_index: l.lap_index
        }

    points = Repo.all(query)

    line_coordinates = Enum.map(points, fn pt -> [pt.lng, pt.lat] end)

    lap_markers =
      points
      |> Enum.chunk_by(& &1.lap_index)
      |> Enum.drop(1)
      |> Enum.map(fn chunk ->
        first_pt = List.first(chunk)

        %{
          "type" => "Feature",
          "geometry" => %{"type" => "Point", "coordinates" => [first_pt.lng, first_pt.lat]},
          "properties" => %{"type" => "lap", "index" => first_pt.lap_index + 1}
        }
      end)

    %{
      "type" => "FeatureCollection",
      "features" =>
        [
          %{
            "type" => "Feature",
            "geometry" => %{
              "type" => "LineString",
              "coordinates" => line_coordinates
            },
            "properties" => %{"type" => "route_path"}
          }
        ] ++ lap_markers
    }
  end

  @doc """
  Fetches trackpoints for a specific LapSegment.
  Returns chronological points with elapsed minutes from the start of this specific lap.
  """
  def get_lap_heart_rate_profile(lap_segment_id) do
    trackpoints =
      Trackpoint
      |> where(lap_segment_id: ^lap_segment_id)
      |> where([t], not is_nil(t.heart_rate))
      |> order_by(asc: :timestamp)
      |> select([t], %{
        timestamp: t.timestamp,
        heart_rate: t.heart_rate,
        distance_offset: t.distance_offset
      })
      |> Repo.all()

    case trackpoints do
      [] ->
        []

      [first_point | _] ->
        lap_start_time = first_point.timestamp
        initial_distance = first_point.distance_offset || 0.0

        Enum.map(trackpoints, fn point ->
          elapsed_seconds = DateTime.diff(point.timestamp, lap_start_time)
          relative_distance_meters = (point.distance_offset || 0.0) - initial_distance

          %{
            elapsed_minutes: Float.round(elapsed_seconds / 60, 2),
            heart_rate: point.heart_rate,
            distance_km: Float.round(relative_distance_meters / 1000.0, 2)
          }
        end)
    end
  end

  @doc """
  Fetches all trackpoints for a specific Activity by joining through lap segments.
  Returns chronological points with elapsed minutes and cumulative distance (km).
  """
  def get_activity_heart_rate_profile(activity_id) do
    trackpoints =
      Trackpoint
      # Join through your intermediate lap_segments schema
      |> join(:inner, [t], l in LapSegment, on: t.lap_segment_id == l.id)
      # Filter trackpoints by the parent activity
      |> where([t, l], l.activity_id == ^activity_id)
      # Skip trackpoints without valid heart rate records
      |> where([t, l], not is_nil(t.heart_rate))
      # Order continuously across the entire workout timeline
      |> order_by([t, l], asc: t.timestamp)
      # Fetch heart rate and distance fields
      |> select([t, l], %{
        timestamp: t.timestamp,
        heart_rate: t.heart_rate,
        distance_offset: t.distance_offset
      })
      |> Repo.all()

    case trackpoints do
      [] ->
        []

      [first_point | _] ->
        activity_start_time = first_point.timestamp

        Enum.map(trackpoints, fn point ->
          # Calculate elapsed time from the very beginning of the run
          elapsed_seconds = DateTime.diff(point.timestamp, activity_start_time)

          # Convert the continuous distance offset from meters to kilometers
          distance_km = if point.distance_offset, do: point.distance_offset / 1000.0, else: 0.0

          %{
            elapsed_minutes: Float.round(elapsed_seconds / 60, 2),
            heart_rate: point.heart_rate,
            distance_km: Float.round(distance_km, 2)
          }
        end)
    end
  end
end
