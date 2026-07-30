defmodule Runny.GearItems.GearItem do
  use Ecto.Schema
  import Ecto.Changeset

  schema "gear_items" do
    field :name, :string
    field :brand, :string
    field :model, :string
    field :color, :string
    field :picture, :string
    field :user_id, :id

    many_to_many :activities,
                 Runny.Activities.Activity,
                 join_through: Runny.ActivityGearItems.ActivityGearItem,
                 on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(gear_item, attrs, user_scope) do
    gear_item
    |> cast(attrs, [:name, :brand, :model, :color, :picture])
    |> validate_required([:name, :brand, :model, :color, :picture])
    |> put_change(:user_id, user_scope.user.id)
  end
end
