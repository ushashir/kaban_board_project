defmodule KanbanBoard.Repo.Migrations.CreateCards do
  use Ecto.Migration

  def change do
    create table(:cards) do
      add :title, :string, null: false
      add :description, :text
      add :position, :integer, null: false
      add :due_date, :date
      add :archived, :boolean, default: false, null: false
      add :column_id, references(:columns, on_delete: :delete_all), null: false
      add :creator_id, references(:users, on_delete: :nilify_all)

      timestamps()
    end

    create index(:cards, [:column_id])
    create index(:cards, [:column_id, :position])
    create index(:cards, [:creator_id])
    create index(:cards, [:archived])
  end
end
