defmodule KanbanBoard.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :email, :string, null: false
      add :hashed_password, :string, null: false
      add :name, :string
      add :avatar_url, :text

      timestamps()
    end

    create unique_index(:users, [:email])
  end
end
