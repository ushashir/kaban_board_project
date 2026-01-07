defmodule KanbanBoard.Boards.Comment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "comments" do
    field :content, :string

    belongs_to :card, KanbanBoard.Boards.Card
    belongs_to :user, KanbanBoard.Accounts.User

    timestamps()
  end

  def changeset(comment, attrs) do
    comment
    |> cast(attrs, [:content, :card_id, :user_id])
    |> validate_required([:content, :card_id])
    |> validate_length(:content, min: 1)
  end
end
