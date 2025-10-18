defmodule TinyUrlEx.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TinyUrlExWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:tiny_url_ex, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: TinyUrlEx.PubSub},
      # Start a worker by calling: TinyUrlEx.Worker.start_link(arg)
      # {TinyUrlEx.Worker, arg},
      # Start to serve requests, typically the last entry
      TinyUrlExWeb.Endpoint
    ]

    TinyUrl.UrlTable.create_table()

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: TinyUrlEx.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    TinyUrlExWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
