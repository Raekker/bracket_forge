defmodule BracketForge.TournamentsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BracketForge.Tournaments` context.
  """

  @doc """
  Generate a tournament.
  """
  def tournament_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        description: "some description",
        name: "some name",
        planned_start: ~U[2026-03-01 22:46:00Z],
        status: :planned
      })

    {:ok, tournament} = BracketForge.Tournaments.create_tournament(scope, attrs)
    tournament
  end
end
