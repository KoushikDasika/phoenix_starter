defmodule Mix.Tasks.PhoenixStarter.Gen.AgentsTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.gen.agents"

  test "adds Tidewave above the code reloader, in development only" do
    app = generate(phoenix_app(), @task)

    assert read(app, "mix.exs") =~ ~s({:tidewave, "~> 0.9", only: :dev})

    assert read(app, "lib/demo_app_web/endpoint.ex") =~
             ~r/plug\(?\s?Tidewave.*if code_reloading\? do/s
  end

  test "adds the conventions to the end of AGENTS.md" do
    app = phoenix_app() |> edit("AGENTS.md", "Phoenix guidelines\n") |> generate(@task)
    agents = read(app, "AGENTS.md")

    assert agents =~ "Do not create `.env` files"
    assert String.starts_with?(agents, "Phoenix guidelines\n\n## Project conventions")
    assert read(app, "CLAUDE.md") == "@AGENTS.md\n"
  end
end
