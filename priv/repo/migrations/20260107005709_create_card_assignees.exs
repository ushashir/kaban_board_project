defmodule KanbanBoard.Repo.Migrations.CreateCardAssignees do
  use Ecto.Migration

  def change do
    create table(:card_assignees, primary_key: false) do
      add :card_id, references(:cards, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false
    end

    create unique_index(:card_assignees, [:card_id, :user_id])
    create index(:card_assignees, [:user_id])
  end
end
