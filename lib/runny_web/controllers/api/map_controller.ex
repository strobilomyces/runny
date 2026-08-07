# lib/runny_web/controllers/api/map_controller.ex
defmodule RunnyWeb.Api.MapController do
  use RunnyWeb, :controller
  alias Runny.Segments

  def activity_geojson(conn, %{"activity_id" => activity_id}) do
    geojson = Segments.get_activity_geojson(String.to_integer(activity_id))
    json(conn, geojson)
  end
end
