defmodule Mix.Tasks.PhoenixStarter.Gen.Postgres do
  @shortdoc "Adds a Docker Compose PostgreSQL for development and tests"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.postgres --db-port 5440

  Adds `compose.yml` and points the dev and test repos at it. The app's own
  `ecto.create` makes the databases, so nothing else needs to create them.

  ## Options

    * `--db-port` - host port to publish on. Defaults to 5434. Give each app its
      own port if you run several at once.
  """
  use Igniter.Mix.Task

  alias Igniter.Project.Config
  alias PhoenixStarter.Files

  @default_port 5434

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task) do
    %Igniter.Mix.Task.Info{group: :phoenix_starter, schema: [db_port: :integer]}
  end

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    port = igniter.args.options[:db_port] || @default_port
    app = Files.app(igniter)
    repo = Module.concat(app.module, Repo)

    igniter
    |> Files.copy_tree("postgres", replace: [{"#{@default_port}", "#{port}"}])
    |> Config.configure_new("dev.exs", app.name, [repo, :port], port)
    |> Config.configure_new("test.exs", app.name, [repo, :port], port)
  end
end
