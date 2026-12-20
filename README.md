# Phoenix Starter

Creates a Phoenix app that is already set up the way I like it:

- Phoenix 1.8 and LiveView, with React islands rendered on the server
- Vite, Tailwind v4, shadcn and Zustand
- PostgreSQL 18 in Docker Compose
- Tool versions pinned with mise, and `just` commands
- Strict Credo, with extra checks for tests and processes
- Tidewave and instructions for coding agents

## Create an app

Install the two archives once. You also need Node, Git and Docker.

```sh
mix archive.install hex phx_new
mix archive.install github KoushikDasika/phoenix_starter branch main --sparse installer
```

Then:

```sh
mix phoenix_starter.new my_app
```

The new app does not depend on this package. Its README explains how to start it.
Pass `--db-port 5440` if another app already uses port 5434. See
`mix help phoenix_starter.new` for the other options.

## Add it to an existing app

This works for apps created with `mix phx.new --no-assets`. Commit first, then add
the package to `mix.exs`:

```elixir
{:phoenix_starter, github: "KoushikDasika/phoenix_starter", only: :dev, runtime: false}
```

Run all the generators, or only one:

```sh
mix deps.get
mix phoenix_starter.install
mix phoenix_starter.gen.lint
```

You see a diff before anything is written. You can remove the package afterwards.

| Generator | Adds |
| --- | --- |
| `phoenix_starter.gen.toolchain` | `mise.toml`, `justfile`, README, ignore rules |
| `phoenix_starter.gen.postgres` | `compose.yml` and the repo port |
| `phoenix_starter.gen.frontend` | Vite, Tailwind, shadcn, React islands, home page |
| `phoenix_starter.gen.lint` | Credo, ExSlop, LexCredo, checks in `credo/` |
| `phoenix_starter.gen.agents` | Tidewave, `.mcp.json`, `CLAUDE.md`, conventions in `AGENTS.md` |

Generators can be run again. They add missing files and leave files you edited
alone. The exception is a file still exactly as `phx.new` wrote it, which is
replaced.

## Change what gets generated

The files in `priv/templates` are ordinary source files for an app called
`sample_app`. Edit them directly. The name is swapped when they are copied.

```sh
just dev test   # fast, in memory
just dev lint
just dev e2e    # creates a real app and runs its checks, about two minutes
```
