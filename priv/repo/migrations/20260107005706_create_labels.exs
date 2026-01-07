defmodule KanbanBoard.Repo.Migrations.CreateLabels do
  use Ecto.Migration

  def change do
    create table(:labels) do
      add :name, :string, null: false
      add :color, :string, null: false
      add :board_id, references(:boards, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:labels, [:board_id])
  end
end
