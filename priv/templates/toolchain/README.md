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

`just dev up` runs the database, Phoenix and Vite in Docker. Your code is mounted
into the container, so edits show up straight away. To run a command in there, use
`docker compose exec app mix test`, for example.

To run Phoenix and Vite on your machine instead, stop the containers first,
because both use ports 4000 and 5173:

```sh
just dev services-up
just dev server
```

## Commands

| Command | What it does |
| --- | --- |
| `just dev up` | Run the database, Phoenix and Vite in Docker |
| `just dev server` | Start Phoenix and Vite on this machine instead |
| `just test` | Start the database if needed and run the Elixir tests |
| `just dev test-frontend` | Type-check the frontend and run its tests |
| `just dev lint` | Compile without warnings, check formatting, run Credo |
| `just dev shell` | Open IEx with the app loaded |
| `just dev services-up` | Start the database |
| `just dev services-down` | Stop everything in Docker and keep the data |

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
the Compose files. Production settings are read from the environment in
`config/runtime.exs`.

In production, build the assets with `MIX_ENV=prod mix assets.deploy`. Node must
be installed where the app runs, because it renders the React islands.
