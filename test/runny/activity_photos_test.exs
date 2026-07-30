defmodule Runny.ActivityPhotosTest do
  use Runny.DataCase

  alias Runny.ActivityPhotos

  describe "activity_photos" do
    alias Runny.ActivityPhotos.ActivityPhoto

    import Runny.ActivityPhotosFixtures

    @invalid_attrs %{photo_filename: nil, caption: nil}

    test "list_activity_photos/0 returns all activity_photos" do
      activity_photo = activity_photo_fixture()
      assert ActivityPhotos.list_activity_photos() == [activity_photo]
    end

    test "get_activity_photo!/1 returns the activity_photo with given id" do
      activity_photo = activity_photo_fixture()
      assert ActivityPhotos.get_activity_photo!(activity_photo.id) == activity_photo
    end

    test "create_activity_photo/1 with valid data creates a activity_photo" do
      valid_attrs = %{photo_filename: "some photo_filename", caption: "some caption"}

      assert {:ok, %ActivityPhoto{} = activity_photo} =
               ActivityPhotos.create_activity_photo(valid_attrs)

      assert activity_photo.photo_filename == "some photo_filename"
      assert activity_photo.caption == "some caption"
    end

    test "create_activity_photo/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = ActivityPhotos.create_activity_photo(@invalid_attrs)
    end

    test "update_activity_photo/2 with valid data updates the activity_photo" do
      activity_photo = activity_photo_fixture()

      update_attrs = %{
        photo_filename: "some updated photo_filename",
        caption: "some updated caption"
      }

      assert {:ok, %ActivityPhoto{} = activity_photo} =
               ActivityPhotos.update_activity_photo(activity_photo, update_attrs)

      assert activity_photo.photo_filename == "some updated photo_filename"
      assert activity_photo.caption == "some updated caption"
    end

    test "update_activity_photo/2 with invalid data returns error changeset" do
      activity_photo = activity_photo_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ActivityPhotos.update_activity_photo(activity_photo, @invalid_attrs)

      assert activity_photo == ActivityPhotos.get_activity_photo!(activity_photo.id)
    end

    test "delete_activity_photo/1 deletes the activity_photo" do
      activity_photo = activity_photo_fixture()
      assert {:ok, %ActivityPhoto{}} = ActivityPhotos.delete_activity_photo(activity_photo)

      assert_raise Ecto.NoResultsError, fn ->
        ActivityPhotos.get_activity_photo!(activity_photo.id)
      end
    end

    test "change_activity_photo/1 returns a activity_photo changeset" do
      activity_photo = activity_photo_fixture()
      assert %Ecto.Changeset{} = ActivityPhotos.change_activity_photo(activity_photo)
    end
  end
end
