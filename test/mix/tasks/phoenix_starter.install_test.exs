defmodule Mix.Tasks.PhoenixStarter.InstallTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.install"

  setup_all do
    %{installed: generate(phoenix_app(), @task, ["--db-port", "5440"])}
  end

  test "applies cleanly to a new app", %{installed: app} do
    assert app.issues == []
    assert app.warnings == []
  end

  test "passes options on to the generators", %{installed: app} do
    assert read(app, "compose.yml") =~ "5440"
  end

  test "leaves no template names behind", %{installed: app} do
    app = apply_igniter!(app)

    for {path, contents} <- app.assigns.test_files do
      refute path =~ "sample_app"
      refute contents =~ ~r/sample_app|SampleApp/, "#{path} still mentions the template app"
    end
  end

  test "creates no dotenv files", %{installed: app} do
    paths = Rewrite.paths(app.rewrite)
    refute Enum.any?(paths, &String.starts_with?(Path.basename(&1), ".env"))
  end

  test "rejects a --db-port that is not a port before running any generator" do
    assert_raise Mix.Error, ~r/Invalid --db-port/, fn ->
      generate(phoenix_app(), @task, ["--db-port", "70000"])
    end
  end
end
