defmodule RunnyWeb.PageController do
  use RunnyWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
