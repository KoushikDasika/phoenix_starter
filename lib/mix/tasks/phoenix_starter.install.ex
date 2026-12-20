defmodule Mix.Tasks.PhoenixStarter.Install do
  @shortdoc "Applies every Phoenix Starter generator to this app"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.install

  Expects an app created with `mix phx.new my_app --no-assets`. Shows a diff and
  asks before writing; pass `--yes` to skip the question.
  """
  use Igniter.Mix.Task

  @generators ~w(
    phoenix_starter.gen.toolchain
  )

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task) do
    %Igniter.Mix.Task.Info{
      group: :phoenix_starter,
      example: "mix phoenix_starter.install",
      composes: @generators,
      only: [:dev],
      runtime: false
    }
  end

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    Enum.reduce(@generators, igniter, &Igniter.compose_task(&2, &1))
  end
end
