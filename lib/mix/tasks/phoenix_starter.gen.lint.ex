defmodule Mix.Tasks.PhoenixStarter.Gen.Lint do
  @shortdoc "Adds strict Credo and a lint task"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.lint

  Credo's default checks stay on. ExSlop, LexCredo and three project checks in
  `credo/` are added to them: tests must be async, tests must not change global
  state, and processes must be supervised.

  Adds `mix lint`, and runs Credo as part of `mix precommit`.
  """
  use Igniter.Mix.Task

  alias Igniter.Project.{Deps, TaskAliases}
  alias PhoenixStarter.Files

  @deps [credo: "~> 1.7", ex_slop: "~> 0.4.5", lex_credo: "~> 0.4.1"]

  # Strings that only appear in the files as phx.new writes them.
  @stock %{
    "test/support/conn_case.ex" => "This module defines the test case",
    "test/support/data_case.ex" => "This module defines the setup"
  }

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task), do: %Igniter.Mix.Task.Info{group: :phoenix_starter}

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    @deps
    |> Enum.reduce(igniter, fn {name, version}, igniter ->
      Deps.add_dep(igniter, {name, version, only: [:dev, :test], runtime: false},
        on_exists: :skip
      )
    end)
    |> Files.copy_tree("lint", stock: @stock)
    |> separate_aliases()
    |> TaskAliases.add_alias(:lint, [
      "compile --warnings-as-errors",
      "format --check-formatted",
      "credo --strict"
    ])
    |> TaskAliases.add_alias(:precommit, ["credo --strict"], if_exists: :append)
  end

  # phx.new puts these in one group, which is only sorted for some app names.
  defp separate_aliases(igniter) do
    path = "lib/#{Files.app(igniter).name}_web.ex"
    js = "      alias Phoenix.LiveView.JS\n"

    Files.replace(igniter, path, js <> "      alias", js <> "\n      alias")
  end
end
