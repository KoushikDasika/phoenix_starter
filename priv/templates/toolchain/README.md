# SampleApp

A Phoenix app with server-rendered React islands.

## Start

You need [mise](https://mise.jdx.dev) and Docker.

```sh
mise trust && mise install
mise exec -- just dev setup
mise exec -- just dev up
```

Then open <http://localhost:4000>. If mise is activated in your shell, you can
leave out `mise exec --`.

## Commands

| Command | What it does |
| --- | --- |
| `just dev up` | Start the server |
| `just dev test` | Run the Elixir tests |
| `just dev test-frontend` | Type-check the frontend and run its tests |
| `just dev lint` | Compile without warnings, check formatting, run Credo |
| `just dev shell` | Open IEx with the app loaded |
| `just dev services-up` | Start the database |
| `just dev services-down` | Stop the database and keep its data |

Run `mix precommit` before you commit.

## Layout

- `lib/sample_app_web/live` holds the pages. They are LiveViews.
- `assets/islands` holds the React islands. List a component in
  `assets/islands/index.ts`, then render it with `<.react name="...">`.
- `assets/islands/components/ui` holds shadcn components. Add more from `assets`
  with `npx shadcn add <name>`.
- `credo` holds this project's own lint checks.

## Settings

There are no `.env` files. Development settings are in `config` and
`compose.yml`. Production settings are read from the environment in
`config/runtime.exs`.

In production, build the assets with `MIX_ENV=prod mix assets.deploy`. Node must
be installed where the app runs, because it renders the React islands.
