defmodule Mix.Tasks.PhoenixStarter.New do
  @shortdoc "Creates a new Phoenix app with the Phoenix Starter setup"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.new my_app
      mix phoenix_starter.new my_app --db-port 5440

  Runs `mix phx.new`, applies every Phoenix Starter generator, and makes a first
  commit. The finished app does not depend on this package.

  Needs the Phoenix installer (`mix archive.install hex phx_new`), Node and Git.

  ## Options

    * `--app` - the OTP application name
    * `--module` - the main module name
    * `--db-port` - host port for the development database. Defaults to 5434
    * `--ref` - branch, tag or commit of the generators. Defaults to `main`
    * `--source` - use generators from a local folder instead of GitHub
  """
  use Mix.Task

  @github "KoushikDasika/phoenix_starter"
  @switches [app: :string, module: :string, db_port: :integer, ref: :string, source: :string]

  @impl Mix.Task
  def run(argv) do
    {opts, path} = parse!(argv)
    check_requirements!()

    Mix.Task.run("phx.new", phx_new_args(path, opts))
    with_generators(path, opts, fn -> mix!(path, install_args(opts)) end)

    mix!(path, ["deps.get"])
    mix!(path, ["deps.clean", "--unlock", "--unused"])
    mix!(path, ["format"])
    commit!(path)

    Mix.shell().info("""

    #{path} is ready. Start it with:

        cd #{path}
        mise trust && mise install
        mise exec -- just dev setup
        mise exec -- just dev up
    """)
  end

  defp parse!(argv) do
    case OptionParser.parse!(argv, strict: @switches) do
      {opts, [path]} -> {opts, path}
      {_opts, _args} -> Mix.raise("Expected one path, as in: mix phoenix_starter.new my_app")
    end
  end

  defp check_requirements! do
    unless Mix.Task.get("phx.new") do
      Mix.raise("The Phoenix installer is missing. Run: mix archive.install hex phx_new")
    end

    for tool <- ~w(git npm), is_nil(System.find_executable(tool)) do
      Mix.raise("#{tool} is missing. Install it and try again.")
    end
  end

  defp phx_new_args(path, opts) do
    [path, "--no-assets", "--no-install"] ++
      OptionParser.to_argv(Keyword.take(opts, [:app, :module]))
  end

  defp install_args(opts) do
    ["phoenix_starter.install", "--yes"] ++ OptionParser.to_argv(Keyword.take(opts, [:db_port]))
  end

  # The generators are only a dependency while they run.
  defp with_generators(path, opts, fun) do
    mix_exs = Path.join(path, "mix.exs")

    replace!(mix_exs, ~r/defp deps do\n\s*\[\n/, &"#{&1}      #{inspect(generators(opts))},\n")
    mix!(path, ["deps.get"])
    fun.()
    replace!(mix_exs, ~r/^\s*\{:phoenix_starter,.*?\},?\n/ms, fn _dep -> "" end)
  end

  defp generators(opts) do
    source =
      case opts[:source] do
        nil -> [github: @github, ref: opts[:ref] || "main"]
        path -> [path: Path.expand(path)]
      end

    {:phoenix_starter, source ++ [only: :dev, runtime: false]}
  end

  defp replace!(file, pattern, fun) do
    contents = File.read!(file)

    unless contents =~ pattern do
      Mix.raise("Could not update #{file}: nothing matches #{inspect(pattern)}")
    end

    File.write!(file, Regex.replace(pattern, contents, fun, global: false))
  end

  defp commit!(path) do
    cmd!(path, "git", ["init", "--quiet"])
    cmd!(path, "git", ["add", "--all"])
    cmd!(path, "git", ["commit", "--quiet", "--message", "Create app with phoenix_starter"])
  end

  defp mix!(path, args), do: cmd!(path, "mix", args)

  defp cmd!(path, command, args) do
    opts = [cd: path, env: [{"MIX_ENV", "dev"}], into: IO.stream(), stderr_to_stdout: true]

    case System.cmd(command, args, opts) do
      {_output, 0} -> :ok
      {_output, code} -> Mix.raise("`#{Enum.join([command | args], " ")}` failed (#{code})")
    end
  end
end
