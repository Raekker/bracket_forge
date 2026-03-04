defmodule BracketForgeWeb.TournamentLive.Form do
  use BracketForgeWeb, :live_view

  alias BracketForge.Tournaments
  alias BracketForge.Tournaments.Tournament

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        <span class="text-zinc-800 dark:text-zinc-200">{@page_title}</span>
        <:subtitle>
          <span class="text-zinc-800 dark:text-zinc-300">
            Use this form to manage tournament records in your database.
          </span>
        </:subtitle>
      </.header>

      <.form
        for={@form}
        id="tournament-form"
        phx-change="validate"
        phx-submit="save"
        class="space-y-2"
      >
        <.input field={@form[:name]} type="text" label="Name" />
        <.input field={@form[:description]} type="textarea" label="Description" />
        <.input field={@form[:planned_start]} type="datetime-local" label="Planned start" />
        <.input
          field={@form[:status]}
          type="select"
          label="Status"
          prompt="Choose a value"
          options={Ecto.Enum.values(BracketForge.Tournaments.Tournament, :status)}
        />
        <footer class="mt-2">
          <.button phx-disable-with="Saving..." variant="primary">Save Tournament</.button>
          <.button_link navigate={return_path(@current_scope, @return_to, @tournament)}>
            Cancel
          </.button_link>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    tournament = Tournaments.get_tournament!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Tournament")
    |> assign(:tournament, tournament)
    |> assign(
      :form,
      to_form(Tournaments.change_tournament(socket.assigns.current_scope, tournament))
    )
  end

  defp apply_action(socket, :new, _params) do
    tournament = %Tournament{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Tournament")
    |> assign(:tournament, tournament)
    |> assign(
      :form,
      to_form(Tournaments.change_tournament(socket.assigns.current_scope, tournament))
    )
  end

  @impl true
  def handle_event("validate", %{"tournament" => tournament_params}, socket) do
    changeset =
      Tournaments.change_tournament(
        socket.assigns.current_scope,
        socket.assigns.tournament,
        tournament_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"tournament" => tournament_params}, socket) do
    save_tournament(socket, socket.assigns.live_action, tournament_params)
  end

  defp save_tournament(socket, :edit, tournament_params) do
    case Tournaments.update_tournament(
           socket.assigns.current_scope,
           socket.assigns.tournament,
           tournament_params
         ) do
      {:ok, tournament} ->
        {:noreply,
         socket
         |> put_flash(:info, "Tournament updated successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, tournament)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_tournament(socket, :new, tournament_params) do
    case Tournaments.create_tournament(socket.assigns.current_scope, tournament_params) do
      {:ok, tournament} ->
        {:noreply,
         socket
         |> put_flash(:info, "Tournament created successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, tournament)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path(_scope, "index", _tournament), do: ~p"/tournaments"
  defp return_path(_scope, "show", tournament), do: ~p"/tournaments/#{tournament}"
end
