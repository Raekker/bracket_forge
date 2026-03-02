defmodule BracketForge.Tournaments.Tournament do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tournaments" do
    field :name, :string
    field :description, :string
    field :planned_start, :utc_datetime
    field :status, Ecto.Enum, values: [:planned, :started, :finished]
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(tournament, attrs, user_scope) do
    tournament
    |> cast(attrs, [:name, :description, :planned_start, :status])
    |> validate_required([:name, :description, :planned_start, :status])
    |> put_change(:user_id, user_scope.user.id)
  end
end
