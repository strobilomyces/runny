defmodule RunnyWeb.ActivityLive.Show do
  use RunnyWeb, :live_view

  alias Runny.Activities

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@activity.type}
        <:subtitle>{Calendar.strftime(@activity.start_time, "%Y-%m-%d at %H:%M:%S")}</:subtitle>
        <:actions>
          <.button navigate={~p"/activities"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/activities/#{@activity}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit activity
          </.button>
        </:actions>
      </.header>

      <div class="my-4 max-w-xl grid grid-cols-3 gap-8">
        <div>
          <div>Distance</div>
          {Float.round(@activity.total_distance / 1000, 2)} km
        </div>

        <div>
          <div>Pace</div>
          {ms_to_pace(@activity.avg_speed)}/km
        </div>

        <div>
          <div>Time</div>
          {format_seconds(@activity.total_timer_time)}
        </div>
      </div>

      <div class="my-4 w-fit">
        <div
          id="activity-route-map"
          phx-hook="ActivityMapHook"
          data-geojson-url={~p"/api/activities/#{@activity.id}/geojson"}
          class="w-[768px] h-[768px] bg-gray-100 shadow-sm overflow-hidden relative"
        >
          <div class="absolute inset-0 flex items-center justify-center bg-gray-50 bg-opacity-70 z-10 map-loader">
            <span class="text-sm font-medium text-gray-500 animate-pulse">Initializing map coordinates...</span>
          </div>
        </div>
      </div>

      <div class="mt-8 max-w-3xl">
        <h3 class="text-base font-semibold leading-7 text-gray-900">Lap Segments</h3>

        <p :if={Enum.empty?(@activity.lap_segments)} class="mt-2 text-sm text-gray-500">
          No lap segments or performance splits recorded for this activity.
          The background file parser might still be processing.
        </p>

        <div
          :if={not Enum.empty?(@activity.lap_segments)}
          class="mt-4 overflow-x-auto border border-gray-200 rounded-lg"
        >
          <table class="min-w-full divide-y divide-gray-300 bg-white text-left text-sm text-gray-500">
            <thead class="bg-gray-50 text-xs font-semibold uppercase tracking-wider text-gray-700">
              <tr>
                <th scope="col" class="px-6 py-3">Lap</th>
                <th scope="col" class="px-6 py-3">Distance</th>
                <th scope="col" class="px-6 py-3">Time</th>
                <th scope="col" class="px-6 py-3">Avg HR</th>
                <th scope="col" class="px-6 py-3">Max HR</th>
                <th scope="col" class="px-6 py-3">Avg Power</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
              <tr :for={lap <- @activity.lap_segments} class="hover:bg-gray-50">
                <td class="px-6 py-4 font-medium text-gray-900">{lap.lap_index + 1}</td>
                <td class="px-6 py-4">{Float.round(lap.total_distance / 1000, 2)} km</td>
                <td class="px-6 py-4">{format_seconds(lap.total_elapsed_time)}</td>
                <td class="px-6 py-4">{lap.avg_heart_rate || "-"} bpm</td>
                <td class="px-6 py-4">{lap.max_heart_rate || "-"} bpm</td>
                <td class="px-6 py-4">{lap.avg_power || "-"} W</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <.list>
        <:item title="Notes">{@activity.notes}</:item>
        <:item title="Total Ascent">{@activity.total_ascent} m</:item>
        <:item title="Total Descent">{@activity.total_descent} m</:item>

        <:item title="Avg Heart Rate">{@activity.avg_heart_rate} bpm</:item>
        <:item title="Max Heart Rate">{@activity.max_heart_rate} bpm</:item>
        <:item title="Min Heart Rate">{@activity.min_heart_rate} bpm</:item>

        <:item title="Device Make">{String.capitalize(@activity.device_manufacturer)}</:item>
        <:item title="Device Model">{String.capitalize(@activity.device_model)}</:item>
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
        {:updated, %Runny.Activities.Activity{id: id}},
        %{assigns: %{activity: %{id: id}}} = socket
      ) do
    updated_activity = Activities.get_activity!(socket.assigns.current_scope, id)
    {:noreply, assign(socket, :activity, updated_activity)}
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

  ## Time formatting utility functions
  defp format_seconds(nil), do: "-"

  defp format_seconds(seconds) when is_binary(seconds) do
    case Float.parse(seconds) do
      {float, _} -> format_seconds(float)
      :error -> "-"
    end
  end

  defp format_seconds(seconds) do
    total_secs = trunc(seconds)
    hours = div(total_secs, 3600)
    rem_secs = rem(total_secs, 3600)
    minutes = div(rem_secs, 60)
    secs = rem(rem_secs, 60)

    cond do
      hours > 0 ->
        # Formats to H:MM:SS (e.g., 1:05:23)
        "#{hours}h #{String.pad_leading(to_string(minutes), 2, "0")}m #{String.pad_leading(to_string(secs), 2, "0")}s"

      true ->
        # Formats to MM:SS (e.g., 05:19)
        "#{String.pad_leading(to_string(minutes), 2, "0")}m #{String.pad_leading(to_string(secs), 2, "0")}s"
    end
  end

  def ms_to_pace(ms) when ms > 0 do
    kmh = ms * 3.6

    total_minutes = 60.0 / kmh

    minutes = trunc(total_minutes)

    seconds = trunc((total_minutes - minutes) * 60)

    "#{minutes}:#{seconds}"
  end
end
