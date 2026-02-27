defmodule BracketForge.Repo do
  use Ecto.Repo,
    otp_app: :bracket_forge,
    adapter: Ecto.Adapters.Postgres
end
