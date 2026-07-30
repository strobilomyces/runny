defmodule RunnyWeb.ActivityPhotoLiveTest do
  use RunnyWeb.ConnCase

  import Phoenix.LiveViewTest
  import Runny.ActivityPhotosFixtures

  @create_attrs %{photo_filename: "some photo_filename", caption: "some caption"}
  @update_attrs %{photo_filename: "some updated photo_filename", caption: "some updated caption"}
  @invalid_attrs %{photo_filename: nil, caption: nil}

  setup :register_and_log_in_user

  defp create_activity_photo(_) do
    activity_photo = activity_photo_fixture()

    %{activity_photo: activity_photo}
  end

  describe "Index" do
    setup [:create_activity_photo]

    test "lists all activity_photos", %{conn: conn, activity_photo: activity_photo} do
      {:ok, _index_live, html} = live(conn, ~p"/activity_photos")

      assert html =~ "Listing Activity photos"
      assert html =~ activity_photo.photo_filename
    end

    test "saves new activity_photo", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/activity_photos")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Activity photo")
               |> render_click()
               |> follow_redirect(conn, ~p"/activity_photos/new")

      assert render(form_live) =~ "New Activity photo"

      assert form_live
             |> form("#activity_photo-form", activity_photo: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#activity_photo-form", activity_photo: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/activity_photos")

      html = render(index_live)
      assert html =~ "Activity photo created successfully"
      assert html =~ "some photo_filename"
    end

    test "updates activity_photo in listing", %{conn: conn, activity_photo: activity_photo} do
      {:ok, index_live, _html} = live(conn, ~p"/activity_photos")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#activity_photos-#{activity_photo.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/activity_photos/#{activity_photo}/edit")

      assert render(form_live) =~ "Edit Activity photo"

      assert form_live
             |> form("#activity_photo-form", activity_photo: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#activity_photo-form", activity_photo: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/activity_photos")

      html = render(index_live)
      assert html =~ "Activity photo updated successfully"
      assert html =~ "some updated photo_filename"
    end

    test "deletes activity_photo in listing", %{conn: conn, activity_photo: activity_photo} do
      {:ok, index_live, _html} = live(conn, ~p"/activity_photos")

      assert index_live
             |> element("#activity_photos-#{activity_photo.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#activity_photos-#{activity_photo.id}")
    end
  end

  describe "Show" do
    setup [:create_activity_photo]

    test "displays activity_photo", %{conn: conn, activity_photo: activity_photo} do
      {:ok, _show_live, html} = live(conn, ~p"/activity_photos/#{activity_photo}")

      assert html =~ "Show Activity photo"
      assert html =~ activity_photo.photo_filename
    end

    test "updates activity_photo and returns to show", %{
      conn: conn,
      activity_photo: activity_photo
    } do
      {:ok, show_live, _html} = live(conn, ~p"/activity_photos/#{activity_photo}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(
                 conn,
                 ~p"/activity_photos/#{activity_photo}/edit?return_to=show"
               )

      assert render(form_live) =~ "Edit Activity photo"

      assert form_live
             |> form("#activity_photo-form", activity_photo: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#activity_photo-form", activity_photo: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/activity_photos/#{activity_photo}")

      html = render(show_live)
      assert html =~ "Activity photo updated successfully"
      assert html =~ "some updated photo_filename"
    end
  end
end
