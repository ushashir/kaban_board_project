defmodule KanbanBoardWeb.LiveHelpers do
  import Phoenix.Component

  def assign_current_user(socket, session) do
    case session["user_id"] do
      nil -> socket
      user_id ->
        user = KanbanBoard.Accounts.get_user!(user_id)
        Phoenix.Component.assign(socket, :current_user, user)
    end
  end

  def require_authenticated_user(socket) do
    if socket.assigns[:current_user] do
      socket
    else
      socket
      |> Phoenix.LiveView.put_flash(:error, "You must log in to access this page.")
      |> Phoenix.LiveView.redirect(to: "/login")
    end
  end
end
