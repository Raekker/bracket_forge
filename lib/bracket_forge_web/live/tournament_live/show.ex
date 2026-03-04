defmodule BracketForgeWeb.TournamentLive.Show do
  use BracketForgeWeb, :live_view

  alias BracketForge.Tournaments

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        <span class="text-zinc-800 dark:text-zinc-200">
          Tournament - {@tournament.name}
        </span>
        <:subtitle>
          <span class="text-zinc-800 dark:text-zinc-300">
            This is a tournament record from your database.
          </span>
        </:subtitle>
        <:actions>
          <.button_link navigate={~p"/tournaments"}>
            <.icon name="hero-arrow-left" />
          </.button_link>
          <.button_link
            variant="primary"
            navigate={~p"/tournaments/#{@tournament}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit tournament
          </.button_link>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@tournament.name}</:item>
        <:item title="Description">{@tournament.description}</:item>
        <:item title="Planned start">{@tournament.planned_start}</:item>
        <:item title="Status">{@tournament.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Tournaments.subscribe_tournaments(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Tournament")
     |> assign(:tournament, Tournaments.get_tournament!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %BracketForge.Tournaments.Tournament{id: id} = tournament},
        %{assigns: %{tournament: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :tournament, tournament)}
  end

  def handle_info(
        {:deleted, %BracketForge.Tournaments.Tournament{id: id}},
        %{assigns: %{tournament: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current tournament was deleted.")
     |> push_navigate(to: ~p"/tournaments")}
  end

  def handle_info({type, %BracketForge.Tournaments.Tournament{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
