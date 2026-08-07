defmodule Runny.Repo do
  use Ecto.Repo,
    otp_app: :runny,
    adapter: Ecto.Adapters.Postgres

  Postgrex.Types.define(
    Runny.PostgresTypes,
    [Geo.PostGIS.Extension] ++ Ecto.Adapters.Postgres.extensions(),
    json: Jason
  )

  @impl true
  def init(_type, config) do
    {:ok, Keyword.put(config, :types, Runny.PostgresTypes)}
  end
end
