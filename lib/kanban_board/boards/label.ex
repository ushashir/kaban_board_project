defmodule KanbanBoard.Boards.Label do
  use Ecto.Schema
  import Ecto.Changeset

  schema "labels" do
    field :name, :string
    field :color, :string

    belongs_to :board, KanbanBoard.Boards.Board

    many_to_many :cards, KanbanBoard.Boards.Card,
      join_through: "card_labels"

    timestamps()
  end

  def changeset(label, attrs) do
    label
    |> cast(attrs, [:name, :color, :board_id])
    |> validate_required([:name, :color, :board_id])
    |> validate_length(:name, min: 1, max: 50)
  end
end
