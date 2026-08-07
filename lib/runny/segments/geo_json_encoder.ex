defmodule Runny.Segments.GeoJsonEncoder do
  @doc """
  Transforms a list of database trackpoints into a valid GeoJSON FeatureCollection.
  """
  def to_feature_collection(trackpoints) when is_list(trackpoints) do
    coordinates = Enum.map(trackpoints, fn pt -> [pt.lng, pt.lat] end)
    heart_rates = Enum.map(trackpoints, fn pt -> pt.hr end)
    speeds = Enum.map(trackpoints, fn pt -> pt.speed end)
    timestamps = Enum.map(trackpoints, fn pt -> DateTime.to_iso8601(pt.timestamp) end)

    %{
      "type" => "FeatureCollection",
      "features" => [
        %{
          "type" => "Feature",
          "geometry" => %{
            "type" => "LineString",
            "coordinates" => coordinates
          },
          "properties" => %{
            "coordinate_properties" => %{
              "heart_rate" => heart_rates,
              "speed" => speeds,
              "timestamp" => timestamps
            }
          }
        }
      ]
    }
  end
end
