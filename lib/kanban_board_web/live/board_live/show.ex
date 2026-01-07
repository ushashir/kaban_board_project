defmodule KanbanBoardWeb.BoardLive.Show do
  use KanbanBoardWeb, :live_view
  alias KanbanBoard.Boards
  alias Phoenix.PubSub

  def mount(%{"id" => id}, session, socket) do
    socket = assign_current_user(socket, session)

    if socket.assigns[:current_user] do
      board = Boards.get_board!(id)
      columns = Boards.list_columns(id)

      if connected?(socket) do
        PubSub.subscribe(KanbanBoard.PubSub, "board:#{id}")
      end

      {:ok,
       assign(socket,
         board: board,
         columns: columns,
         show_column_form: false,
         show_card_modal: false,
         selected_card: nil
       )}
    else
      {:ok, redirect(socket, to: ~p"/login")}
    end
  end

  def handle_event("new_column", _params, socket) do
    {:noreply, assign(socket, show_column_form: true)}
  end

  def handle_event("cancel_column", _params, socket) do
    {:noreply, assign(socket, show_column_form: false)}
  end

  def handle_event("create_column", %{"title" => title}, socket) do
    position = length(socket.assigns.columns)

    attrs = %{
      title: title,
      position: position,
      board_id: socket.assigns.board.id
    }

    case Boards.create_column(attrs) do
      {:ok, _column} ->
        columns = Boards.list_columns(socket.assigns.board.id)
        broadcast_update(socket.assigns.board.id, {:columns_updated, columns})

        {:noreply, assign(socket, columns: columns, show_column_form: false)}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Error creating column")}
    end
  end

  def handle_event("create_card", %{"column_id" => column_id, "title" => title}, socket) do
    column = Boards.get_column!(column_id)
    position = length(column.cards)

    attrs = %{
      title: title,
      position: position,
      column_id: column_id,
      creator_id: socket.assigns.current_user.id
    }

    case Boards.create_card(attrs) do
      {:ok, _card} ->
        columns = Boards.list_columns(socket.assigns.board.id)
        broadcast_update(socket.assigns.board.id, {:columns_updated, columns})

        {:noreply, assign(socket, columns: columns)}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Error creating card")}
    end
  end

  def handle_event("show_card", %{"id" => id}, socket) do
    card = Boards.get_card!(id)
    {:noreply, assign(socket, show_card_modal: true, selected_card: card)}
  end

  def handle_event("close_card_modal", _params, socket) do
    {:noreply, assign(socket, show_card_modal: false, selected_card: nil)}
  end

  def handle_event("delete_column", %{"id" => id}, socket) do
    column = Boards.get_column!(id)
    {:ok, _} = Boards.delete_column(column)
    columns = Boards.list_columns(socket.assigns.board.id)
    broadcast_update(socket.assigns.board.id, {:columns_updated, columns})

    {:noreply, assign(socket, columns: columns)}
  end

  def handle_info({:columns_updated, columns}, socket) do
    {:noreply, assign(socket, columns: columns)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-100">
      <nav class="bg-white shadow-sm">
        <div class="max-w-7xl mx-auto px-4 py-4 flex justify-between items-center">
          <div class="flex items-center space-x-4">
            <.link navigate={~p"/boards"} class="text-gray-600 hover:text-gray-900">
              ← Back
            </.link>
            <h1 class="text-2xl font-bold text-gray-900"><%= @board.title %></h1>
          </div>
        </div>
      </nav>

      <div class="p-6">
        <div class="flex space-x-4 overflow-x-auto pb-4">
          <%= for column <- @columns do %>
            <div class="flex-shrink-0 w-80">
              <div class="bg-gray-200 rounded-lg p-4">
                <div class="flex justify-between items-center mb-4">
                  <h3 class="font-semibold text-gray-900"><%= column.title %></h3>
                  <button
                    phx-click="delete_column"
                    phx-value-id={column.id}
                    data-confirm="Delete this column and all its cards?"
                    class="text-gray-500 hover:text-red-600"
                  >
                    ×
                  </button>
                </div>

                <div class="space-y-2 mb-4">
                  <%= for card <- column.cards do %>
                    <div
                      phx-click="show_card"
                      phx-value-id={card.id}
                      class="bg-white p-3 rounded shadow-sm hover:shadow-md transition cursor-pointer"
                    >
                      <p class="font-medium text-gray-900"><%= card.title %></p>
                      <%= if card.description do %>
                        <p class="text-sm text-gray-600 mt-1 line-clamp-2">
                          <%= card.description %>
                        </p>
                      <% end %>

                      <%= if card.labels != [] do %>
                        <div class="flex flex-wrap gap-1 mt-2">
                          <%= for label <- card.labels do %>
                            <span
                              class="px-2 py-1 text-xs rounded text-white"
                              style={"background-color: #{label.color}"}
                            >
                              <%= label.name %>
                            </span>
                          <% end %>
                        </div>
                      <% end %>
                    </div>
                  <% end %>
                </div>

                <form
                  phx-submit="create_card"
                  class="mt-2"
                  phx-value-column_id={column.id}
                >
                  <input
                    type="hidden"
                    name="column_id"
                    value={column.id}
                  />
                  <input
                    type="text"
                    name="title"
                    placeholder="+ Add a card"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                </form>
              </div>
            </div>
          <% end %>

          <%= if @show_column_form do %>
            <div class="flex-shrink-0 w-80">
              <div class="bg-gray-200 rounded-lg p-4">
                <form phx-submit="create_column" class="space-y-2">
                  <input
                    type="text"
                    name="title"
                    placeholder="Column title"
                    autofocus
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                  <div class="flex space-x-2">
                    <button
                      type="submit"
                      class="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700"
                    >
                      Add
                    </button>
                    <button
                      type="button"
                      phx-click="cancel_column"
                      class="bg-gray-300 text-gray-700 px-4 py-2 rounded-md hover:bg-gray-400"
                    >
                      Cancel
                    </button>
                  </div>
                </form>
              </div>
            </div>
          <% else %>
            <div class="flex-shrink-0 w-80">
              <button
                phx-click="new_column"
                class="w-full bg-gray-200 bg-opacity-50 hover:bg-opacity-100 rounded-lg p-4 text-gray-700 font-semibold transition"
              >
                + Add Column
              </button>
            </div>
          <% end %>
        </div>
      </div>

      <%= if @show_card_modal && @selected_card do %>
        <div
          class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50"
          phx-click="close_card_modal"
        >
          <div
            class="bg-white rounded-lg p-8 max-w-2xl w-full max-h-[90vh] overflow-y-auto"
            phx-click="cancel"
          >
            <div class="flex justify-between items-start mb-4">
              <h2 class="text-2xl font-bold"><%= @selected_card.title %></h2>
              <button phx-click="close_card_modal" class="text-gray-500 hover:text-gray-700">
                ×
              </button>
            </div>

            <%= if @selected_card.description do %>
              <div class="mb-6">
                <h3 class="font-semibold text-gray-700 mb-2">Description</h3>
                <p class="text-gray-600"><%= @selected_card.description %></p>
              </div>
            <% end %>

            <%= if @selected_card.labels != [] do %>
              <div class="mb-6">
                <h3 class="font-semibold text-gray-700 mb-2">Labels</h3>
                <div class="flex flex-wrap gap-2">
                  <%= for label <- @selected_card.labels do %>
                    <span
                      class="px-3 py-1 text-sm rounded text-white"
                      style={"background-color: #{label.color}"}
                    >
                      <%= label.name %>
                    </span>
                  <% end %>
                </div>
              </div>
            <% end %>

            <%= if @selected_card.due_date do %>
              <div class="mb-6">
                <h3 class="font-semibold text-gray-700 mb-2">Due Date</h3>
                <p class="text-gray-600"><%= @selected_card.due_date %></p>
              </div>
            <% end %>

            <div class="mb-6">
              <h3 class="font-semibold text-gray-700 mb-2">
                Comments (<%= length(@selected_card.comments) %>)
              </h3>
              <div class="space-y-3">
                <%= for comment <- @selected_card.comments do %>
                  <div class="bg-gray-50 p-3 rounded">
                    <p class="text-sm font-semibold text-gray-700">
                      <%= if comment.user, do: comment.user.name || comment.user.email, else: "Unknown" %>
                    </p>
                    <p class="text-gray-600 mt-1"><%= comment.content %></p>
                  </div>
                <% end %>
              </div>
            </div>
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

  defp broadcast_update(board_id, message) do
    PubSub.broadcast(KanbanBoard.PubSub, "board:#{board_id}", message)
  end
end
