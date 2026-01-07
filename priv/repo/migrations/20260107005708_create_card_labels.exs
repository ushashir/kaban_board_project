defmodule KanbanBoard.Repo.Migrations.CreateCardLabels do
  use Ecto.Migration

  def change do
    create table(:card_labels, primary_key: false) do
      add :card_id, references(:cards, on_delete: :delete_all), null: false
      add :label_id, references(:labels, on_delete: :delete_all), null: false
    end

    create unique_index(:card_labels, [:card_id, :label_id])
    create index(:card_labels, [:label_id])
  end
end
