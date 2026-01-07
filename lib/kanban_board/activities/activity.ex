defmodule KanbanBoard.Activities.Activity do
  use Ecto.Schema
  import Ecto.Changeset

  schema "activities" do
    field :action, :string
    field :entity_type, :string
    field :entity_id, :integer
    field :metadata, :map

    belongs_to :board, KanbanBoard.Boards.Board
    belongs_to :user, KanbanBoard.Accounts.User

    timestamps()
  end

  def changeset(activity, attrs) do
    activity
    |> cast(attrs, [:action, :entity_type, :entity_id, :metadata, :board_id, :user_id])
    |> validate_required([:action, :entity_type, :entity_id, :board_id])
  end
end
