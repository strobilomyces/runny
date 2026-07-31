defmodule RunnyWeb.ActivityLive.Index do
  use RunnyWeb, :live_view

  alias Runny.Activities

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Activities
        <:actions>
          <.button variant="primary" navigate={~p"/activities/new"}>
            <.icon name="hero-plus" /> New Activity
          </.button>
        </:actions>
      </.header>

      <.table
        id="activities"
        rows={@streams.activities}
        row_click={fn {_id, activity} -> JS.navigate(~p"/activities/#{activity}") end}
      >
        <:col :let={{_id, activity}} label="Type">{activity.type}</:col>
        <:col :let={{_id, activity}} label="Start time">{activity.start_time}</:col>
        <:col :let={{_id, activity}} label="End time">{activity.end_time}</:col>
        <:col :let={{_id, activity}} label="Distance">{activity.distance}</:col>
        <:col :let={{_id, activity}} label="Notes">{activity.notes}</:col>
        <:col :let={{_id, activity}} label="Data file">{activity.data_file}</:col>
        <:action :let={{_id, activity}}>
          <div class="sr-only">
            <.link navigate={~p"/activities/#{activity}"}>Show</.link>
          </div>
          <.link navigate={~p"/activities/#{activity}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, activity}}>
          <.link
            phx-click={JS.push("delete", value: %{id: activity.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Activities.subscribe_activities(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Activities")
     |> stream(:activities, list_activities(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    activity = Activities.get_activity!(socket.assigns.current_scope, id)

    env = Application.get_env(:runny, :env)

    file_to_delete =
      if env == :dev || env == :test do
        Path.join("priv/static/", activity.data_file)
      else
        Path.join("/app/", activity.data_file)
      end

    {:ok, _} = Activities.delete_activity(socket.assigns.current_scope, activity)

    # Record deleted, now delete file from disk
    File.rm!(file_to_delete)

    {:noreply, stream_delete(socket, :activities, activity)}
  end

  @impl true
  def handle_info({type, %Runny.Activities.Activity{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply,
     stream(socket, :activities, list_activities(socket.assigns.current_scope), reset: true)}
  end

  defp list_activities(current_scope) do
    Activities.list_activities(current_scope)
  end
end
