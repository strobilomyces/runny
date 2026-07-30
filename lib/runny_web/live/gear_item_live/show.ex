defmodule RunnyWeb.GearItemLive.Show do
  use RunnyWeb, :live_view

  alias Runny.GearItems

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Gear item {@gear_item.id}
        <:subtitle>This is a gear_item record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/gear_items"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/gear_items/#{@gear_item}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit gear_item
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@gear_item.name}</:item>
        <:item title="Brand">{@gear_item.brand}</:item>
        <:item title="Model">{@gear_item.model}</:item>
        <:item title="Color">{@gear_item.color}</:item>
        <:item title="Picture">{@gear_item.picture}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      GearItems.subscribe_gear_items(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Gear item")
     |> assign(:gear_item, GearItems.get_gear_item!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %Runny.GearItems.GearItem{id: id} = gear_item},
        %{assigns: %{gear_item: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :gear_item, gear_item)}
  end

  def handle_info(
        {:deleted, %Runny.GearItems.GearItem{id: id}},
        %{assigns: %{gear_item: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current gear_item was deleted.")
     |> push_navigate(to: ~p"/gear_items")}
  end

  def handle_info({type, %Runny.GearItems.GearItem{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
