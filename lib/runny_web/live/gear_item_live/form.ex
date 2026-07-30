defmodule RunnyWeb.GearItemLive.Form do
  use RunnyWeb, :live_view

  alias Runny.GearItems
  alias Runny.GearItems.GearItem

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage gear_item records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="gear_item-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} type="text" label="Name" />
        <.input field={@form[:brand]} type="text" label="Brand" />
        <.input field={@form[:model]} type="text" label="Model" />
        <.input field={@form[:color]} type="text" label="Color" />
        <.input field={@form[:picture]} type="text" label="Picture" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Gear item</.button>
          <.button navigate={return_path(@current_scope, @return_to, @gear_item)}>Cancel</.button>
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
    gear_item = GearItems.get_gear_item!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Gear item")
    |> assign(:gear_item, gear_item)
    |> assign(:form, to_form(GearItems.change_gear_item(socket.assigns.current_scope, gear_item)))
  end

  defp apply_action(socket, :new, _params) do
    gear_item = %GearItem{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Gear item")
    |> assign(:gear_item, gear_item)
    |> assign(:form, to_form(GearItems.change_gear_item(socket.assigns.current_scope, gear_item)))
  end

  @impl true
  def handle_event("validate", %{"gear_item" => gear_item_params}, socket) do
    changeset =
      GearItems.change_gear_item(
        socket.assigns.current_scope,
        socket.assigns.gear_item,
        gear_item_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"gear_item" => gear_item_params}, socket) do
    save_gear_item(socket, socket.assigns.live_action, gear_item_params)
  end

  defp save_gear_item(socket, :edit, gear_item_params) do
    case GearItems.update_gear_item(
           socket.assigns.current_scope,
           socket.assigns.gear_item,
           gear_item_params
         ) do
      {:ok, gear_item} ->
        {:noreply,
         socket
         |> put_flash(:info, "Gear item updated successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, gear_item)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_gear_item(socket, :new, gear_item_params) do
    case GearItems.create_gear_item(socket.assigns.current_scope, gear_item_params) do
      {:ok, gear_item} ->
        {:noreply,
         socket
         |> put_flash(:info, "Gear item created successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, gear_item)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path(_scope, "index", _gear_item), do: ~p"/gear_items"
  defp return_path(_scope, "show", gear_item), do: ~p"/gear_items/#{gear_item}"
end
