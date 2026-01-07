defmodule KanbanBoard.Repo.Migrations.CreateAttachments do
  use Ecto.Migration

  def change do
    create table(:attachments) do
      add :filename, :string, null: false
      add :file_url, :text, null: false
      add :file_size, :bigint, null: false
      add :content_type, :string, null: false
      add :card_id, references(:cards, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :nilify_all)

      timestamps()
    end

    create index(:attachments, [:card_id])
    create index(:attachments, [:user_id])
  end
end
