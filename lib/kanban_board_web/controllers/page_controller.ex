defmodule KanbanBoardWeb.PageController do
  use KanbanBoardWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
