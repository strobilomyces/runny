defmodule RunnyWeb.ActivityLive.Show do
  use RunnyWeb, :live_view

  alias Runny.Activities

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Activity {@activity.id}
        <:subtitle>This is a activity record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/activities"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/activities/#{@activity}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit activity
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Type">{@activity.type}</:item>
        <:item title="Start time">{@activity.start_time}</:item>
        <:item title="End time">{@activity.end_time}</:item>
        <:item title="Distance">{@activity.distance}</:item>
        <:item title="Notes">{@activity.notes}</:item>
        <:item title="Data file">{@activity.data_file}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Activities.subscribe_activities(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Activity")
     |> assign(:activity, Activities.get_activity!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %Runny.Activities.Activity{id: id} = activity},
        %{assigns: %{activity: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :activity, activity)}
  end

  def handle_info(
        {:deleted, %Runny.Activities.Activity{id: id}},
        %{assigns: %{activity: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current activity was deleted.")
     |> push_navigate(to: ~p"/activities")}
  end

  def handle_info({type, %Runny.Activities.Activity{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
