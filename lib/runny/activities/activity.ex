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
    |> cast(attrs, [:type, :notes, :data_file, :gear_item_ids])
    |> validate_required([:type, :notes, :data_file])
    |> put_change(:user_id, user_scope.user.id)
    |> update_gear()
  end

  # Get time and distance data from .FIT file
  def add_params_from_fit_file(changeset) do
    if changeset.valid? do
      data_file = get_field(changeset, :data_file)

      dest =
        Path.join(Application.get_env(:runny, :uploads)[:upload_dir], data_file)

      case FitFile.from_file(dest) do
        {:ok, records} ->
          session = Enum.find(records, fn r -> r.kind == "session" end)

          # Get time strings and convert to utc_datetime
          {:ok, start_time, _} =
            DateTime.from_iso8601(FitFile.DataRecord.get_field_value(session, "start_time"))

          # timestamp field is when user pressed stop
          {:ok, end_time, _} =
            DateTime.from_iso8601(FitFile.DataRecord.get_field_value(session, "timestamp"))

          # total_distance is in meters--convert to kilometers
          distance =
            String.to_float(FitFile.DataRecord.get_field_value(session, "total_distance")) / 1000

          changeset
          |> put_change(:start_time, start_time)
          |> put_change(:end_time, end_time)
          |> put_change(:distance, distance)

        {:error, reason} ->
          {:error, reason}
      end
    else
      changeset
    end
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
