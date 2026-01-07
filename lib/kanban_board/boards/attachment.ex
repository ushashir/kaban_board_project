defmodule KanbanBoard.Boards.Attachment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "attachments" do
    field :filename, :string
    field :file_url, :string
    field :file_size, :integer
    field :content_type, :string

    belongs_to :card, KanbanBoard.Boards.Card
    belongs_to :user, KanbanBoard.Accounts.User

    timestamps()
  end

  def changeset(attachment, attrs) do
    attachment
    |> cast(attrs, [:filename, :file_url, :file_size, :content_type, :card_id, :user_id])
    |> validate_required([:filename, :file_url, :file_size, :content_type, :card_id])
  end
end
