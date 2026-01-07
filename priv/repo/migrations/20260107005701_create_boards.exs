defmodule KanbanBoard.Repo.Migrations.CreateBoards do
  use Ecto.Migration

  def change do
    create table(:boards) do
      add :title, :string, null: false
      add :description, :text
      add :background_color, :string, default: "#3b82f6"
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:boards, [:user_id])
  end
end
