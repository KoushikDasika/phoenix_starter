defmodule PhoenixStarterNew.MixProject do
  use Mix.Project

  def project do
    [
      app: :phoenix_starter_new,
      version: "0.1.0",
      elixir: "~> 1.17",
      description: "Creates a new app with mix phoenix_starter.new",
      deps: []
    ]
  end

  def application, do: [extra_applications: [:logger]]
end
