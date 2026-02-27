defmodule BracketForgeWeb.PageController do
  use BracketForgeWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
