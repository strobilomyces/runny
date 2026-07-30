defmodule Runny.GearItemsTest do
  use Runny.DataCase

  alias Runny.GearItems

  describe "gear_items" do
    alias Runny.GearItems.GearItem

    import Runny.AccountsFixtures, only: [user_scope_fixture: 0]
    import Runny.GearItemsFixtures

    @invalid_attrs %{name: nil, color: nil, brand: nil, model: nil, picture: nil}

    test "list_gear_items/1 returns all scoped gear_items" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)
      other_gear_item = gear_item_fixture(other_scope)
      assert GearItems.list_gear_items(scope) == [gear_item]
      assert GearItems.list_gear_items(other_scope) == [other_gear_item]
    end

    test "get_gear_item!/2 returns the gear_item with given id" do
      scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)
      other_scope = user_scope_fixture()
      assert GearItems.get_gear_item!(scope, gear_item.id) == gear_item

      assert_raise Ecto.NoResultsError, fn ->
        GearItems.get_gear_item!(other_scope, gear_item.id)
      end
    end

    test "create_gear_item/2 with valid data creates a gear_item" do
      valid_attrs = %{
        name: "some name",
        color: "some color",
        brand: "some brand",
        model: "some model",
        picture: "some picture"
      }

      scope = user_scope_fixture()

      assert {:ok, %GearItem{} = gear_item} = GearItems.create_gear_item(scope, valid_attrs)
      assert gear_item.name == "some name"
      assert gear_item.color == "some color"
      assert gear_item.brand == "some brand"
      assert gear_item.model == "some model"
      assert gear_item.picture == "some picture"
      assert gear_item.user_id == scope.user.id
    end

    test "create_gear_item/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = GearItems.create_gear_item(scope, @invalid_attrs)
    end

    test "update_gear_item/3 with valid data updates the gear_item" do
      scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)

      update_attrs = %{
        name: "some updated name",
        color: "some updated color",
        brand: "some updated brand",
        model: "some updated model",
        picture: "some updated picture"
      }

      assert {:ok, %GearItem{} = gear_item} =
               GearItems.update_gear_item(scope, gear_item, update_attrs)

      assert gear_item.name == "some updated name"
      assert gear_item.color == "some updated color"
      assert gear_item.brand == "some updated brand"
      assert gear_item.model == "some updated model"
      assert gear_item.picture == "some updated picture"
    end

    test "update_gear_item/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)

      assert_raise MatchError, fn ->
        GearItems.update_gear_item(other_scope, gear_item, %{})
      end
    end

    test "update_gear_item/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)

      assert {:error, %Ecto.Changeset{}} =
               GearItems.update_gear_item(scope, gear_item, @invalid_attrs)

      assert gear_item == GearItems.get_gear_item!(scope, gear_item.id)
    end

    test "delete_gear_item/2 deletes the gear_item" do
      scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)
      assert {:ok, %GearItem{}} = GearItems.delete_gear_item(scope, gear_item)
      assert_raise Ecto.NoResultsError, fn -> GearItems.get_gear_item!(scope, gear_item.id) end
    end

    test "delete_gear_item/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)
      assert_raise MatchError, fn -> GearItems.delete_gear_item(other_scope, gear_item) end
    end

    test "change_gear_item/2 returns a gear_item changeset" do
      scope = user_scope_fixture()
      gear_item = gear_item_fixture(scope)
      assert %Ecto.Changeset{} = GearItems.change_gear_item(scope, gear_item)
    end
  end
end
