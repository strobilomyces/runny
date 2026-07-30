defmodule RunnyWeb.GearItemLive.Index do
  use RunnyWeb, :live_view

  alias Runny.GearItems

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Gear items
        <:actions>
          <.button variant="primary" navigate={~p"/gear_items/new"}>
            <.icon name="hero-plus" /> New Gear item
          </.button>
        </:actions>
      </.header>

      <.table
        id="gear_items"
        rows={@streams.gear_items}
        row_click={fn {_id, gear_item} -> JS.navigate(~p"/gear_items/#{gear_item}") end}
      >
        <:col :let={{_id, gear_item}} label="Name">{gear_item.name}</:col>
        <:col :let={{_id, gear_item}} label="Brand">{gear_item.brand}</:col>
        <:col :let={{_id, gear_item}} label="Model">{gear_item.model}</:col>
        <:col :let={{_id, gear_item}} label="Color">{gear_item.color}</:col>
        <:col :let={{_id, gear_item}} label="Picture">{gear_item.picture}</:col>
        <:action :let={{_id, gear_item}}>
          <div class="sr-only">
            <.link navigate={~p"/gear_items/#{gear_item}"}>Show</.link>
          </div>
          <.link navigate={~p"/gear_items/#{gear_item}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, gear_item}}>
          <.link
            phx-click={JS.push("delete", value: %{id: gear_item.id}) |> hide("##{id}")}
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
      GearItems.subscribe_gear_items(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Gear items")
     |> stream(:gear_items, list_gear_items(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    gear_item = GearItems.get_gear_item!(socket.assigns.current_scope, id)
    {:ok, _} = GearItems.delete_gear_item(socket.assigns.current_scope, gear_item)

    {:noreply, stream_delete(socket, :gear_items, gear_item)}
  end

  @impl true
  def handle_info({type, %Runny.GearItems.GearItem{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply,
     stream(socket, :gear_items, list_gear_items(socket.assigns.current_scope), reset: true)}
  end

  defp list_gear_items(current_scope) do
    GearItems.list_gear_items(current_scope)
  end
end
