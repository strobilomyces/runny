defmodule RunnyWeb.ActivityPhotoLive.Show do
  use RunnyWeb, :live_view

  alias Runny.ActivityPhotos

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Activity photo {@activity_photo.id}
        <:subtitle>This is a activity_photo record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/activity_photos"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/activity_photos/#{@activity_photo}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit activity_photo
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Photo filename">{@activity_photo.photo_filename}</:item>
        <:item title="Caption">{@activity_photo.caption}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Activity photo")
     |> assign(:activity_photo, ActivityPhotos.get_activity_photo!(id))}
  end
end
