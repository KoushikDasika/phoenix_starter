defmodule Mix.Tasks.PhoenixStarter.Gen.Agents do
  @shortdoc "Adds Tidewave and instructions for coding agents"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.agents

  Adds Tidewave in development, registers it in `.mcp.json`, points `CLAUDE.md`
  at `AGENTS.md`, and adds this setup's conventions to `AGENTS.md`.
  """
  use Igniter.Mix.Task

  alias Igniter.Code.Common
  alias Igniter.Project.Deps
  alias PhoenixStarter.Files

  @heading "## Project conventions"

  @conventions """
  #{@heading}

  - Run commands through `just`. `just --list dev` shows them.
  - Do not create `.env` files or load them. Secrets come from the process
    environment or from `environment:` in `compose.yml`, and are read in
    `config/runtime.exs`.
  - Build pages with LiveView and HEEx. Use a React component in `assets/islands`
    only for a widget that needs state in the browser, and create its store once
    per component instance.
  - Run `mix precommit` before you finish.
  """

  @plug """
  # Only a dependency in development.
  if Code.ensure_loaded?(Tidewave) do
    plug Tidewave
  end
  """

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task), do: %Igniter.Mix.Task.Info{group: :phoenix_starter}

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    igniter
    |> Deps.add_dep({:tidewave, "~> 0.9", only: :dev}, on_exists: :skip)
    |> Files.copy_tree("agents")
    |> Files.append_missing("AGENTS.md", @heading, @conventions)
    |> plug_tidewave()
  end

  defp plug_tidewave(igniter) do
    path = "lib/#{Files.app(igniter).name}_web/endpoint.ex"

    if Files.contains?(igniter, path, "Tidewave"),
      do: igniter,
      else: Igniter.update_elixir_file(igniter, path, &add_plug(&1, path))
  end

  defp add_plug(zipper, path) do
    case Common.move_to(zipper, &code_reloading_block?/1) do
      {:ok, zipper} -> {:ok, Common.add_code(zipper, @plug, placement: :before)}
      :error -> {:warning, "Add `plug Tidewave` above the code reloader in #{path}."}
    end
  end

  defp code_reloading_block?(%{node: {:if, _, [{:code_reloading?, _, _} | _]}}), do: true
  defp code_reloading_block?(_zipper), do: false
end
