defmodule PhoenixStarter.E2ETest do
  @moduledoc """
  Creates a real app and runs its own checks. Needs network, Node and Docker.

  Excluded by default. Run it with `just dev e2e`.
  """
  use ExUnit.Case, async: true

  alias Mix.Tasks.PhoenixStarter.New

  @moduletag :e2e
  @moduletag timeout: :timer.minutes(15)

  @db_port "5499"
  @container "phoenix_starter_e2e_app"
  @render """
  import("./priv/react-components/server.mjs").then(({ render }) =>
    console.log(render("Counter", { initialCount: 7 }, {})));
  """

  Code.require_file("../installer/lib/mix/tasks/phoenix_starter.new.ex", __DIR__)

  test "a new app passes its own checks and can be generated again" do
    # Outside this repo: the installer only commits when it is not inside one.
    tmp_dir = Path.join(System.tmp_dir!(), "phoenix_starter_e2e_#{System.os_time()}")
    app = Path.join(tmp_dir, "e2e_app")

    on_exit(fn ->
      down = ~w(compose down --volumes --remove-orphans --rmi local)
      if File.dir?(app), do: System.cmd("docker", down, cd: app, stderr_to_stdout: true)
      File.rm_rf!(tmp_dir)
    end)

    New.run([app, "--db-port", @db_port, "--source", File.cwd!()])
    run!(app, "docker", ~w(compose up --detach --wait postgres))

    run!(app, "mix", ["lint"])
    run!(app, "mix", ["test"])
    run!(app, "mix", ["assets.check"])
    run!(app, "mix", ["assets.build"])
    assert run!(app, "node", ["--eval", @render]) =~ ">7</output>"

    assert docker_home_page(app) =~ ">0</output>"

    refute File.read!(Path.join(app, "mix.exs")) =~ "phoenix_starter"
    assert run!(app, "git", ["status", "--porcelain"]) == ""

    # The generators must leave an app that already has them untouched.
    add_generators!(app)
    run!(app, "mix", ["deps.get"])
    run!(app, "mix", ["phoenix_starter.install", "--yes", "--db-port", @db_port])
    assert run!(app, "git", ["diff", "--", ".", ":!mix.exs", ":!mix.lock"]) == ""
  end

  # `run` does not publish ports, so this works while another app uses port 4000.
  defp docker_home_page(app) do
    {uid, 0} = System.cmd("id", ["-u"])
    run!(app, "docker", ["compose", "build", "--build-arg", "UID=#{String.trim(uid)}", "app"])
    run!(app, "docker", ~w(compose run --detach --name #{@container} app))

    curl = ~w(curl --silent --fail --retry 100 --retry-delay 3 --retry-all-errors)
    run!(app, "docker", ["exec", @container] ++ curl ++ ["http://localhost:4000"])
  end

  defp add_generators!(app) do
    mix_exs = Path.join(app, "mix.exs")
    dep = inspect({:phoenix_starter, path: File.cwd!(), only: :dev, runtime: false})
    contents = File.read!(mix_exs)

    deps = "defp deps do\n    ["
    File.write!(mix_exs, String.replace(contents, deps, "#{deps}\n      #{dep},"))
  end

  defp run!(app, command, args) do
    env = [{"MIX_ENV", nil}]
    {output, status} = System.cmd(command, args, cd: app, env: env, stderr_to_stdout: true)
    assert status == 0, "#{command} #{Enum.join(args, " ")} failed:\n#{output}"
    output
  end
end
