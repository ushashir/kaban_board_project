defmodule KanbanBoardWeb.HomeLive do
  use KanbanBoardWeb, :live_view

  def mount(_params, session, socket) do
    socket = assign(socket, :current_user, get_current_user(session))

    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100">
      <div class="max-w-7xl mx-auto px-4 py-16">
        <div class="text-center">
          <h1 class="text-6xl font-bold text-gray-900 mb-4">
            Kanban Board
          </h1>
          <p class="text-xl text-gray-600 mb-8">
            Organize your tasks with beautiful, interactive boards
          </p>

          <%= if @current_user do %>
            <.link
              navigate={~p"/boards"}
              class="inline-block bg-blue-600 text-white px-8 py-3 rounded-lg text-lg font-semibold hover:bg-blue-700 transition"
            >
              Go to My Boards
            </.link>
          <% else %>
            <div class="space-x-4">
              <.link
                navigate={~p"/login"}
                class="inline-block bg-blue-600 text-white px-8 py-3 rounded-lg text-lg font-semibold hover:bg-blue-700 transition"
              >
                Login
              </.link>
              <.link
                navigate={~p"/register"}
                class="inline-block bg-gray-200 text-gray-800 px-8 py-3 rounded-lg text-lg font-semibold hover:bg-gray-300 transition"
              >
                Register
              </.link>
            </div>
          <% end %>
        </div>

        <div class="mt-20 grid grid-cols-1 md:grid-cols-3 gap-8">
          <div class="bg-white p-6 rounded-lg shadow-md">
            <div class="text-3xl mb-4">📋</div>
            <h3 class="text-xl font-semibold mb-2">Create Boards</h3>
            <p class="text-gray-600">Organize projects with custom boards and columns</p>
          </div>

          <div class="bg-white p-6 rounded-lg shadow-md">
            <div class="text-3xl mb-4">🎯</div>
            <h3 class="text-xl font-semibold mb-2">Manage Tasks</h3>
            <p class="text-gray-600">Create cards, add labels, and track progress</p>
          </div>

          <div class="bg-white p-6 rounded-lg shadow-md">
            <div class="text-3xl mb-4">🚀</div>
            <h3 class="text-xl font-semibold mb-2">Collaborate</h3>
            <p class="text-gray-600">Work together with real-time updates</p>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp get_current_user(session) do
    case session["user_id"] do
      nil -> nil
      user_id -> KanbanBoard.Accounts.get_user!(user_id)
    end
  end
end
