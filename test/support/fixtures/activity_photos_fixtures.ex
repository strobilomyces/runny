defmodule Runny.ActivityPhotosFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Runny.ActivityPhotos` context.
  """

  @doc """
  Generate a activity_photo.
  """
  def activity_photo_fixture(attrs \\ %{}) do
    {:ok, activity_photo} =
      attrs
      |> Enum.into(%{
        caption: "some caption",
        photo_filename: "some photo_filename"
      })
      |> Runny.ActivityPhotos.create_activity_photo()

    activity_photo
  end
end
