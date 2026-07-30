defmodule Runny.Activities.Activity do
  use Ecto.Schema
  import Ecto.Changeset

  schema "activities" do
    field :type, :string
    field :start_time, :utc_datetime
    field :end_time, :utc_datetime
    field :distance, :float
    field :notes, :string
    field :data_file, :string
    field :user_id, :id

    has_many :activity_gear_items, Runny.ActivityGearItems.ActivityGearItem

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(activity, attrs, user_scope) do
    activity
    |> cast(attrs, [:type, :start_time, :end_time, :distance, :notes, :data_file])
    |> validate_required([:type, :start_time, :end_time, :distance, :notes, :data_file])
    |> put_change(:user_id, user_scope.user.id)
  end
end
