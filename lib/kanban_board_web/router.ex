defmodule KanbanBoardWeb.Router do
  use KanbanBoardWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {KanbanBoardWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", KanbanBoardWeb do
    pipe_through :browser

    live "/", HomeLive
    live "/login", LoginLive
    live "/register", RegisterLive
    live "/boards", BoardLive.Index
    live "/boards/:id", BoardLive.Show
  end

  if Application.compile_env(:kanban_board, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: KanbanBoardWeb.Telemetry
    end
  end
end
