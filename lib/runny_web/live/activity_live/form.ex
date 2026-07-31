defmodule RunnyWeb.ActivityLive.Form do
  use RunnyWeb, :live_view

  alias Runny.Activities
  alias Runny.Activities.Activity

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage activity records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="activity-form" phx-change="validate" phx-submit="save" multipart>
        <div :if={@form[:data_file].value != nil} id="existing-data-file" class="mb-4 font-semibold">
          Existing file: {@form[:data_file].value}
        </div>

        <div
          :if={@form[:data_file].value == nil || @form[:data_file].value === ""}
          id="new-data-file"
          phx-drop-target={@uploads.data_file_upload.ref}
          class="grid gap-4 mb-4"
        >
          <label class="label block text-sm">
            FIT File
            <span
              :if={Keyword.has_key?(@form[:data_file].errors, :validation)}
              class="text-red-600 font-bold ml-1"
              title="This field is required"
            >*</span>
          </label>

          <.live_file_input
            upload={@uploads.data_file_upload}
            class="h-24 p-2 border-2 border-dashed hover:bg-gray-200 cursor-pointer"
          />

          <article :for={entry <- @uploads.data_file_upload.entries} class="upload-entry">
            <div class="font-semibold">{entry.client_name}</div>

            <%!-- entry.progress will update automatically for in-flight entries --%>
            <progress
              value={entry.progress}
              max="100"
              class="w-64"
            >
              {entry.progress}%
            </progress>

            <%!-- a regular click event whose handler will invoke Phoenix.LiveView.cancel_upload/3 --%>
            <button
              type="button"
              phx-click="cancel-upload"
              phx-value-ref={entry.ref}
              aria-label="cancel"
              class="text-2xl cursor-pointer"
            >
              &times;
            </button>

            <%!-- Phoenix.Component.upload_errors/2 returns a list of error atoms --%>
            <p
              :for={err <- upload_errors(@uploads.data_file_upload, entry)}
              class="alert alert-danger"
            >
              {error_to_string(err)}
            </p>
          </article>

          <%!-- Phoenix.Component.upload_errors/1 returns a list of error atoms --%>
          <p :for={err <- upload_errors(@uploads.data_file_upload)} class="alert alert-danger">
            {error_to_string(err)}
          </p>
        </div>

        <.input
          field={@form[:type]}
          type="select"
          label="Type"
          options={activity_types()}
        />

        <.input field={@form[:start_time]} type="datetime-local" label="Start time" />
        <.input field={@form[:end_time]} type="datetime-local" label="End time" />
        <.input field={@form[:distance]} type="number" label="Distance" step="any" />
        <.input field={@form[:notes]} type="textarea" label="Notes" />

        <.input
          field={@form[:gear_item_ids]}
          type="select"
          multiple
          options={@gear_items}
          value={Phoenix.HTML.Form.input_value(@form, :gear_item_ids) || []}
          label="Gear Items"
        />

        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Activity</.button>
          <.button navigate={return_path(@current_scope, @return_to, @activity)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> assign(:gear_items, gear_items(socket.assigns.current_scope))
     |> apply_action(socket.assigns.live_action, params)
     |> assign(:uploaded_files, [])
     |> allow_upload(:data_file_upload,
       accept: ~w(.fit),
       max_entries: 1,
       max_file_size: 100_000_000,
       chunk_timeout: 300_000
     )}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    activity = Activities.get_activity!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Activity")
    |> assign(:activity, activity)
    |> assign(:form, to_form(Activities.change_activity(socket.assigns.current_scope, activity)))
  end

  defp apply_action(socket, :new, _params) do
    activity = %Activity{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Activity")
    |> assign(:activity, activity)
    |> assign(:form, to_form(Activities.change_activity(socket.assigns.current_scope, activity)))
  end

  @impl true
  def handle_event("validate", %{"activity" => activity_params}, socket) do
    changeset =
      Activities.change_activity(
        socket.assigns.current_scope,
        socket.assigns.activity,
        activity_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"activity" => activity_params}, socket) do
    file_path = consume_data_file(socket)

    activity_params =
      if file_path,
        do: Map.put(activity_params, "data_file", file_path),
        else: activity_params

    save_activity(socket, socket.assigns.live_action, activity_params)
  end

  @impl true
  def handle_event("cancel-upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :data_file_upload, ref)}
  end

  defp consume_data_file(socket) do
    consume_uploaded_entries(socket, :data_file_upload, fn %{path: path}, entry ->
      data_file = Path.basename(path) <> Path.extname(entry.client_name)

      env = Application.get_env(:runny, :env)

      dest =
        if env == :dev || env == :test do
          Path.join("priv/static/uploads", data_file)
        else
          Path.join("/app/uploads", data_file)
        end

      File.cp!(path, dest)

      {:ok, "/uploads/#{data_file}"}
    end)
    |> List.first()
  end

  defp save_activity(socket, :edit, activity_params) do
    case Activities.update_activity(
           socket.assigns.current_scope,
           socket.assigns.activity,
           activity_params
         ) do
      {:ok, activity} ->
        {:noreply,
         socket
         |> put_flash(:info, "Activity updated successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, activity)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_activity(socket, :new, activity_params) do
    case Activities.create_activity(socket.assigns.current_scope, activity_params) do
      {:ok, activity} ->
        {:noreply,
         socket
         |> put_flash(:info, "Activity created successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, activity)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp activity_types do
    [
      "": "",
      Run: "Run",
      "Trail Run": "Trail Run"
    ]
  end

  defp gear_items(scope) do
    Runny.GearItems.list_gear_items(scope)
    |> Enum.map(&{&1.name, &1.id})
  end

  defp return_path(_scope, "index", _activity), do: ~p"/activities"
  defp return_path(_scope, "show", activity), do: ~p"/activities/#{activity}"

  defp error_to_string(:too_large), do: "Too large"
  defp error_to_string(:too_many_files), do: "You have selected too many files"
  defp error_to_string(:not_accepted), do: "You have selected an unacceptable file type"
end
