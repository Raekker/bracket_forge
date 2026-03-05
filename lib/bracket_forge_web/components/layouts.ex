defmodule BracketForgeWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use BracketForgeWeb, :html

  import BracketForgeWeb.Components.Alert, only: [flash_group: 1]

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <header>
      <.navbar
        id="main_navbar"
        variant="bordered"
        color="misc"
        link={~p"/tournaments"}
        image={~p"/images/logo.svg"}
        image_class="w-10"
        name="BracketForge"
      >
        <:list>
          <.link navigate={~p"/tournaments"} title="Tournaments">Tournaments</.link>
        </:list>

        <:end_content>
          <div class="flex items-center">
            <.theme_toggle />
            <div class="ml-1">
              <.dropdown
                id="user_dropdown"
                nomobile={true}
                smart_position={true}
                color="misc"
                variant="bordered"
                class="space-y-2"
              >
                <:trigger>
                  <.icon name="hero-user" />
                </:trigger>
                <:content>
                  <div>
                    <%= if @current_scope do %>
                      <h6 class="text-[15px] font-bold">Profile</h6>
                      <ul class="text-sm">
                        <li>{@current_scope.user.email}</li>
                        <li>
                          <.link href={~p"/users/settings"}>
                            <.icon name="hero-cog-6-tooth" class="size-4" />Settings
                          </.link>
                        </li>
                      </ul>
                    <% end %>
                    <h6 class="text-[15px] font-bold">Actions</h6>
                    <ul class="text-sm">
                      <%= if @current_scope do %>
                        <li>
                          <.link href={~p"/users/log-out"} method="delete">
                            <.icon name="hero-arrow-right-start-on-rectangle" class="size-4" />Log out
                          </.link>
                        </li>
                      <% else %>
                        <li>
                          <.link href={~p"/users/register"}>
                            <.icon name="hero-user-plus" class="size-4" />Register
                          </.link>
                        </li>

                        <li>
                          <.link href={~p"/users/log-in"}>
                            <.icon name="hero-arrow-right-end-on-rectangle" class="size-4" />Log in
                          </.link>
                        </li>
                      <% end %>
                    </ul>
                  </div>
                </:content>
              </.dropdown>
            </div>
          </div>
        </:end_content>
      </.navbar>
    </header>

    <main class="px-4 py-20 sm:px-6 lg:px-8">
      <div class="mx-auto max-w-4xl space-y-4">
        {render_slot(@inner_block)}
      </div>
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 transition-[left] [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
