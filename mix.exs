defmodule PhoenixStarter.MixProject do
  use Mix.Project

  def project do
    [
      app: :phoenix_starter,
      version: "0.1.0",
      elixir: "~> 1.17",
      elixirc_paths: elixirc_paths(Mix.env()),
      description: "Generators that set up a Phoenix app with a fixed set of conventions",
      aliases: aliases(),
      deps: deps()
    ]
  end

  def application, do: [extra_applications: [:logger]]

  def cli, do: [preferred_envs: [precommit: :test]]

  # The Credo checks we hand to generated apps are compiled in test so they can be tested.
  defp elixirc_paths(:test), do: ["lib", "test/support", "priv/templates/lint/credo"]
  defp elixirc_paths(_env), do: ["lib"]

  defp deps do
    [
      {:igniter, "~> 0.9"},
      {:nimble_options, "~> 1.1"},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:ex_slop, "~> 0.4.5", only: [:dev, :test], runtime: false},
      {:phx_new, "~> 1.8", only: :test, runtime: false}
    ]
  end

  defp aliases do
    [
      lint: ["compile --warnings-as-errors", "format --check-formatted", "credo --strict"],
      # Tests first: they start Credo themselves, which fails once lint has run it.
      precommit: ["deps.unlock --check-unused", "test", "lint"]
    ]
  end
end
