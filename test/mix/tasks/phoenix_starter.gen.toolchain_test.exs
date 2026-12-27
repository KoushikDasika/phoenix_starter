defmodule Mix.Tasks.PhoenixStarter.Gen.ToolchainTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.gen.toolchain"

  test "adds tool versions, commands and a README named after the app" do
    app = generate(phoenix_app(), @task)

    assert read(app, "mise.toml") =~ ~s(elixir = "1.20.2-otp-29")
    assert read(app, "justfile") =~ "set dotenv-load := false"
    assert read(app, "just/dev.just") =~ ~s(set working-directory := "..")
    assert read(app, "README.md") =~ "# DemoApp"
  end

  test "runs everything in Docker with `just dev up`, and only the database for `setup`" do
    recipes = phoenix_app() |> generate(@task) |> read("just/dev.just")

    assert recipes =~ ~r/^up:\n(    .*\n)+?    .*docker compose up --build$/m
    assert recipes =~ ~r/^server:\n    mise exec -- mix phx.server$/m
    assert recipes =~ ~r/^setup:\n(    .*\n)+?    docker compose up -d --wait postgres$/m
  end

  test "has a top-level `just test` that starts the database first" do
    app = phoenix_app() |> generate(@task)

    assert read(app, "justfile") =~ "test *ARGS: (dev::test ARGS)"
    assert read(app, "just/dev.just") =~ "test *ARGS: services-up"
  end

  test "ignores dotenv files and keeps the existing rules" do
    rules = phoenix_app() |> generate(@task) |> read(".gitignore") |> String.split("\n")

    assert ".env" in rules
    assert ".env.*" in rules
    assert "/_build/" in rules
  end

  test "keeps files that were edited" do
    app = phoenix_app() |> edit("mise.toml", "mine") |> edit("README.md", "mine")
    app = generate(app, @task)

    assert read(app, "mise.toml") == "mine"
    assert read(app, "README.md") == "mine"
  end
end
