defmodule KanbanBoard.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :hashed_password, :string
    field :name, :string
    field :avatar_url, :string
    field :password, :string, virtual: true, redact: true

    has_many :boards, KanbanBoard.Boards.Board
    has_many :created_cards, KanbanBoard.Boards.Card, foreign_key: :creator_id
    has_many :comments, KanbanBoard.Boards.Comment
    has_many :attachments, KanbanBoard.Boards.Attachment

    many_to_many :assigned_cards, KanbanBoard.Boards.Card,
      join_through: "card_assignees"

    many_to_many :member_boards, KanbanBoard.Boards.Board,
      join_through: "board_members"

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :name, :avatar_url, :password])
    |> validate_required([:email])
    |> validate_email()
  end

  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :name, :avatar_url, :password])
    |> validate_required([:email, :password])
    |> validate_email()
    |> validate_password()
    |> hash_password()
  end

  defp validate_email(changeset) do
    changeset
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must be a valid email")
    |> validate_length(:email, max: 160)
    |> unsafe_validate_unique(:email, KanbanBoard.Repo)
    |> unique_constraint(:email)
  end

  defp validate_password(changeset) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 8, max: 72)
  end

  defp hash_password(changeset) do
    password = get_change(changeset, :password)

    if password && changeset.valid? do
      changeset
      |> put_change(:hashed_password, Bcrypt.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  def valid_password?(%__MODULE__{hashed_password: hashed_password}, password)
      when is_binary(hashed_password) and byte_size(password) > 0 do
    Bcrypt.verify_pass(password, hashed_password)
  end

  def valid_password?(_, _) do
    Bcrypt.no_user_verify()
    false
  end
end
