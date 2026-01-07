defmodule KanbanBoard.Activities do
  import Ecto.Query, warn: false
  alias KanbanBoard.Repo
  alias KanbanBoard.Activities.Activity

  def list_activities(board_id, limit \\ 50) do
    from(a in Activity,
      where: a.board_id == ^board_id,
      order_by: [desc: a.inserted_at],
      limit: ^limit,
      preload: [:user]
    )
    |> Repo.all()
  end

  def create_activity(attrs \\ %{}) do
    %Activity{}
    |> Activity.changeset(attrs)
    |> Repo.insert()
  end

  def log_activity(action, entity_type, entity_id, board_id, user_id, metadata \\ %{}) do
    create_activity(%{
      action: action,
      entity_type: entity_type,
      entity_id: entity_id,
      board_id: board_id,
      user_id: user_id,
      metadata: metadata
    })
  end
end
