defmodule RunnyWeb.ActivityLive.Show do
  use RunnyWeb, :live_view

  alias Runny.Activities

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="grid gap-2">
        <div class="flex gap-2 text-md font-bold">
          <div>{@activity.user.display_name}</div>

          <div>&ndash;</div>

          <div>{@activity.type}</div>
        </div>

        <div class="flex gap-2 text-sm">
          <div>
            {Calendar.strftime(@activity.start_time, "%Y-%m-%d at %H:%M:%S")}
          </div>

          <div>&ndash;</div>

          <div>{@activity.device_model}</div>
        </div>
      </div>

      <div class="my-6 max-w-xl grid grid-cols-3 gap-8">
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
          phx-update="ignore"
          data-geojson-url={~p"/api/activities/#{@activity.id}/geojson"}
          class="w-[768px] h-[768px] bg-gray-100 shadow-sm overflow-hidden relative"
        >
          <div class="absolute inset-0 flex items-center justify-center bg-gray-50 bg-opacity-70 z-10 map-loader">
            <span class="text-sm font-medium text-gray-500 animate-pulse">Initializing map coordinates...</span>
          </div>
        </div>
      </div>

      <div class="mt-8 w-full flex gap-8">
        <div class="mt-8 max-w-xl max-h-96 overflow-y-scroll">
          <p :if={Enum.empty?(@activity.lap_segments)} class="mt-2 text-sm text-gray-500">
            No lap segments or performance splits recorded for this activity.
            The background file parser might still be processing.
          </p>

          <div
            :if={not Enum.empty?(@activity.lap_segments)}
            class="mt-4 overflow-x-auto border border-gray-200 shadow-sm"
          >
            <table class="max-w-xl min-w-full divide-y divide-gray-300 bg-white text-left text-sm text-gray-500">
              <thead class="bg-gray-50 text-xs font-semibold uppercase tracking-wider text-gray-700">
                <tr>
                  <th scope="col" class="px-6 py-3">Lap</th>
                  <th scope="col" class="px-6 py-3">Distance</th>
                  <th scope="col" class="px-6 py-3">Time</th>
                  <th scope="col" class="px-6 py-3">Avg Power</th>
                </tr>
              </thead>
              <tbody class="divide-y divide-gray-200">
                <tr
                  :for={lap <- @activity.lap_segments}
                  phx-click="select_lap"
                  phx-value-lap_id={lap.id}
                  class={[
                    "cursor-pointer transition-colors",
                    if(@selected_lap_id == lap.id,
                      do: "bg-red-50 hover:bg-red-100 font-medium",
                      else: "hover:bg-gray-50"
                    )
                  ]}
                >
                  <td class="px-6 py-4 font-medium text-gray-900">
                    {lap.lap_index + 1}
                  </td>
                  <td class="px-6 py-4">{Float.round(lap.total_distance / 1000, 2)} km</td>
                  <td class="px-6 py-4">{format_seconds(lap.total_elapsed_time)}</td>
                  <td class="px-6 py-4">{lap.avg_power || "-"} W</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <div class="w-full h-fit max-w-6xl p-6 shadow-md">
          <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between mb-4 gap-4">
            <h2 class="text-xl font-semibold text-slate-800">Heart Rate Analysis</h2>

            <!-- Custom Metrics Legend Bar -->
            <div class="flex items-center gap-6 text-sm font-medium text-slate-600 bg-white px-4 py-2 rounded-lg border border-slate-200 shadow-sm">
              <div class="flex items-center gap-1.5">
                <span class="w-2.5 h-2.5 rounded-full bg-blue-500"></span>
                <span>Min: <strong class="text-slate-900">{@activity.min_heart_rate}</strong> BPM</span>
              </div>
              <div class="flex items-center gap-1.5">
                <span class="w-2.5 h-2.5 rounded-full bg-emerald-500"></span>
                <span>Avg: <strong class="text-slate-900">{@activity.avg_heart_rate}</strong> BPM</span>
              </div>
              <div class="flex items-center gap-1.5">
                <span class="w-2.5 h-2.5 rounded-full bg-red-500"></span>
                <span>Max: <strong class="text-slate-900">{@activity.max_heart_rate}</strong> BPM</span>
              </div>
            </div>
          </div>

          <div class="relative h-72 w-full bg-white p-4 rounded-lg border border-slate-200">
            <canvas
              id="segment-hr-chart"
              phx-hook="HeartRateChart"
              data-points={Jason.encode!(@hr_points)}
              data-laps={Jason.encode!(@chart_laps)}
            ></canvas>
          </div>
        </div>
      </div>

      <.list>
        <:item title="Notes">{@activity.notes}</:item>
        <:item title="Total Ascent">{@activity.total_ascent} m</:item>
        <:item title="Total Descent">{@activity.total_descent} m</:item>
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
  def handle_params(%{"id" => id_string}, _uri, socket) do
    {activity_id, _} = Integer.parse(id_string)
    hr_points = Runny.Segments.get_activity_heart_rate_profile(activity_id)

    # 1. Standard calculation for ALL lap markers when viewing the full activity
    {_total, lap_markers_raw} =
      socket.assigns.activity.lap_segments
      |> Enum.sort_by(& &1.lap_index)
      |> Enum.reduce({0.0, []}, fn lap, {acc_time, markers} ->
        next_markers = [acc_time | markers]
        next_acc = acc_time + lap.total_elapsed_time / 60.0
        {next_acc, next_markers}
      end)

    lap_markers =
      lap_markers_raw
      |> Enum.reverse()
      |> Enum.map(&Float.round(&1, 2))

    {:noreply,
     socket
     |> assign(:hr_points, hr_points)
     # We store the markers as a map structure containing times and explicit titles
     |> assign(:chart_laps, %{markers: lap_markers, isolated_label: nil})
     |> assign(:selected_lap_id, nil)}
  end

  @impl true
  def handle_event("select_lap", %{"lap_id" => lap_id_string}, socket) do
    lap_id = String.to_integer(lap_id_string)

    if socket.assigns.selected_lap_id == lap_id do
      # Clear selection (restore full activity view)
      hr_points = Runny.Segments.get_activity_heart_rate_profile(socket.assigns.activity.id)

      # Re-trigger full activity markers map block
      {_, lap_markers_raw} =
        socket.assigns.activity.lap_segments
        |> Enum.sort_by(& &1.lap_index)
        |> Enum.reduce({0.0, []}, fn lap, {acc_time, markers} ->
          {acc_time + lap.total_elapsed_time / 60.0, [acc_time | markers]}
        end)

      lap_markers = lap_markers_raw |> Enum.reverse() |> Enum.map(&Float.round(&1, 2))

      {:noreply,
       socket
       |> assign(:selected_lap_id, nil)
       |> assign(:hr_points, hr_points)
       |> assign(:chart_laps, %{markers: lap_markers, isolated_label: nil})}
    else
      # Isolate a single lap selection
      hr_points = Runny.Segments.get_lap_heart_rate_profile(lap_id)

      # Find the matching lap item to extract its real lap index sequence count
      selected_lap = Enum.find(socket.assigns.activity.lap_segments, &(&1.id == lap_id))
      lap_display_number = selected_lap.lap_index + 1

      {:noreply,
       socket
       |> assign(:selected_lap_id, lap_id)
       |> assign(:hr_points, hr_points)
       # 💻 FIX: Send only 0.0 as the timeline marker, and provide the explicit label string
       |> assign(:chart_laps, %{markers: [0.0], isolated_label: "Lap #{lap_display_number}"})}
    end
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
        "#{hours}h #{String.pad_leading(to_string(minutes), 2, "0")}m #{String.pad_leading(to_string(secs), 2, "0")}s"

      true ->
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
