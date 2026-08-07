defmodule Runny.Segments.GeoUtils do
  @semicircles_factor 180 / 2_147_483_648

  def to_wgs84(nil, _), do: nil
  def to_wgs84(_, nil), do: nil

  def to_wgs84(lat_str, lng_str) do
    lat = String.to_integer(to_string(lat_str)) * @semicircles_factor
    lng = String.to_integer(to_string(lng_str)) * @semicircles_factor

    point = %Geo.Point{coordinates: {lng, lat}, srid: 4326}

    Geo.JSON.encode!(point)
  end
end
