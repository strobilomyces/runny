defmodule Runny.ActivityGearItems.ActivityGearItem do
  use Ecto.Schema
  import Ecto.Changeset

  schema "activity_gear_items" do
    belongs_to :activity, Runny.Activities.Activity
    belongs_to :gear_item, Runny.GearItems.GearItemLive

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(activity_gear_item, attrs) do
    activity_gear_item
    |> cast(attrs, [:activity_id, :gear_item_id])
    |> validate_required([:activity_id, :gear_item_id])
    |> unique_constraint([:activity_id, :gear_item_id])
  end
end
