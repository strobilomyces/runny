defmodule RunnyWeb.Router do
  use RunnyWeb, :router

  import RunnyWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {RunnyWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", RunnyWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  scope "/api", RunnyWeb.Api do
    pipe_through :api
    get "/activities/:activity_id/geojson", MapController, :activity_geojson
  end

  # Other scopes may use custom stacks.
  # scope "/api", RunnyWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:runny, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: RunnyWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", RunnyWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{RunnyWeb.UserAuth, :require_authenticated}] do
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email

      live "/activities", ActivityLive.Index, :index
      live "/activities/new", ActivityLive.Form, :new
      live "/activities/:id", ActivityLive.Show, :show
      live "/activities/:id/edit", ActivityLive.Form, :edit

      live "/activity_photos", ActivityPhotoLive.Index, :index
      live "/activity_photos/new", ActivityPhotoLive.Form, :new
      live "/activity_photos/:id", ActivityPhotoLive.Show, :show
      live "/activity_photos/:id/edit", ActivityPhotoLive.Form, :edit

      live "/gear_items", GearItemLive.Index, :index
      live "/gear_items/new", GearItemLive.Form, :new
      live "/gear_items/:id", GearItemLive.Show, :show
      live "/gear_items/:id/edit", GearItemLive.Form, :edit
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", RunnyWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{RunnyWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end
end
