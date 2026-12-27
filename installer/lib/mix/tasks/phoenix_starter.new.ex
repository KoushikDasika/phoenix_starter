defmodule Mix.Tasks.PhoenixStarter.New do
  @shortdoc "Creates a new Phoenix app with the Phoenix Starter setup"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.new PATH [--module MODULE] [--app APP]

  Creates the app in the directory `PATH`, as `mix phx.new` does. The application
  and module names come from the last part of the path, unless `--module` or
  `--app` is given. If the directory exists, you are asked before it is used.

  Runs `mix phx.new`, applies every Phoenix Starter generator, and makes a first
  commit. Inside an existing Git repository, the files are left uncommitted. The
  finished app does not depend on this package.

  ## Examples

      mix phoenix_starter.new my_app
      mix phoenix_starter.new ~/projects/my_app --db-port 5440
      mix phoenix_starter.new . --app my_app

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
    case OptionParser.parse!(argv, strict: @switches) do
      {_opts, []} -> Mix.Task.run("help", ["phoenix_starter.new"])
      {opts, [path]} -> create(Path.expand(path), opts)
      {_opts, _paths} -> Mix.raise("Expected one path, as in: mix phoenix_starter.new my_app")
    end
  end

  defp create(path, opts) do
    check_requirements!()
    # Before phx.new, which may run `git init` itself.
    in_repo? = in_git_repo?(path)

    Mix.Task.run("phx.new", phx_new_args(path, opts))
    with_generators(path, opts, fn -> mix!(path, install_args(opts)) end)

    mix!(path, ["deps.get"])
    mix!(path, ["deps.clean", "--unlock", "--unused"])
    mix!(path, ["format"])
    unless in_repo?, do: commit!(path)

    Mix.shell().info("""

    #{path} is ready. Start it with:

        cd #{path}
        mise trust && mise install
        mise exec -- just dev setup
        mise exec -- just dev up
    """)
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

  # `path` may not exist yet, so look from its closest parent that does.
  defp in_git_repo?(path) do
    if File.dir?(path) do
      match?({_, 0}, System.cmd("git", ["rev-parse"], cd: path, stderr_to_stdout: true))
    else
      path |> Path.dirname() |> in_git_repo?()
    end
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
