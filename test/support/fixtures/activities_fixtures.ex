defmodule Runny.ActivitiesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Runny.Activities` context.
  """

  @doc """
  Generate a activity.
  """
  def activity_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        data_file: "some data_file",
        distance: 120.5,
        end_time: ~U[2026-07-29 10:48:00Z],
        notes: "some notes",
        start_time: ~U[2026-07-29 10:48:00Z],
        type: "some type"
      })

    {:ok, activity} = Runny.Activities.create_activity(scope, attrs)
    activity
  end
end
