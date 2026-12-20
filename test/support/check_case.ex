defmodule PhoenixStarter.CheckCase do
  @moduledoc """
  Case template for the Credo checks that generated apps receive.
  """
  use ExUnit.CaseTemplate

  alias Credo.SourceFile

  using do
    quote do
      import PhoenixStarter.CheckCase
    end
  end

  setup_all do
    {:ok, _apps} = Application.ensure_all_started(:credo)
    :ok
  end

  @doc "The triggers of the issues `check` reports for `code`."
  def triggers(check, code, filename) do
    code |> SourceFile.parse(filename) |> check.run([]) |> Enum.map(& &1.trigger)
  end
end
