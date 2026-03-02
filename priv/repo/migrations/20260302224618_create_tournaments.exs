defmodule BracketForge.Repo.Migrations.CreateTournaments do
  use Ecto.Migration

  def change do
    create table(:tournaments) do
      add :name, :string
      add :description, :text
      add :planned_start, :utc_datetime
      add :status, :string
      add :user_id, references(:users, type: :id, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:tournaments, [:user_id])
  end
end
