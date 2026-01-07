defmodule KanbanBoard.Repo.Migrations.CreateBoardMembers do
  use Ecto.Migration

  def change do
    create table(:board_members, primary_key: false) do
      add :board_id, references(:boards, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :role, :string, null: false, default: "member"

      timestamps()
    end

    create unique_index(:board_members, [:board_id, :user_id])
    create index(:board_members, [:user_id])
  end
end
