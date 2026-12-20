defmodule Mix.Tasks.PhoenixStarter.Gen.LintTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.gen.lint"

  test "adds the project checks under the app's own name" do
    app = generate(phoenix_app(), @task)

    assert read(app, "credo/async_tests.ex") =~ "defmodule DemoApp.Credo.AsyncTests"
    assert read(app, ".credo.exs") =~ "{DemoApp.Credo.AsyncTests, []}"
  end

  test "adds to Credo's default checks instead of replacing them" do
    {config, _bindings} =
      phoenix_app()
      |> generate(@task)
      |> read(".credo.exs")
      |> strip_plugins()
      |> Code.eval_string()

    assert %{configs: [%{strict: true, checks: checks}]} = config
    assert Map.keys(checks) == [:extra]
  end

  test "runs Credo in mix lint and mix precommit" do
    mix_exs = phoenix_app() |> generate(@task) |> read("mix.exs")

    assert mix_exs =~ ~r/lint: \[[^\]]*"credo --strict"/
    assert mix_exs =~ ~r/precommit: \[[^\]]*"credo --strict"/
  end

  # ExSlop is not loaded when tests run.
  defp strip_plugins(config), do: String.replace(config, "ExSlop.recommended_checks()", "[]")
end
