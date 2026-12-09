if Code.ensure_loaded?(Igniter) do
  defmodule PhoenixStarter.Bootstrap do
    @moduledoc "Stages the starter baseline in Igniter without writing directly to disk."

    @tools [
      {"erlang", "29.0.3"},
      {"elixir", "1.20.2-otp-29"},
      {"node", "26"},
      {"just", "1.52.0"},
      {"gh", "2.102.0"},
      {"rtk", "1.0.1"},
      {"\"github:jallum/beadwork\"", "0.13.3"},
      {"\"github:expert-lsp/expert\"", "latest"}
    ]
    @ignores ~w(.env .env.* mise.local.toml /.mix/ /assets/node_modules/
                /priv/static/assets/ /priv/react-components/ /.expert/
                /e2e/node_modules/ /e2e/test-results/ /e2e/playwright-report/)
    @secrets """
    ## Secrets: no dotenv files

    - Do not create `.env` files or add any code path that loads dotenv files.
    - Secrets must arrive through Docker Compose (`compose.yml` `environment:` or
      `secrets:`) or the real process environment.
    - Read secrets with `System.get_env/1` or configuration in `runtime.exs`, and
      document each variable in `compose.yml`. Never commit a secret.
    """
    @dev_recipes [
      {"up", "up:\n    mise exec -- mix phx.server\n"},
      {"test", "test *ARGS:\n    mise exec -- mix test --warnings-as-errors {{ARGS}}\n"},
      {"shell", "shell:\n    mise exec -- iex -S mix\n"},
      {"lint", "lint:\n    mise exec -- mix lint\n"}
    ]

    @doc "Stage baseline files and semantic Mix dependency/alias edits."
    def apply(igniter) do
      igniter
      |> update("mise.toml", "", &toolchain/1)
      |> update("AGENT.md", "# Agent instructions\n", &secrets/1)
      |> update(".gitignore", "", &ignore_rules/1)
      |> update("justfile", "", &commands/1)
      |> update("just/dev.just", "", &dev_commands/1)
      |> update("just/setup.just", "", &setup_commands/1)
      |> update(".credo.exs", "%{configs: [%{name: \"default\", strict: true}]}\n", fn text ->
        String.replace(text, ~r/strict:\s*false/, "strict: true")
      end)
      |> lint()
    end

    defp update(igniter, path, initial, updater) do
      Igniter.create_or_update_file(igniter, path, updater.(initial), fn source ->
        contents = source |> Rewrite.Source.get(:content) |> updater.()
        Rewrite.Source.update(source, :content, contents)
      end)
    end

    defp toolchain(text) do
      text
      |> section("tools", Enum.map(@tools, fn {key, value} -> {key, inspect(value)} end))
      |> section("env", [{"MIX_ARCHIVES", inspect("{{config_root}}/.mix/archives")}])
    end

    defp section(text, name, settings) do
      pattern = Regex.compile!("^\\[#{name}\\][ \\t]*\\n(.*?)(?=^\\[|\\z)", "ms")

      case Regex.run(pattern, text) do
        nil ->
          append(text, "[#{name}]\n" <> settings("", settings))

        _match ->
          Regex.replace(pattern, text, fn _whole, body ->
            "[#{name}]\n" <> settings(body, settings)
          end)
      end
    end

    defp settings(body, settings) do
      Enum.reduce(settings, body, fn {key, value}, text ->
        pattern = Regex.compile!("^#{Regex.escape(key)}[ \\t]*=[^\\n]*(?:\\n|$)", "m")
        put_block(text, pattern, "#{key} = #{value}\n")
      end)
    end

    defp secrets(text) do
      put_block(text, ~r/^## Secrets: no dotenv files\n.*?(?=^## |\z)/ms, @secrets)
    end

    defp ignore_rules(text) do
      Enum.reduce(@ignores, text, fn rule, text ->
        case rule in String.split(text, "\n", trim: true) do
          true -> text
          false -> String.trim_trailing(text) <> "\n" <> rule <> "\n"
        end
      end)
    end

    defp commands(text) do
      text
      |> put_block(~r/^set dotenv-load[^\n]*(?:\n|$)/m, "set dotenv-load := false\n")
      |> put_block(~r/^mod dev[^\n]*(?:\n|$)/m, "mod dev \"just/dev.just\"\n")
      |> put_block(~r/^mod setup[^\n]*(?:\n|$)/m, "mod setup \"just/setup.just\"\n")
    end

    defp dev_commands(text) do
      Enum.reduce(@dev_recipes, text, fn {name, recipe}, text ->
        case Regex.match?(Regex.compile!("^#{name}(?:[ :])", "m"), text) do
          true -> text
          false -> append(text, recipe)
        end
      end)
      |> put_block(~r/^lint:[^\n]*\n(?:[ \t]+[^\n]*\n)*/m, "lint:\n    mise exec -- mix lint\n")
    end

    defp setup_commands(text) do
      case Regex.match?(~r/^toolchain:/m, text) do
        true -> text
        false -> append(text, "toolchain:\n    mise trust\n    mise install\n")
      end
    end

    defp put_block(text, pattern, block) do
      case Regex.match?(pattern, text) do
        true -> Regex.replace(pattern, text, fn _match -> block end)
        false -> append(text, block)
      end
    end

    defp append(text, block), do: String.trim_trailing(text) <> "\n\n" <> block

    defp lint(igniter) do
      dependencies = [{:credo, "~> 1.7"}, {:lex_credo, "~> 0.4.1"}, {:ex_slop, "~> 0.4.5"}]

      igniter =
        Enum.reduce(dependencies, igniter, fn {name, version}, igniter ->
          Igniter.Project.Deps.add_dep(
            igniter,
            {name, version, only: [:dev, :test], runtime: false},
            on_exists: :skip
          )
        end)

      igniter
      |> Igniter.Project.TaskAliases.add_alias(:lint, ["compile --warnings-as-errors"],
        if_exists: :prepend
      )
      |> Igniter.Project.TaskAliases.add_alias(
        :lint,
        ["credo --strict", "format --check-formatted"],
        if_exists: :append
      )
    end
  end
end
