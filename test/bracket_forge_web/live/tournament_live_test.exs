defmodule BracketForgeWeb.TournamentLiveTest do
  use BracketForgeWeb.ConnCase

  import Phoenix.LiveViewTest
  import BracketForge.TournamentsFixtures

  @create_attrs %{
    name: "some name",
    status: :planned,
    description: "some description",
    planned_start: "2026-03-01T22:46:00Z"
  }
  @update_attrs %{
    name: "some updated name",
    status: :started,
    description: "some updated description",
    planned_start: "2026-03-02T22:46:00Z"
  }
  @invalid_attrs %{name: nil, status: nil, description: nil, planned_start: nil}

  setup :register_and_log_in_user

  defp create_tournament(%{scope: scope}) do
    tournament = tournament_fixture(scope)

    %{tournament: tournament}
  end

  describe "Index" do
    setup [:create_tournament]

    test "lists all tournaments", %{conn: conn, tournament: tournament} do
      {:ok, _index_live, html} = live(conn, ~p"/tournaments")

      assert html =~ "Listing Tournaments"
      assert html =~ tournament.name
    end

    test "saves new tournament", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/tournaments")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Tournament")
               |> render_click()
               |> follow_redirect(conn, ~p"/tournaments/new")

      assert render(form_live) =~ "New Tournament"

      assert form_live
             |> form("#tournament-form", tournament: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#tournament-form", tournament: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/tournaments")

      html = render(index_live)
      assert html =~ "Tournament created successfully"
      assert html =~ "some name"
    end

    test "updates tournament in listing", %{conn: conn, tournament: tournament} do
      {:ok, index_live, _html} = live(conn, ~p"/tournaments")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#tournaments-#{tournament.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/tournaments/#{tournament}/edit")

      assert render(form_live) =~ "Edit Tournament"

      assert form_live
             |> form("#tournament-form", tournament: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#tournament-form", tournament: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/tournaments")

      html = render(index_live)
      assert html =~ "Tournament updated successfully"
      assert html =~ "some updated name"
    end

    test "deletes tournament in listing", %{conn: conn, tournament: tournament} do
      {:ok, index_live, _html} = live(conn, ~p"/tournaments")

      assert index_live |> element("#tournaments-#{tournament.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#tournaments-#{tournament.id}")
    end
  end

  describe "Show" do
    setup [:create_tournament]

    test "displays tournament", %{conn: conn, tournament: tournament} do
      {:ok, _show_live, html} = live(conn, ~p"/tournaments/#{tournament}")

      assert html =~ "Show Tournament"
      assert html =~ tournament.name
    end

    test "updates tournament and returns to show", %{conn: conn, tournament: tournament} do
      {:ok, show_live, _html} = live(conn, ~p"/tournaments/#{tournament}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/tournaments/#{tournament}/edit?return_to=show")

      assert render(form_live) =~ "Edit Tournament"

      assert form_live
             |> form("#tournament-form", tournament: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#tournament-form", tournament: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/tournaments/#{tournament}")

      html = render(show_live)
      assert html =~ "Tournament updated successfully"
      assert html =~ "some updated name"
    end
  end
end
