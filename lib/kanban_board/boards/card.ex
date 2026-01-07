defmodule KanbanBoard.Boards.Card do
  use Ecto.Schema
  import Ecto.Changeset

  schema "cards" do
    field :title, :string
    field :description, :string
    field :position, :integer
    field :due_date, :date
    field :archived, :boolean, default: false

    belongs_to :column, KanbanBoard.Boards.Column
    belongs_to :creator, KanbanBoard.Accounts.User

    has_many :comments, KanbanBoard.Boards.Comment
    has_many :attachments, KanbanBoard.Boards.Attachment

    many_to_many :labels, KanbanBoard.Boards.Label,
      join_through: "card_labels",
      on_replace: :delete

    many_to_many :assignees, KanbanBoard.Accounts.User,
      join_through: "card_assignees",
      on_replace: :delete

    timestamps()
  end

  def changeset(card, attrs) do
    card
    |> cast(attrs, [:title, :description, :position, :due_date, :archived, :column_id, :creator_id])
    |> validate_required([:title, :position, :column_id])
    |> validate_length(:title, min: 1, max: 255)
  end
end
