defmodule Mix.Tasks.PhoenixStarter.Gen.PostgresTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.gen.postgres"

  test "publishes the database on loopback and points both repos at it" do
    app = generate(phoenix_app(), @task)

    assert read(app, "compose.yml") =~ ~s("127.0.0.1:5434:5432")
    assert read(app, "config/dev.exs") =~ "port: 5434"
    assert read(app, "config/test.exs") =~ "port: 5434"
  end

  test "uses --db-port everywhere" do
    app = generate(phoenix_app(), @task, ["--db-port", "5440"])

    assert read(app, "compose.yml") =~ ~s("127.0.0.1:5440:5432")
    assert read(app, "config/dev.exs") =~ "port: 5440"
    assert read(app, "config/test.exs") =~ "port: 5440"
  end

  test "rejects a --db-port that is not a port" do
    app = phoenix_app()

    for port <- ["0", "65536"] do
      assert_raise Mix.Error, ~r/Invalid --db-port: expected one of 1\.\.65535/, fn ->
        generate(app, @task, ["--db-port", port])
      end
    end
  end
end
