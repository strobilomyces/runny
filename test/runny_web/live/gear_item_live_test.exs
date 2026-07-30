defmodule RunnyWeb.GearItemLiveTest do
  use RunnyWeb.ConnCase

  import Phoenix.LiveViewTest
  import Runny.GearItemsFixtures

  @create_attrs %{
    name: "some name",
    color: "some color",
    brand: "some brand",
    model: "some model",
    picture: "some picture"
  }
  @update_attrs %{
    name: "some updated name",
    color: "some updated color",
    brand: "some updated brand",
    model: "some updated model",
    picture: "some updated picture"
  }
  @invalid_attrs %{name: nil, color: nil, brand: nil, model: nil, picture: nil}

  setup :register_and_log_in_user

  defp create_gear_item(%{scope: scope}) do
    gear_item = gear_item_fixture(scope)

    %{gear_item: gear_item}
  end

  describe "Index" do
    setup [:create_gear_item]

    test "lists all gear_items", %{conn: conn, gear_item: gear_item} do
      {:ok, _index_live, html} = live(conn, ~p"/gear_items")

      assert html =~ "Listing Gear items"
      assert html =~ gear_item.name
    end

    test "saves new gear_item", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/gear_items")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Gear item")
               |> render_click()
               |> follow_redirect(conn, ~p"/gear_items/new")

      assert render(form_live) =~ "New Gear item"

      assert form_live
             |> form("#gear_item-form", gear_item: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#gear_item-form", gear_item: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/gear_items")

      html = render(index_live)
      assert html =~ "Gear item created successfully"
      assert html =~ "some name"
    end

    test "updates gear_item in listing", %{conn: conn, gear_item: gear_item} do
      {:ok, index_live, _html} = live(conn, ~p"/gear_items")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#gear_items-#{gear_item.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/gear_items/#{gear_item}/edit")

      assert render(form_live) =~ "Edit Gear item"

      assert form_live
             |> form("#gear_item-form", gear_item: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#gear_item-form", gear_item: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/gear_items")

      html = render(index_live)
      assert html =~ "Gear item updated successfully"
      assert html =~ "some updated name"
    end

    test "deletes gear_item in listing", %{conn: conn, gear_item: gear_item} do
      {:ok, index_live, _html} = live(conn, ~p"/gear_items")

      assert index_live |> element("#gear_items-#{gear_item.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#gear_items-#{gear_item.id}")
    end
  end

  describe "Show" do
    setup [:create_gear_item]

    test "displays gear_item", %{conn: conn, gear_item: gear_item} do
      {:ok, _show_live, html} = live(conn, ~p"/gear_items/#{gear_item}")

      assert html =~ "Show Gear item"
      assert html =~ gear_item.name
    end

    test "updates gear_item and returns to show", %{conn: conn, gear_item: gear_item} do
      {:ok, show_live, _html} = live(conn, ~p"/gear_items/#{gear_item}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/gear_items/#{gear_item}/edit?return_to=show")

      assert render(form_live) =~ "Edit Gear item"

      assert form_live
             |> form("#gear_item-form", gear_item: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#gear_item-form", gear_item: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/gear_items/#{gear_item}")

      html = render(show_live)
      assert html =~ "Gear item updated successfully"
      assert html =~ "some updated name"
    end
  end
end
