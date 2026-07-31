defmodule RunnyWeb.ActivityLiveTest do
  use RunnyWeb.ConnCase

  import Phoenix.LiveViewTest
  import Runny.ActivitiesFixtures

  @create_attrs %{
    type: "Run",
    start_time: "2026-07-29T10:48:00Z",
    end_time: "2026-07-29T10:48:00Z",
    distance: 120.5,
    notes: "some notes"
  }

  @update_attrs %{
    type: "Trail Run",
    start_time: "2026-07-30T10:48:00Z",
    end_time: "2026-07-30T10:48:00Z",
    distance: 456.7,
    notes: "some updated notes"
  }

  # @invalid_attrs %{
  #  type: nil,
  #  start_time: nil,
  #  end_time: nil,
  #  distance: nil,
  #  notes: nil
  # }

  setup :register_and_log_in_user

  defp create_activity(%{scope: scope}) do
    activity = activity_fixture(scope)
    %{activity: activity}
  end

  describe "Index" do
    setup [:create_activity]

    test "lists all activities", %{conn: conn, activity: activity} do
      {:ok, _index_live, html} = live(conn, ~p"/activities")

      assert html =~ "Listing Activities"
      assert html =~ activity.type
    end

    test "saves new activity", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/activities")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Activity")
               |> render_click()
               |> follow_redirect(conn, ~p"/activities/new")

      assert render(form_live) =~ "New Activity"

      data_file_upload =
        file_input(form_live, "#activity-form", :data_file_upload, [
          %{
            name: "run.fit",
            content: File.read!("test/support/run.fit"),
            type: "application/vnd.ant.fit"
          }
        ])

      render_upload(data_file_upload, "run.fit")

      assert {:ok, index_live, _html} =
               form_live
               |> form("#activity-form", activity: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/activities")

      html = render(index_live)
      assert html =~ "Activity created successfully"
      assert html =~ "Run"

      assert html =~ @create_attrs.notes

      index_live
      |> element("#activities tr:last-child a", "Delete")
      |> render_click()

      refute render(index_live) =~ "/uploads/live_view_upload"
    end

    test "updates activity in listing", %{conn: conn, activity: activity} do
      {:ok, index_live, _html} = live(conn, ~p"/activities")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#activities-#{activity.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/activities/#{activity}/edit")

      assert render(form_live) =~ "Edit Activity"

      # assert form_live
      #       |> form("#activity-form", activity: @invalid_attrs)
      #       |> render_change() =~ "can't be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#activity-form", activity: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/activities")

      html = render(index_live)
      assert html =~ "Activity updated successfully"
      assert html =~ "Trail Run"
    end

    test "deletes activity in listing", %{conn: conn, activity: activity} do
      {:ok, index_live, _html} = live(conn, ~p"/activities")

      # Very hacky way to get a file fixture!
      File.cp!("test/support/run.fit", "priv/static/uploads/run.fit")

      assert index_live |> element("#activities-#{activity.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#activities-#{activity.id}")
    end
  end

  describe "Show" do
    setup [:create_activity]

    test "displays activity", %{conn: conn, activity: activity} do
      {:ok, _show_live, html} = live(conn, ~p"/activities/#{activity}")

      assert html =~ "Show Activity"
      assert html =~ activity.type
    end

    test "updates activity and returns to show", %{conn: conn, activity: activity} do
      {:ok, show_live, _html} = live(conn, ~p"/activities/#{activity}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/activities/#{activity}/edit?return_to=show")

      assert render(form_live) =~ "Edit Activity"

      # assert form_live
      #       |> element("#activity-form")
      #       |> render_change(activity: @invalid_attrs) =~ "can't be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#activity-form", activity: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/activities/#{activity}")

      html = render(show_live)
      assert html =~ "Activity updated successfully"
      assert html =~ "Trail Run"
    end
  end
end
