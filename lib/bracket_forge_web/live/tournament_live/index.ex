defmodule BracketForgeWeb.TournamentLive.Index do
  use BracketForgeWeb, :live_view

  alias BracketForge.Tournaments

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        <span class="text-zinc-800 dark:text-zinc-200">Listing Tournaments</span>
        <:actions>
          <.button_link id="add_new_tournament" variant="primary" navigate={~p"/tournaments/new"}>
            <.icon name="hero-plus" /> New Tournament
          </.button_link>
        </:actions>
      </.header>

      <.table
        id="tournaments"
        rows={@streams.tournaments}
        row_click={fn {_id, tournament} -> JS.navigate(~p"/tournaments/#{tournament}") end}
      >
        <:col :let={{_id, tournament}} label="Name">{tournament.name}</:col>
        <:col :let={{_id, tournament}} label="Description">{tournament.description}</:col>
        <:col :let={{_id, tournament}} label="Planned start">{tournament.planned_start}</:col>
        <:col :let={{_id, tournament}} label="Status">{tournament.status}</:col>
        <:action :let={{_id, tournament}}>
          <div class="sr-only">
            <.link navigate={~p"/tournaments/#{tournament}"}>Show</.link>
          </div>
          <.link navigate={~p"/tournaments/#{tournament}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, tournament}}>
          <.link
            phx-click={JS.push("delete", value: %{id: tournament.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Tournaments.subscribe_tournaments(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Tournaments")
     |> stream(:tournaments, list_tournaments(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    tournament = Tournaments.get_tournament!(socket.assigns.current_scope, id)
    {:ok, _} = Tournaments.delete_tournament(socket.assigns.current_scope, tournament)

    {:noreply, stream_delete(socket, :tournaments, tournament)}
  end

  @impl true
  def handle_info({type, %BracketForge.Tournaments.Tournament{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply,
     stream(socket, :tournaments, list_tournaments(socket.assigns.current_scope), reset: true)}
  end

  defp list_tournaments(current_scope) do
    Tournaments.list_tournaments(current_scope)
  end
end
