defmodule KanbanBoard.Repo.Migrations.CreateActivities do
  use Ecto.Migration

  def change do
    create table(:activities) do
      add :action, :string, null: false
      add :entity_type, :string, null: false
      add :entity_id, :bigint, null: false
      add :metadata, :map
      add :board_id, references(:boards, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :nilify_all)

      timestamps()
    end

    create index(:activities, [:board_id])
    create index(:activities, [:board_id, :inserted_at])
    create index(:activities, [:user_id])
  end
end
