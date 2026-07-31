defmodule Runny.ActivitiesTest do
  use Runny.DataCase

  alias Runny.Activities

  describe "activities" do
    alias Runny.Activities.Activity

    import Runny.AccountsFixtures, only: [user_scope_fixture: 0]
    import Runny.ActivitiesFixtures

    @invalid_attrs %{
      type: nil,
      start_time: nil,
      end_time: nil,
      distance: nil,
      notes: nil,
      data_file: nil
    }

    test "list_activities/1 returns all scoped activities" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      activity = activity_fixture(scope) |> Repo.preload(:gear_items)
      other_activity = activity_fixture(other_scope) |> Repo.preload(:gear_items)

      activity_minus_gear_ids = %{activity | gear_item_ids: nil}
      other_activity_minus_gear_ids = %{other_activity | gear_item_ids: nil}

      assert Activities.list_activities(scope) == [activity_minus_gear_ids]
      assert Activities.list_activities(other_scope) == [other_activity_minus_gear_ids]
    end

    test "get_activity!/2 returns the activity with given id" do
      scope = user_scope_fixture()
      activity = activity_fixture(scope) |> Repo.preload(:gear_items)
      other_scope = user_scope_fixture()

      activity_minus_gear_ids = %{activity | gear_item_ids: nil}

      assert Activities.get_activity!(scope, activity.id) == activity_minus_gear_ids

      assert_raise Ecto.NoResultsError, fn ->
        Activities.get_activity!(other_scope, activity.id)
      end
    end

    test "create_activity/2 with valid data creates a activity" do
      valid_attrs = %{
        type: "some type",
        start_time: ~U[2026-07-29 10:48:00Z],
        end_time: ~U[2026-07-29 10:48:00Z],
        distance: 120.5,
        notes: "some notes",
        data_file: "some data_file"
      }

      scope = user_scope_fixture()

      assert {:ok, %Activity{} = activity} = Activities.create_activity(scope, valid_attrs)
      assert activity.type == "some type"
      assert activity.start_time == ~U[2026-07-29 10:48:00Z]
      assert activity.end_time == ~U[2026-07-29 10:48:00Z]
      assert activity.distance == 120.5
      assert activity.notes == "some notes"
      assert activity.data_file == "some data_file"
      assert activity.user_id == scope.user.id
    end

    test "create_activity/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Activities.create_activity(scope, @invalid_attrs)
    end

    test "update_activity/3 with valid data updates the activity" do
      scope = user_scope_fixture()
      activity = activity_fixture(scope)

      update_attrs = %{
        type: "some updated type",
        start_time: ~U[2026-07-30 10:48:00Z],
        end_time: ~U[2026-07-30 10:48:00Z],
        distance: 456.7,
        notes: "some updated notes",
        data_file: "some updated data_file"
      }

      assert {:ok, %Activity{} = activity} =
               Activities.update_activity(scope, activity, update_attrs)

      assert activity.type == "some updated type"
      assert activity.start_time == ~U[2026-07-30 10:48:00Z]
      assert activity.end_time == ~U[2026-07-30 10:48:00Z]
      assert activity.distance == 456.7
      assert activity.notes == "some updated notes"
      assert activity.data_file == "some updated data_file"
    end

    test "update_activity/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      activity = activity_fixture(scope)

      assert_raise MatchError, fn ->
        Activities.update_activity(other_scope, activity, %{})
      end
    end

    test "update_activity/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      activity = activity_fixture(scope) |> Repo.preload(:gear_items)

      activity_minus_gear_ids = %{activity | gear_item_ids: nil}

      assert {:error, %Ecto.Changeset{}} =
               Activities.update_activity(scope, activity, @invalid_attrs)

      assert activity_minus_gear_ids == Activities.get_activity!(scope, activity.id)
    end

    test "delete_activity/2 deletes the activity" do
      scope = user_scope_fixture()
      activity = activity_fixture(scope)
      assert {:ok, %Activity{}} = Activities.delete_activity(scope, activity)
      assert_raise Ecto.NoResultsError, fn -> Activities.get_activity!(scope, activity.id) end
    end

    test "delete_activity/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      activity = activity_fixture(scope)
      assert_raise MatchError, fn -> Activities.delete_activity(other_scope, activity) end
    end

    test "change_activity/2 returns a activity changeset" do
      scope = user_scope_fixture()
      activity = activity_fixture(scope)
      assert %Ecto.Changeset{} = Activities.change_activity(scope, activity)
    end
  end
end
