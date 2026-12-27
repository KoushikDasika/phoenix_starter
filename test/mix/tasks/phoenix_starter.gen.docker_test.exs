defmodule Mix.Tasks.PhoenixStarter.Gen.DockerTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.gen.docker"

  setup_all do
    base =
      phoenix_app()
      |> generate("phoenix_starter.gen.postgres", ["--db-port", "5440"])
      |> apply_igniter!()
      |> generate("phoenix_starter.gen.frontend")
      |> apply_igniter!()

    %{base: base, app: base |> generate(@task) |> apply_igniter!()}
  end

  test "includes the app's Compose file next to the database", %{app: app} do
    compose = read(app, "compose.yml")

    assert compose =~ "image: postgres:18"
    assert compose =~ "include:\n  - docker/development/compose.yml"
    assert read(app, "docker/development/compose.yml") =~ ~s("127.0.0.1:4000:4000")
    assert read(app, "docker/development/entrypoint.sh") =~ "mix phx.server"
  end

  test "reads addresses from the environment and keeps the host's values", %{app: app} do
    for file <- ["config/dev.exs", "config/test.exs"] do
      assert read(app, file) =~ ~s[hostname: System.get_env("DB_HOST", "localhost")]
      assert read(app, file) =~ ~s[port: String.to_integer(System.get_env("DB_PORT", "5440"))]
    end

    assert read(app, "config/dev.exs") =~ ~r/ip:\s+"BIND_IP"\s+\|> System.get_env\("127.0.0.1"\)/
    assert read(app, "assets/vite.config.js") =~ ~s(process.env.BIND_IP ?? "127.0.0.1")
  end

  test "changes nothing when run again", %{app: app} do
    app |> generate(@task) |> assert_unchanged()
  end

  test "uses the tool versions that mise pins" do
    templates = Application.app_dir(:phoenix_starter, "priv/templates")
    mise = File.read!(Path.join(templates, "toolchain/mise.toml"))
    dockerfile = File.read!(Path.join(templates, "docker/docker/development/Dockerfile"))

    [_, erlang] = Regex.run(~r/^erlang = "(.+)"/m, mise)
    [_, elixir] = Regex.run(~r/^elixir = "(.+)-otp-/m, mise)
    [_, node] = Regex.run(~r/^node = "(.+)"/m, mise)

    assert dockerfile =~ "hexpm/elixir:#{elixir}-erlang-#{erlang}-"
    assert dockerfile =~ "FROM node:#{node}-"
  end

  test "names the generators that have to run first" do
    issues = generate(phoenix_app(), @task).issues

    assert Enum.any?(issues, &(&1 =~ "mix phoenix_starter.gen.postgres"))
    assert Enum.any?(issues, &(&1 =~ "mix phoenix_starter.gen.frontend"))
  end
end
