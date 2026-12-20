defmodule Mix.Tasks.PhoenixStarter.Gen.Postgres do
  @schema [db_port: PhoenixStarter.Options.db_port()]

  @shortdoc "Adds a Docker Compose PostgreSQL for development and tests"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.postgres --db-port 5440

  Adds `compose.yml` and points the dev and test repos at it. The app's own
  `ecto.create` makes the databases, so nothing else needs to create them.

  ## Options

  #{PhoenixStarter.Options.docs(@schema)}
  """
  use Igniter.Mix.Task

  alias Igniter.Project.Config
  alias PhoenixStarter.{Files, Options}

  # The port in priv/templates/postgres/compose.yml.
  @template_port 5434

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task) do
    %Igniter.Mix.Task.Info{group: :phoenix_starter, schema: Options.switches(@schema)}
  end

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    port = Options.validate!(igniter.args.options, @schema)[:db_port]
    app = Files.app(igniter)
    repo = Module.concat(app.module, Repo)

    igniter
    |> Files.copy_tree("postgres", replace: [{"#{@template_port}", "#{port}"}])
    |> Config.configure_new("dev.exs", app.name, [repo, :port], port)
    |> Config.configure_new("test.exs", app.name, [repo, :port], port)
  end
end
