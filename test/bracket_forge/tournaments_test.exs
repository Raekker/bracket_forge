defmodule BracketForge.TournamentsTest do
  use BracketForge.DataCase

  alias BracketForge.Tournaments

  describe "tournaments" do
    alias BracketForge.Tournaments.Tournament

    import BracketForge.AccountsFixtures, only: [user_scope_fixture: 0]
    import BracketForge.TournamentsFixtures

    @invalid_attrs %{name: nil, status: nil, description: nil, planned_start: nil}

    test "list_tournaments/1 returns all scoped tournaments" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      tournament = tournament_fixture(scope)
      other_tournament = tournament_fixture(other_scope)
      assert Tournaments.list_tournaments(scope) == [tournament]
      assert Tournaments.list_tournaments(other_scope) == [other_tournament]
    end

    test "get_tournament!/2 returns the tournament with given id" do
      scope = user_scope_fixture()
      tournament = tournament_fixture(scope)
      other_scope = user_scope_fixture()
      assert Tournaments.get_tournament!(scope, tournament.id) == tournament

      assert_raise Ecto.NoResultsError, fn ->
        Tournaments.get_tournament!(other_scope, tournament.id)
      end
    end

    test "create_tournament/2 with valid data creates a tournament" do
      valid_attrs = %{
        name: "some name",
        status: :planned,
        description: "some description",
        planned_start: ~U[2026-03-01 22:46:00Z]
      }

      scope = user_scope_fixture()

      assert {:ok, %Tournament{} = tournament} = Tournaments.create_tournament(scope, valid_attrs)
      assert tournament.name == "some name"
      assert tournament.status == :planned
      assert tournament.description == "some description"
      assert tournament.planned_start == ~U[2026-03-01 22:46:00Z]
      assert tournament.user_id == scope.user.id
    end

    test "create_tournament/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Tournaments.create_tournament(scope, @invalid_attrs)
    end

    test "update_tournament/3 with valid data updates the tournament" do
      scope = user_scope_fixture()
      tournament = tournament_fixture(scope)

      update_attrs = %{
        name: "some updated name",
        status: :started,
        description: "some updated description",
        planned_start: ~U[2026-03-02 22:46:00Z]
      }

      assert {:ok, %Tournament{} = tournament} =
               Tournaments.update_tournament(scope, tournament, update_attrs)

      assert tournament.name == "some updated name"
      assert tournament.status == :started
      assert tournament.description == "some updated description"
      assert tournament.planned_start == ~U[2026-03-02 22:46:00Z]
    end

    test "update_tournament/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      tournament = tournament_fixture(scope)

      assert_raise MatchError, fn ->
        Tournaments.update_tournament(other_scope, tournament, %{})
      end
    end

    test "update_tournament/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      tournament = tournament_fixture(scope)

      assert {:error, %Ecto.Changeset{}} =
               Tournaments.update_tournament(scope, tournament, @invalid_attrs)

      assert tournament == Tournaments.get_tournament!(scope, tournament.id)
    end

    test "delete_tournament/2 deletes the tournament" do
      scope = user_scope_fixture()
      tournament = tournament_fixture(scope)
      assert {:ok, %Tournament{}} = Tournaments.delete_tournament(scope, tournament)

      assert_raise Ecto.NoResultsError, fn ->
        Tournaments.get_tournament!(scope, tournament.id)
      end
    end

    test "delete_tournament/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      tournament = tournament_fixture(scope)
      assert_raise MatchError, fn -> Tournaments.delete_tournament(other_scope, tournament) end
    end

    test "change_tournament/2 returns a tournament changeset" do
      scope = user_scope_fixture()
      tournament = tournament_fixture(scope)
      assert %Ecto.Changeset{} = Tournaments.change_tournament(scope, tournament)
    end
  end
end
