defmodule Mix.Tasks.PhoenixStarter.Gen.Docker do
  @shortdoc "Adds a Docker Compose service that runs Phoenix and Vite"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.docker

  Adds `docker/development` with a Dockerfile, its entrypoint and a Compose file,
  and includes that file in `compose.yml`. `docker compose up` then runs the
  database, Phoenix and Vite. Running the app outside Docker still works.

  Expects `phoenix_starter.gen.postgres` and `phoenix_starter.gen.frontend` to
  have run.
  """
  use Igniter.Mix.Task

  alias Igniter.Code.Common
  alias Igniter.Project.Config
  alias PhoenixStarter.Files

  @compose "docker/development/compose.yml"

  @include """
  include:
    - #{@compose}
  """

  @requires %{
    "compose.yml" => "phoenix_starter.gen.postgres",
    "assets/vite.config.js" => "phoenix_starter.gen.frontend"
  }

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task), do: %Igniter.Mix.Task.Info{group: :phoenix_starter}

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    case Enum.reject(@requires, fn {path, _task} -> Igniter.exists?(igniter, path) end) do
      [] ->
        generate(igniter, Files.app(igniter))

      missing ->
        Enum.reduce(missing, igniter, fn {path, task}, igniter ->
          Igniter.add_issue(igniter, "#{path} is missing. Run `mix #{task}` first.")
        end)
    end
  end

  defp generate(igniter, app) do
    igniter
    |> Files.copy_tree("docker")
    |> Files.append_missing("compose.yml", @compose, @include)
    |> Files.replace(
      "assets/vite.config.js",
      ~s(host: "127.0.0.1"),
      ~s(host: process.env.BIND_IP ?? "127.0.0.1")
    )
    |> configure_repo("dev.exs", app)
    |> configure_repo("test.exs", app)
    |> configure_endpoint(app)
  end

  # The container reaches the database by service name, on its own port.
  defp configure_repo(igniter, file, app) do
    repo = Module.concat(app.module, Repo)

    igniter
    |> from_env(file, app, [repo, :hostname], "localhost", fn host ->
      quote do: System.get_env("DB_HOST", unquote(host))
    end)
    |> from_env(file, app, [repo, :port], 5432, fn port ->
      quote do: String.to_integer(System.get_env("DB_PORT", unquote("#{port}")))
    end)
  end

  defp configure_endpoint(igniter, app) do
    path = [Module.concat(app.web, Endpoint), :http, :ip]

    from_env(igniter, "dev.exs", app, path, {127, 0, 0, 1}, fn ip ->
      quote do
        "BIND_IP"
        |> System.get_env(unquote(to_string(:inet.ntoa(ip))))
        |> String.to_charlist()
        |> :inet.parse_address()
        |> elem(1)
      end
    end)
  end

  # Turns a fixed setting into one that reads the environment and falls back to
  # the fixed value. Settings that are already code are left alone.
  defp from_env(igniter, file, app, path, default, to_code) do
    Config.configure(igniter, file, app.name, path, {:code, to_code.(default)},
      updater: fn zipper ->
        case Common.expand_literal(zipper) do
          {:ok, value} -> {:ok, Common.replace_code(zipper, to_code.(value))}
          :error -> {:ok, zipper}
        end
      end
    )
  end
end
