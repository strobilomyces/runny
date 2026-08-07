defmodule Runny.Activities.Activity do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  schema "activities" do
    field :type, :string

    field :start_time, :utc_datetime
    field :end_time, :utc_datetime

    field :total_timer_time, :float
    field :total_elapsed_time, :float

    field :total_distance, :float

    field :avg_speed, :float

    field :total_ascent, :float
    field :total_descent, :float

    field :device_manufacturer, :string
    field :device_model, :string

    field :avg_heart_rate, :integer
    field :max_heart_rate, :integer
    field :min_heart_rate, :integer

    field :notes, :string
    field :data_file, :string

    belongs_to :user, Runny.Accounts.User

    has_many :lap_segments, Runny.Segments.LapSegment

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
    |> validate_required([:type, :data_file])
    |> put_change(:user_id, user_scope.user.id)
    |> update_gear()
  end

  def add_params_from_fit_file(changeset) do
    if changeset.valid? do
      data_file = get_field(changeset, :data_file)

      dest =
        Path.join(Application.get_env(:runny, :uploads)[:upload_dir], data_file)

      case FitFile.from_file(dest) do
        {:ok, records} ->
          summary_record = Enum.find(records, fn r -> r.kind in ["session"] end)
          device_data = Enum.find(records, fn r -> r.kind == "device_info" end)

          if summary_record do
            {:ok, start_time, _} =
              DateTime.from_iso8601(
                FitFile.DataRecord.get_field_value(summary_record, "start_time")
              )

            {:ok, end_time, _} =
              DateTime.from_iso8601(
                FitFile.DataRecord.get_field_value(summary_record, "timestamp")
              )

            total_timer_time =
              parse_float(FitFile.DataRecord.get_field_value(summary_record, "total_timer_time"))

            total_elapsed_time =
              parse_float(
                FitFile.DataRecord.get_field_value(summary_record, "total_elapsed_time")
              )

            total_distance =
              parse_float(FitFile.DataRecord.get_field_value(summary_record, "total_distance"))

            avg_speed =
              parse_float(
                FitFile.DataRecord.get_field_value(summary_record, "enhanced_avg_speed")
              )

            total_ascent =
              parse_float(
                FitFile.DataRecord.get_field_value(summary_record, "total_ascent") || "0"
              )

            total_descent =
              parse_float(
                FitFile.DataRecord.get_field_value(summary_record, "total_descent") || "0"
              )

            avg_heart_rate =
              parse_int(FitFile.DataRecord.get_field_value(summary_record, "avg_heart_rate"))

            max_heart_rate =
              parse_int(FitFile.DataRecord.get_field_value(summary_record, "max_heart_rate"))

            min_heart_rate =
              parse_int(FitFile.DataRecord.get_field_value(summary_record, "min_heart_rate"))

            device_manufacturer = FitFile.DataRecord.get_field_value(device_data, "manufacturer")
            device_model = FitFile.DataRecord.get_field_value(device_data, "product_name")

            changeset
            |> put_change(:start_time, start_time)
            |> put_change(:end_time, end_time)
            |> put_change(:total_timer_time, total_timer_time)
            |> put_change(:total_elapsed_time, total_elapsed_time)
            |> put_change(:total_distance, total_distance)
            |> put_change(:avg_speed, avg_speed)
            |> put_change(:total_ascent, total_ascent)
            |> put_change(:total_descent, total_descent)
            |> put_change(:avg_heart_rate, avg_heart_rate)
            |> put_change(:max_heart_rate, max_heart_rate)
            |> put_change(:min_heart_rate, min_heart_rate)
            |> put_change(:device_manufacturer, device_manufacturer)
            |> put_change(:device_model, device_model)
          else
            add_error(
              changeset,
              :data_file,
              "Could not find a valid activity summary block in file."
            )
          end

        {:error, reason} ->
          add_error(changeset, :data_file, "FIT file parsing error: #{inspect(reason)}")
      end
    else
      changeset
    end
  end

  defp parse_float(nil), do: 0.0
  defp parse_float(val), do: elem(Float.parse(to_string(val)), 0)

  defp parse_int(nil), do: nil
  defp parse_int(val), do: elem(Integer.parse(to_string(val)), 0)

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
