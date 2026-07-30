defmodule Runny.GearItemsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Runny.GearItems` context.
  """

  @doc """
  Generate a gear_item.
  """
  def gear_item_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        brand: "some brand",
        color: "some color",
        model: "some model",
        name: "some name",
        picture: "some picture"
      })

    {:ok, gear_item} = Runny.GearItems.create_gear_item(scope, attrs)
    gear_item
  end
end
