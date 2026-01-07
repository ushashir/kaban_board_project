defmodule KanbanBoard.Repo.Migrations.CreateColumns do
  use Ecto.Migration

  def change do
    create table(:columns) do
      add :title, :string, null: false
      add :position, :integer, null: false
      add :board_id, references(:boards, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:columns, [:board_id])
    create index(:columns, [:board_id, :position])
  end
end
