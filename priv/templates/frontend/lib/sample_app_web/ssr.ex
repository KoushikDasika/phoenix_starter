defmodule SampleAppWeb.SSR do
  @moduledoc """
  Runs the Node workers that server-render React islands in production.

  Starts nothing when another renderer is configured: development renders
  through Vite, and tests do not server-render.
  """

  @pool_size 4

  def child_spec(_opts) do
    %{id: __MODULE__, start: {__MODULE__, :start_link, []}, type: :supervisor}
  end

  def start_link do
    if Application.get_env(:live_react, :ssr_module) == LiveReact.SSR.NodeJS do
      NodeJS.Supervisor.start_link(
        path: Application.app_dir(:sample_app, "priv"),
        pool_size: @pool_size
      )
    else
      :ignore
    end
  end
end
