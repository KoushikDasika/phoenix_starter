defmodule Mix.Tasks.PhoenixStarter.Install do
  # Options for the generators it runs. Each generator validates its own.
  @schema [db_port: PhoenixStarter.Options.db_port()]

  @shortdoc "Applies every Phoenix Starter generator to this app"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.install

  Expects an app created with `mix phx.new my_app --no-assets`. Shows a diff and
  asks before writing; pass `--yes` to skip the question.

  ## Options

  #{PhoenixStarter.Options.docs(@schema)}
  """
  use Igniter.Mix.Task

  @generators ~w(
    phoenix_starter.gen.toolchain
    phoenix_starter.gen.postgres
    phoenix_starter.gen.frontend
    phoenix_starter.gen.docker
    phoenix_starter.gen.lint
    phoenix_starter.gen.agents
  )

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task) do
    %Igniter.Mix.Task.Info{
      group: :phoenix_starter,
      example: "mix phoenix_starter.install --db-port 5440",
      composes: @generators,
      schema: PhoenixStarter.Options.switches(@schema),
      only: [:dev],
      runtime: false
    }
  end

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    PhoenixStarter.Options.validate!(igniter.args.options, @schema)
    Enum.reduce(@generators, igniter, &Igniter.compose_task(&2, &1))
  end
end
