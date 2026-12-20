defmodule Mix.Tasks.PhoenixStarter.Gen.Toolchain do
  @shortdoc "Adds pinned tool versions and just commands"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.toolchain

  Adds `mise.toml`, a `justfile` with `just dev ...` commands, a README that
  explains them, and ignore rules for local tool state and dotenv files.
  """
  use Igniter.Mix.Task

  alias PhoenixStarter.Files

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task), do: %Igniter.Mix.Task.Info{group: :phoenix_starter}

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    igniter
    |> Files.copy_tree("toolchain", stock: %{"README.md" => "Run `mix setup` to install"})
    |> Files.ignore("Local tool state", ["/.mix/", "/.expert/", "mise.local.toml"])
    |> Files.ignore("Dotenv files are not used here", [".env", ".env.*"])
  end
end
