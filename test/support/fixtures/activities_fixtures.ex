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
        data_file: "/uploads/run.fit",
        total_distance: 120.5,
        notes: "some notes",
        type: "Run"
      })

    {:ok, activity} = Runny.Activities.create_activity(scope, attrs)
    activity
  end
end
