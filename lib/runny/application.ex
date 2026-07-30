defmodule Runny.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      RunnyWeb.Telemetry,
      Runny.Repo,
      {DNSCluster, query: Application.get_env(:runny, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Runny.PubSub},
      # Start a worker by calling: Runny.Worker.start_link(arg)
      # {Runny.Worker, arg},
      # Start to serve requests, typically the last entry
      RunnyWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Runny.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    RunnyWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
