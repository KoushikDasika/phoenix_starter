defmodule Mix.Tasks.PhoenixStarter.Gen.FrontendTest do
  use PhoenixStarter.GeneratorCase, async: true

  @task "phoenix_starter.gen.frontend"

  setup_all do
    %{app: phoenix_app() |> generate(@task) |> apply_igniter!()}
  end

  test "replaces the generated home page", %{app: app} do
    assert read(app, "lib/demo_app_web/router.ex") =~ ~r|live\(?\s?"/", HomeLive|
    assert read(app, "lib/demo_app_web/live/home_live.ex") =~ "defmodule DemoAppWeb.HomeLive"
    refute Igniter.exists?(app, "lib/demo_app_web/controllers/page_controller.ex")
    refute Igniter.exists?(app, "test/demo_app_web/controllers/page_controller_test.exs")
  end

  test "starts the server renderer before the endpoint", %{app: app} do
    assert read(app, "lib/demo_app/application.ex") =~
             ~r/DemoAppWeb\.SSR,.*DemoAppWeb\.Endpoint\n/s
  end

  test "renders through Vite in dev, Node in prod, and not in tests", %{app: app} do
    assert read(app, "config/dev.exs") =~ "LiveReact.SSR.ViteJS"
    assert read(app, "config/dev.exs") =~ ~s(npm: ["run", "dev")
    assert read(app, "config/prod.exs") =~ "LiveReact.SSR.NodeJS"
    assert read(app, "config/test.exs") =~ "config :live_react, ssr: false"
  end

  test "makes <.react> available in templates", %{app: app} do
    assert read(app, "lib/demo_app_web.ex") =~ ~r/import\(?\s?LiveReact, only: \[react: 1\]/
  end

  test "leaves no daisyUI classes behind", %{app: app} do
    for file <- ~w(core_components.ex layouts.ex) do
      refute read(app, "lib/demo_app_web/components/#{file}") =~ ~r/daisy|\bbtn\b|alert-|navbar/
    end
  end

  test "keeps a layout that was edited" do
    path = "lib/demo_app_web/components/layouts/root.html.heex"
    app = phoenix_app() |> edit(path, "<html>mine</html>") |> generate(@task)

    assert read(app, path) == "<html>mine</html>"
  end

  test "refuses an app that has the default Phoenix assets" do
    app = generate(phoenix_app([]), @task)

    assert [issue] = app.issues
    assert issue =~ "--no-assets"
  end
end
