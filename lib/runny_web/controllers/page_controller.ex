defmodule RunnyWeb.PageController do
  use RunnyWeb, :controller
  alias Runny.Activities

  def home(conn, _params) do
    public_activities = Activities.list_public_activities()
    render(conn, :home, activities: public_activities)
  end
end
