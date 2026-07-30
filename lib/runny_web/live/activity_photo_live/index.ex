defmodule RunnyWeb.ActivityPhotoLive.Index do
  use RunnyWeb, :live_view

  alias Runny.ActivityPhotos

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Activity photos
        <:actions>
          <.button variant="primary" navigate={~p"/activity_photos/new"}>
            <.icon name="hero-plus" /> New Activity photo
          </.button>
        </:actions>
      </.header>

      <.table
        id="activity_photos"
        rows={@streams.activity_photos}
        row_click={
          fn {_id, activity_photo} -> JS.navigate(~p"/activity_photos/#{activity_photo}") end
        }
      >
        <:col :let={{_id, activity_photo}} label="Photo filename">
          {activity_photo.photo_filename}
        </:col>
        <:col :let={{_id, activity_photo}} label="Caption">{activity_photo.caption}</:col>
        <:action :let={{_id, activity_photo}}>
          <div class="sr-only">
            <.link navigate={~p"/activity_photos/#{activity_photo}"}>Show</.link>
          </div>
          <.link navigate={~p"/activity_photos/#{activity_photo}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, activity_photo}}>
          <.link
            phx-click={JS.push("delete", value: %{id: activity_photo.id}) |> hide("##{id}")}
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
    {:ok,
     socket
     |> assign(:page_title, "Listing Activity photos")
     |> stream(:activity_photos, list_activity_photos())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    activity_photo = ActivityPhotos.get_activity_photo!(id)
    {:ok, _} = ActivityPhotos.delete_activity_photo(activity_photo)

    {:noreply, stream_delete(socket, :activity_photos, activity_photo)}
  end

  defp list_activity_photos() do
    ActivityPhotos.list_activity_photos()
  end
end
