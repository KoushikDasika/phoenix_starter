defmodule PhoenixStarter.BootstrapTest do
  use ExUnit.Case, async: true

  import Igniter.Test

  alias PhoenixStarter.Bootstrap

  test "a fresh project receives baseline files and lint wiring" do
    igniter = test_project() |> Bootstrap.apply()

    assert igniter.issues == []
    assert igniter.warnings == []
    assert content(igniter, "mise.toml") =~ ~s(elixir = "1.20.2-otp-29")
    assert content(igniter, "mise.toml") =~ ~s(erlang = "29.0.3")
    assert content(igniter, "mise.toml") =~ ~s(node = "26")
    assert content(igniter, "AGENT.md") =~ "Secrets: no dotenv files"
    assert content(igniter, ".gitignore") =~ ".env.*"
    assert content(igniter, "justfile") =~ "set dotenv-load := false"
    assert content(igniter, "just/dev.just") =~ "mise exec -- mix lint"
    assert content(igniter, "just/setup.just") =~ "mise install"
    assert content(igniter, ".credo.exs") =~ "strict: true"
    assert content(igniter, "mix.exs") =~ "credo --strict"
    assert content(igniter, "mix.exs") =~ ":lex_credo"
    refute Enum.any?(Rewrite.paths(igniter.rewrite), &String.starts_with?(&1, ".env"))
  end

  test "a second run is a no-op" do
    test_project()
    |> Bootstrap.apply()
    |> apply_igniter!()
    |> Bootstrap.apply()
    |> assert_unchanged()
  end

  test "existing unrelated configuration and recipes are retained" do
    igniter =
      test_project(
        files: %{
          "mise.toml" =>
            "[tools]\nelixir = \"old\"\npython = \"3.13\"\n[env]\nCUSTOM = \"yes\"\n",
          "AGENT.md" => "# Local instructions\n\n## Testing\n\nKeep tests async.\n",
          ".gitignore" => "/local-cache/\n",
          "justfile" => "set dotenv-load := true\n\ncustom:\n    echo custom\n",
          "just/dev.just" => "test *ARGS:\n    custom-test {{ARGS}}\n",
          ".credo.exs" => "%{configs: [%{name: \"default\", strict: false}]}\n"
        }
      )
      |> Bootstrap.apply()

    assert content(igniter, "mise.toml") =~ ~s(python = "3.13")
    assert content(igniter, "mise.toml") =~ ~s(CUSTOM = "yes")
    refute content(igniter, "mise.toml") =~ ~s(elixir = "old")
    assert content(igniter, "AGENT.md") =~ "Keep tests async."
    assert content(igniter, ".gitignore") =~ "/local-cache/"
    assert content(igniter, "justfile") =~ "echo custom"
    refute content(igniter, "justfile") =~ "dotenv-load := true"
    assert content(igniter, "just/dev.just") =~ "custom-test {{ARGS}}"
    assert content(igniter, ".credo.exs") =~ "strict: true"

    igniter |> apply_igniter!() |> Bootstrap.apply() |> assert_unchanged()
  end

  test "the native task stages the same baseline" do
    igniter = test_project() |> Mix.Tasks.Starter.Ignite.igniter()
    assert content(igniter, "justfile") =~ ~s(mod dev "just/dev.just")
    assert igniter.issues == []
  end

  defp content(igniter, path) do
    igniter.rewrite |> Rewrite.source!(path) |> Rewrite.Source.get(:content)
  end
end
