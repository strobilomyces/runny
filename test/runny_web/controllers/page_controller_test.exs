defmodule RunnyWeb.PageControllerTest do
  use RunnyWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Feed"
  end
end
