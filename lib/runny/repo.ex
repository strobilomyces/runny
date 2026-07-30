defmodule Runny.Repo do
  use Ecto.Repo,
    otp_app: :runny,
    adapter: Ecto.Adapters.Postgres
end
