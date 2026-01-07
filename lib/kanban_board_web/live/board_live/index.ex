defmodule KanbanBoardWeb.BoardLive.Index do
  use KanbanBoardWeb, :live_view
  alias KanbanBoard.Boards
  alias KanbanBoard.Boards.Board

  def mount(_params, session, socket) do
    socket = assign_current_user(socket, session)

    if socket.assigns[:current_user] do
      boards = Boards.list_boards(socket.assigns.current_user.id)
      {:ok, assign(socket, boards: boards, show_modal: false)}
    else
      {:ok, redirect(socket, to: ~p"/login")}
    end
  end

  def handle_event("new_board", _params, socket) do
    {:noreply, assign(socket, show_modal: true)}
  end

  def handle_event("close_modal", _params, socket) do
    {:noreply, assign(socket, show_modal: false)}
  end

  def handle_event("create_board", %{"title" => title, "description" => description}, socket) do
    attrs = %{
      title: title,
      description: description,
      user_id: socket.assigns.current_user.id
    }

    case Boards.create_board(attrs) do
      {:ok, board} ->
        boards = Boards.list_boards(socket.assigns.current_user.id)

        {:noreply,
         socket
         |> assign(boards: boards, show_modal: false)
         |> put_flash(:info, "Board created successfully")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Error creating board")}
    end
  end

  def handle_event("delete_board", %{"id" => id}, socket) do
    board = Boards.get_board!(id)
    {:ok, _} = Boards.delete_board(board)
    boards = Boards.list_boards(socket.assigns.current_user.id)

    {:noreply, assign(socket, boards: boards)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-100">
      <nav class="bg-white shadow-sm">
        <div class="max-w-7xl mx-auto px-4 py-4 flex justify-between items-center">
          <h1 class="text-2xl font-bold text-gray-900">My Boards</h1>
          <button
            phx-click="new_board"
            class="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700 transition"
          >
            + New Board
          </button>
        </div>
      </nav>

      <div class="max-w-7xl mx-auto px-4 py-8">
        <%= if @boards == [] do %>
          <div class="text-center py-16">
            <p class="text-gray-500 text-lg mb-4">No boards yet</p>
            <button
              phx-click="new_board"
              class="bg-blue-600 text-white px-6 py-3 rounded-md hover:bg-blue-700 transition"
            >
              Create Your First Board
            </button>
          </div>
        <% else %>
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <%= for board <- @boards do %>
              <div class="bg-white rounded-lg shadow-md overflow-hidden hover:shadow-lg transition">
                <.link
                  navigate={~p"/boards/#{board.id}"}
                  class="block p-6"
                  style={"background: linear-gradient(135deg, #{board.background_color} 0%, #{board.background_color}dd 100%)"}
                >
                  <h3 class="text-xl font-semibold text-white mb-2"><%= board.title %></h3>
                  <%= if board.description do %>
                    <p class="text-white text-opacity-90 text-sm"><%= board.description %></p>
                  <% end %>
                </.link>
                <div class="px-6 py-3 bg-gray-50 flex justify-end">
                  <button
                    phx-click="delete_board"
                    phx-value-id={board.id}
                    data-confirm="Are you sure?"
                    class="text-red-600 hover:text-red-800 text-sm"
                  >
                    Delete
                  </button>
                </div>
              </div>
            <% end %>
          </div>
        <% end %>
      </div>

      <%= if @show_modal do %>
        <div
          class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50"
          phx-click="close_modal"
        >
          <div class="bg-white rounded-lg p-8 max-w-md w-full" phx-click="cancel">
            <h2 class="text-2xl font-bold mb-4">Create New Board</h2>

            <form phx-submit="create_board" class="space-y-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Title</label>
                <input
                  type="text"
                  name="title"
                  required
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
              </div>

              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  Description (optional)
                </label>
                <textarea
                  name="description"
                  rows="3"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                ></textarea>
              </div>

              <div class="flex justify-end space-x-3">
                <button
                  type="button"
                  phx-click="close_modal"
                  class="px-4 py-2 border border-gray-300 rounded-md hover:bg-gray-50"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700"
                >
                  Create Board
                </button>
              </div>
            </form>
          </div>
        </div>
      <% end %>
    </div>
    """
  end

  defp assign_current_user(socket, session) do
    case session["user_id"] do
      nil -> socket
      user_id ->
        user = KanbanBoard.Accounts.get_user!(user_id)
        assign(socket, :current_user, user)
    end
  end
end
