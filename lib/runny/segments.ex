defmodule Runny.Segments do
  import Ecto.Query
  alias Runny.Repo
  alias Runny.Segments.Trackpoint

  def get_activity_geojson(activity_id) do
    # Fetch all trackpoints grouped under the parent activity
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

    # 1. Compile the continuous path line array coordinates
    line_coordinates = Enum.map(points, fn pt -> [pt.lng, pt.lat] end)

    # 2. Extract specific milestone points where lap changes occur
    lap_markers =
      points
      |> Enum.chunk_by(& &1.lap_index)
      # The start of lap 0 is the start of the run; we want loop cut points
      |> Enum.drop(1)
      |> Enum.map(fn chunk ->
        first_pt = List.first(chunk)

        %{
          "type" => "Feature",
          "geometry" => %{"type" => "Point", "coordinates" => [first_pt.lng, first_pt.lat]},
          "properties" => %{"type" => "lap", "index" => first_pt.lap_index + 1}
        }
      end)

    # Assemble into a unified dictionary block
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
end
