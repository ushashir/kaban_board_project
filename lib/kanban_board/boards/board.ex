defmodule KanbanBoard.Boards.Board do
  use Ecto.Schema
  import Ecto.Changeset

  schema "boards" do
    field :title, :string
    field :description, :string
    field :background_color, :string, default: "#3b82f6"

    belongs_to :user, KanbanBoard.Accounts.User
    has_many :columns, KanbanBoard.Boards.Column
    has_many :labels, KanbanBoard.Boards.Label
    has_many :activities, KanbanBoard.Activities.Activity

    many_to_many :members, KanbanBoard.Accounts.User,
      join_through: "board_members"

    timestamps()
  end

  def changeset(board, attrs) do
    board
    |> cast(attrs, [:title, :description, :background_color, :user_id])
    |> validate_required([:title, :user_id])
    |> validate_length(:title, min: 1, max: 255)
  end
end
