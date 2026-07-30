defmodule RunnyWeb.ActivityPhotoLive.Form do
  use RunnyWeb, :live_view

  alias Runny.ActivityPhotos
  alias Runny.ActivityPhotos.ActivityPhoto

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage activity_photo records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="activity_photo-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:photo_filename]} type="text" label="Photo filename" />
        <.input field={@form[:caption]} type="textarea" label="Caption" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Activity photo</.button>
          <.button navigate={return_path(@return_to, @activity_photo)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    activity_photo = ActivityPhotos.get_activity_photo!(id)

    socket
    |> assign(:page_title, "Edit Activity photo")
    |> assign(:activity_photo, activity_photo)
    |> assign(:form, to_form(ActivityPhotos.change_activity_photo(activity_photo)))
  end

  defp apply_action(socket, :new, _params) do
    activity_photo = %ActivityPhoto{}

    socket
    |> assign(:page_title, "New Activity photo")
    |> assign(:activity_photo, activity_photo)
    |> assign(:form, to_form(ActivityPhotos.change_activity_photo(activity_photo)))
  end

  @impl true
  def handle_event("validate", %{"activity_photo" => activity_photo_params}, socket) do
    changeset =
      ActivityPhotos.change_activity_photo(socket.assigns.activity_photo, activity_photo_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"activity_photo" => activity_photo_params}, socket) do
    save_activity_photo(socket, socket.assigns.live_action, activity_photo_params)
  end

  defp save_activity_photo(socket, :edit, activity_photo_params) do
    case ActivityPhotos.update_activity_photo(
           socket.assigns.activity_photo,
           activity_photo_params
         ) do
      {:ok, activity_photo} ->
        {:noreply,
         socket
         |> put_flash(:info, "Activity photo updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, activity_photo))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_activity_photo(socket, :new, activity_photo_params) do
    case ActivityPhotos.create_activity_photo(activity_photo_params) do
      {:ok, activity_photo} ->
        {:noreply,
         socket
         |> put_flash(:info, "Activity photo created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, activity_photo))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _activity_photo), do: ~p"/activity_photos"
  defp return_path("show", activity_photo), do: ~p"/activity_photos/#{activity_photo}"
end
