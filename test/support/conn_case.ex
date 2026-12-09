defmodule PhoenixStarterWeb.ConnCase do
  @moduledoc """
  Base case for tests that drive a connection through the endpoint.

  Brings in `Phoenix.ConnTest` and the data-layer helpers, and wraps each test
  in the Ecto SQL sandbox so writes roll back automatically.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      # The default endpoint for testing
      @endpoint PhoenixStarterWeb.Endpoint

      use PhoenixStarterWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import PhoenixStarterWeb.ConnCase
    end
  end

  setup tags do
    PhoenixStarter.DataCase.setup_sandbox(tags)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
