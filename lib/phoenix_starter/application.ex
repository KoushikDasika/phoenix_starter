defmodule PhoenixStarter.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        PhoenixStarterWeb.Telemetry,
        PhoenixStarter.Repo,
        {DNSCluster, query: Application.get_env(:phoenix_starter, :dns_cluster_query) || :ignore},
        {Phoenix.PubSub, name: PhoenixStarter.PubSub}
      ] ++ ssr_children() ++ [PhoenixStarterWeb.Endpoint]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PhoenixStarter.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # NodeJS SSR workers run only when the runtime config selects NodeJS SSR.
  defp ssr_children do
    if Application.get_env(:live_react, :ssr_module) == LiveReact.SSR.NodeJS &&
         Application.get_env(:live_react, :ssr) do
      [{NodeJS.Supervisor, [path: LiveReact.SSR.NodeJS.server_path(), pool_size: 4]}]
    else
      []
    end
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PhoenixStarterWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
