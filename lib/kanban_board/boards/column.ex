defmodule KanbanBoard.Boards.Column do
  use Ecto.Schema
  import Ecto.Changeset

  schema "columns" do
    field :title, :string
    field :position, :integer

    belongs_to :board, KanbanBoard.Boards.Board
    has_many :cards, KanbanBoard.Boards.Card

    timestamps()
  end

  def changeset(column, attrs) do
    column
    |> cast(attrs, [:title, :position, :board_id])
    |> validate_required([:title, :position, :board_id])
    |> validate_length(:title, min: 1, max: 255)
  end
end
