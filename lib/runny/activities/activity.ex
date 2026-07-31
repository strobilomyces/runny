defmodule Runny.Activities.Activity do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  schema "activities" do
    field :type, :string
    field :start_time, :utc_datetime
    field :end_time, :utc_datetime
    field :distance, :float
    field :notes, :string
    field :data_file, :string

    belongs_to :user, Runny.Accounts.User

    many_to_many :gear_items,
                 Runny.GearItems.GearItem,
                 join_through: Runny.ActivityGearItems.ActivityGearItem,
                 on_replace: :delete

    field :gear_item_ids, {:array, :id}, virtual: true

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(activity, attrs, user_scope) do
    activity
    |> populate_gear_item_ids()
    |> cast(attrs, [:type, :start_time, :end_time, :distance, :notes, :data_file, :gear_item_ids])
    |> validate_required([:type, :start_time, :end_time, :distance, :notes, :data_file])
    |> put_change(:user_id, user_scope.user.id)
    |> update_gear()
  end

  defp populate_gear_item_ids(activity) do
    gear_ids = 
        if is_list(activity.gear_items), 
          do: Enum.map(activity.gear_items, & &1.id), 
          else: []

    %{activity | gear_item_ids: gear_ids}
  end

  def update_gear(changeset) do
    case get_change(changeset, :gear_item_ids) do
      nil ->
        changeset

      gear_item_ids ->
        query = from g in Runny.GearItems.GearItem, where: g.id in ^gear_item_ids
        gear_items = Runny.Repo.all(query)

        put_assoc(changeset, :gear_items, gear_items)
    end
  end
end
