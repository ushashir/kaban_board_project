defmodule KanbanBoard.Boards do
  import Ecto.Query, warn: false
  alias KanbanBoard.Repo
  alias KanbanBoard.Boards.{Board, Column, Card, Label, Comment, Attachment}

  # Boards

  def list_boards(user_id) do
    from(b in Board,
      where: b.user_id == ^user_id,
      order_by: [desc: b.inserted_at],
      preload: [:columns, :labels]
    )
    |> Repo.all()
  end

  def get_board!(id) do
    Board
    |> Repo.get!(id)
    |> Repo.preload([
      :user,
      columns: [cards: [:labels, :assignees, :comments]],
      labels: []
    ])
  end

  def create_board(attrs \\ %{}) do
    %Board{}
    |> Board.changeset(attrs)
    |> Repo.insert()
  end

  def update_board(%Board{} = board, attrs) do
    board
    |> Board.changeset(attrs)
    |> Repo.update()
  end

  def delete_board(%Board{} = board) do
    Repo.delete(board)
  end

  # Columns

  def list_columns(board_id) do
    from(c in Column,
      where: c.board_id == ^board_id,
      order_by: [asc: c.position],
      preload: [cards: [:labels, :assignees]]
    )
    |> Repo.all()
  end

  def get_column!(id) do
    Column
    |> Repo.get!(id)
    |> Repo.preload(cards: [:labels, :assignees])
  end

  def create_column(attrs \\ %{}) do
    %Column{}
    |> Column.changeset(attrs)
    |> Repo.insert()
  end

  def update_column(%Column{} = column, attrs) do
    column
    |> Column.changeset(attrs)
    |> Repo.update()
  end

  def delete_column(%Column{} = column) do
    Repo.delete(column)
  end

  def reorder_columns(board_id, column_ids) do
    Enum.with_index(column_ids, fn id, index ->
      from(c in Column, where: c.id == ^id and c.board_id == ^board_id)
      |> Repo.update_all(set: [position: index])
    end)

    :ok
  end

  # Cards

  def list_cards(column_id) do
    from(c in Card,
      where: c.column_id == ^column_id and c.archived == false,
      order_by: [asc: c.position],
      preload: [:labels, :assignees, :comments]
    )
    |> Repo.all()
  end

  def get_card!(id) do
    Card
    |> Repo.get!(id)
    |> Repo.preload([:column, :creator, :labels, :assignees, :comments, :attachments])
  end

  def create_card(attrs \\ %{}) do
    %Card{}
    |> Card.changeset(attrs)
    |> Repo.insert()
  end

  def update_card(%Card{} = card, attrs) do
    card
    |> Card.changeset(attrs)
    |> Repo.update()
  end

  def delete_card(%Card{} = card) do
    Repo.delete(card)
  end

  def move_card(card_id, new_column_id, new_position) do
    card = get_card!(card_id)

    card
    |> Card.changeset(%{column_id: new_column_id, position: new_position})
    |> Repo.update()
  end

  def reorder_cards(column_id, card_ids) do
    Enum.with_index(card_ids, fn id, index ->
      from(c in Card, where: c.id == ^id and c.column_id == ^column_id)
      |> Repo.update_all(set: [position: index])
    end)

    :ok
  end

  # Labels

  def list_labels(board_id) do
    from(l in Label,
      where: l.board_id == ^board_id,
      order_by: [asc: l.name]
    )
    |> Repo.all()
  end

  def create_label(attrs \\ %{}) do
    %Label{}
    |> Label.changeset(attrs)
    |> Repo.insert()
  end

  def update_label(%Label{} = label, attrs) do
    label
    |> Label.changeset(attrs)
    |> Repo.update()
  end

  def delete_label(%Label{} = label) do
    Repo.delete(label)
  end

  # Comments

  def list_comments(card_id) do
    from(c in Comment,
      where: c.card_id == ^card_id,
      order_by: [asc: c.inserted_at],
      preload: [:user]
    )
    |> Repo.all()
  end

  def create_comment(attrs \\ %{}) do
    %Comment{}
    |> Comment.changeset(attrs)
    |> Repo.insert()
  end

  def delete_comment(%Comment{} = comment) do
    Repo.delete(comment)
  end
end
