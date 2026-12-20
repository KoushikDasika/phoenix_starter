defmodule PhoenixStarter.GeneratorCase do
  @moduledoc """
  Case template for tests that run a generator against an in-memory Phoenix app.
  """
  use ExUnit.CaseTemplate

  import Igniter.Test

  alias Rewrite.Source

  using do
    quote do
      import Igniter.Test
      import PhoenixStarter.GeneratorCase
    end
  end

  @doc "A new app called `demo_app`, as `mix phx.new` creates it with `args`."
  def phoenix_app(args \\ ["--no-assets"]) do
    [app_name: :demo_app]
    |> test_project()
    |> Igniter.compose_task(
      "igniter.phx.install",
      [".", "--module", "DemoApp", "--app", "demo_app", "--yes"] ++ args
    )
    |> apply_igniter!()
  end

  @doc "Runs a generator and returns the app with its changes staged."
  def generate(app, task, args \\ []), do: Igniter.compose_task(app, task, args)

  @doc "The contents of a file, including staged changes."
  def read(igniter, path) do
    igniter
    |> Igniter.include_existing_file(path)
    |> Map.fetch!(:rewrite)
    |> Rewrite.source!(path)
    |> Source.get(:content)
  end

  @doc "Writes a file into the app, as if the user had edited it."
  def edit(igniter, path, contents) do
    igniter
    |> Igniter.create_or_update_file(path, contents, &Source.update(&1, :content, contents))
    |> apply_igniter!()
  end
end
