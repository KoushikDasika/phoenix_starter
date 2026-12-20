defmodule SampleAppWeb.ConnCase do
  @moduledoc """
  Case template for tests that make requests to the endpoint.

  Database changes are rolled back as in `SampleApp.DataCase`. Use it with
  `async: true`.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      # The default endpoint for testing
      @endpoint SampleAppWeb.Endpoint

      use SampleAppWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import SampleAppWeb.ConnCase
    end
  end

  setup tags do
    SampleApp.DataCase.setup_sandbox(tags)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
