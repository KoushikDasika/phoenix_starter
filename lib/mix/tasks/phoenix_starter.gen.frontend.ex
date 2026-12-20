defmodule Mix.Tasks.PhoenixStarter.Gen.Frontend do
  @shortdoc "Adds Vite, Tailwind, shadcn and server-rendered React islands"
  @moduledoc """
  #{@shortdoc}

      mix phoenix_starter.gen.frontend

  Pages stay LiveView and HEEx. React components in `assets/islands` are embedded
  with `<.react name="...">` where a widget needs state in the browser. They are
  server-rendered by Vite in development and by Node in production.

  Expects an app created with `mix phx.new --no-assets`, because it replaces the
  esbuild, Tailwind and daisyUI setup that `phx.new` adds otherwise.
  """
  use Igniter.Mix.Task

  alias Igniter.Code.Common
  alias Igniter.Project.{Application, Config, Deps, TaskAliases}
  alias PhoenixStarter.Files

  # Strings that only appear in the files as phx.new writes them.
  @stock %{
    "lib/sample_app_web/components/core_components.ex" => "daisyUI",
    "lib/sample_app_web/components/layouts.ex" => "navbar",
    "lib/sample_app_web/components/layouts/root.html.heex" => "/assets/default.css"
  }

  @vite_host "http://127.0.0.1:5173"

  @impl Igniter.Mix.Task
  def info(_argv, _composing_task), do: %Igniter.Mix.Task.Info{group: :phoenix_starter}

  @impl Igniter.Mix.Task
  def igniter(igniter) do
    if Enum.any?([:esbuild, :tailwind], &Deps.has_dep?(igniter, &1)) do
      Igniter.add_issue(igniter, """
      This app already has the esbuild and Tailwind setup from mix phx.new.
      Create the app with `mix phx.new my_app --no-assets` and try again.
      """)
    else
      generate(igniter, Files.app(igniter))
    end
  end

  defp generate(igniter, app) do
    igniter
    |> remove_stock_assets()
    |> Files.copy_tree("frontend", stock: @stock)
    |> Files.ignore("Frontend build output", [
      "/assets/node_modules/",
      "/priv/static/assets/",
      "/priv/react-components/"
    ])
    |> Deps.add_dep({:live_react, "~> 2.0"}, on_exists: :skip)
    |> Deps.add_dep({:nodejs, "~> 3.1"}, on_exists: :skip)
    |> Application.add_new_child(Module.concat(app.web, SSR),
      after: fn child -> child != Module.concat(app.web, Endpoint) end
    )
    |> configure(app)
    |> aliases()
    |> import_react(app)
    |> replace_home_page(app)
    |> Igniter.add_task("cmd", ["--cd", "assets", "npm", "install", "--no-audit", "--no-fund"])
  end

  defp configure(igniter, app) do
    watchers = quote do: [npm: ["run", "dev", cd: Path.expand("../assets", __DIR__)]]

    igniter
    |> Config.configure(
      "dev.exs",
      app.name,
      [Module.concat(app.web, Endpoint), :watchers],
      {:code, watchers},
      updater: &replace_empty_list(&1, watchers)
    )
    |> Config.configure_new("dev.exs", :live_react, [:vite_host], @vite_host)
    |> Config.configure_new("dev.exs", :live_react, [:ssr_module], LiveReact.SSR.ViteJS)
    |> Config.configure_new("prod.exs", :live_react, [:ssr_module], LiveReact.SSR.NodeJS)
    |> Config.configure_new(
      "prod.exs",
      :live_react,
      [:ssr_filepath],
      "./react-components/server.mjs"
    )
    |> Config.configure_new("test.exs", :live_react, [:ssr], false)
  end

  defp replace_empty_list(zipper, code) do
    if Common.nodes_equal?(zipper, []),
      do: {:ok, Common.replace_code(zipper, code)},
      else: {:ok, zipper}
  end

  defp aliases(igniter) do
    # Assets import hooks that the Elixir compiler extracts, so compile first.
    igniter
    |> TaskAliases.add_alias("assets.setup", ["cmd --cd assets npm ci"])
    |> TaskAliases.add_alias("assets.build", ["compile", "cmd --cd assets npm run build"])
    |> TaskAliases.add_alias("assets.check", ["cmd --cd assets npm run check"])
    |> TaskAliases.add_alias("assets.deploy", ["assets.build", "phx.digest"])
    |> TaskAliases.add_alias(:setup, ["assets.setup", "assets.build"], if_exists: :append)
    |> TaskAliases.add_alias(:precommit, ["assets.check"], if_exists: :append)
  end

  defp import_react(igniter, app) do
    path = "lib/#{app.name}_web.ex"

    if Files.contains?(igniter, path, "import LiveReact") do
      igniter
    else
      edit(igniter, path, "import CoreComponents", &core_components_import?/1, fn zipper ->
        Common.add_code(zipper, "import LiveReact, only: [react: 1]")
      end)
    end
  end

  defp replace_home_page(igniter, app) do
    router = "lib/#{app.name}_web/router.ex"
    web = "lib/#{app.name}_web/controllers"

    if Files.contains?(igniter, router, "PageController, :home") do
      igniter
      |> edit(router, "PageController route", &home_route?/1, fn zipper ->
        Common.replace_code(zipper, ~s|live "/", HomeLive|)
      end)
      |> Igniter.rm("#{web}/page_controller.ex")
      |> Igniter.rm("#{web}/page_html.ex")
      |> Igniter.rm("#{web}/page_html/home.html.heex")
      |> Igniter.rm("test/#{app.name}_web/controllers/page_controller_test.exs")
    else
      igniter
    end
  end

  defp core_components_import?(%{node: {:import, _, [{:__aliases__, _, parts}]}}),
    do: List.last(parts) == :CoreComponents

  defp core_components_import?(_zipper), do: false

  defp home_route?(%{node: {:get, _, [_path, {:__aliases__, _, [:PageController]}, _action]}}),
    do: true

  defp home_route?(_zipper), do: false

  defp edit(igniter, path, description, target?, fun) do
    Igniter.update_elixir_file(igniter, path, fn zipper ->
      case Common.move_to(zipper, target?) do
        {:ok, zipper} -> {:ok, fun.(zipper)}
        :error -> {:warning, "Could not find the #{description} in #{path}."}
      end
    end)
  end

  defp remove_stock_assets(igniter) do
    ["css/app.css", "js/app.js", "default.css"]
    |> Enum.map(&Path.join("priv/static/assets", &1))
    |> Enum.filter(&Igniter.exists?(igniter, &1))
    |> Enum.reduce(igniter, &Igniter.rm(&2, &1))
  end
end
