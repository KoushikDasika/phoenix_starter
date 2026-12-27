# Phoenix Starter

Creates a Phoenix app that is already set up the way I like it:

- Phoenix 1.8 and LiveView, with React islands rendered on the server
- Vite, Tailwind v4, shadcn and Zustand
- Phoenix, Vite and PostgreSQL 18 in Docker Compose
- Tool versions pinned with mise, and `just` commands
- Strict Credo, with extra checks for tests and processes
- Tidewave and instructions for coding agents

The package is a set of [Igniter](https://hexdocs.pm/igniter) generators and a
small installer that creates a new app and runs them. For now you install it from
GitHub, not Hex.

## Contents

- [Create an app](#create-an-app)
- [Add it to an existing app](#add-it-to-an-existing-app)
- [Features](#features)
- [What each generator changes](#what-each-generator-changes)
- [Layout of a generated app](#layout-of-a-generated-app)
- [Working on this package](#working-on-this-package)

## Create an app

You need Elixir, Node, Git and Docker. Install the two archives once:

```sh
mix archive.install hex phx_new
mix archive.install github KoushikDasika/phoenix_starter branch main --sparse installer
```

Then create the app and start it:

```sh
mix phoenix_starter.new my_app
cd my_app
mise trust && mise install
mise exec -- just dev setup
mise exec -- just dev up
```

Open <http://localhost:4000>. If mise is activated in your shell, you can leave
out `mise exec --`.

`just dev up` runs the database, Phoenix and Vite in Docker. To run the server on
your machine instead, see [Phoenix and Vite in Docker](#phoenix-and-vite-in-docker).

### Choose the directory

The argument is the directory to create the app in, as with `mix phx.new`:

```sh
mix phoenix_starter.new PATH [--module MODULE] [--app APP]

mix phoenix_starter.new ~/projects/my_app   # anywhere on disk
mix phoenix_starter.new . --app my_app      # the current directory
```

The app name comes from the last part of the path, unless you pass `--app`. If
the directory exists, you are asked before it is used.

### What it does

`mix phoenix_starter.new` does four things:

1. Runs `mix phx.new my_app --no-assets --no-install`.
2. Adds this package to the new app's `mix.exs` for a moment and runs
   `mix phoenix_starter.install --yes`.
3. Removes the package again, unlocks the dependencies it brought in and formats
   the code. The finished app does not depend on this package.
4. Runs `git init` and commits everything as "Create app with phoenix_starter".
   If the directory is already inside a Git repository, it skips this step and
   leaves the files for you to commit.

### Options

| Option | Meaning | Default |
| --- | --- | --- |
| `--app` | OTP application name | from the path |
| `--module` | Main module name | from the app name |
| `--db-port` | Host port for the development database | `5434` |
| `--ref` | Branch, tag or commit of the generators to use | `main` |
| `--source` | Use the generators in a local folder instead of GitHub | |

If you run several apps at once, give each one its own `--db-port`. Use
`--source` to try out template changes before you push them:

```sh
mix phoenix_starter.new ../scratch_app --source ~/git/phoenix_starter
```

The installer reads its options with `OptionParser` in strict mode, so a misspelt
option is an error.

To update the installer, run the `mix archive.install github ...` command again.

## Add it to an existing app

This works for apps created with `mix phx.new --no-assets`. The frontend
generator replaces the esbuild, Tailwind and daisyUI setup. If `:esbuild` or
`:tailwind` is still a dependency, it stops and reports an error.

Commit first, then add the package to `mix.exs`:

```elixir
{:phoenix_starter, github: "KoushikDasika/phoenix_starter", only: :dev, runtime: false}
```

Run all the generators, or only the ones you want:

```sh
mix deps.get
mix phoenix_starter.install              # all of them
mix phoenix_starter.install --db-port 5440
mix phoenix_starter.gen.lint             # only one
```

Before anything is written, you see a diff and are asked to confirm. Pass `--yes`
to skip the question. Remove the package from `mix.exs` afterwards.

| Task | Adds | Options |
| --- | --- | --- |
| `phoenix_starter.install` | Everything below, in this order | `--db-port`, `--yes` |
| `phoenix_starter.gen.toolchain` | mise, `just` commands, README, ignore rules | `--yes` |
| `phoenix_starter.gen.postgres` | `compose.yml` and the repo port | `--db-port`, `--yes` |
| `phoenix_starter.gen.frontend` | Vite, Tailwind, shadcn, React islands, home page | `--yes` |
| `phoenix_starter.gen.docker` | A Compose service for Phoenix and Vite; needs the two above | `--yes` |
| `phoenix_starter.gen.lint` | Credo, ExSlop, LexCredo, checks in `credo/` | `--yes` |
| `phoenix_starter.gen.agents` | Tidewave, `.mcp.json`, `CLAUDE.md`, conventions in `AGENTS.md` | `--yes` |

`mix help <task>` shows the same information.

Each generator declares its options as a
[NimbleOptions](https://hexdocs.pm/nimble_options) schema. The schema gives the
defaults, checks the values (`--db-port 70000` is an error) and writes the
options section of `mix help`. Igniter's `OptionParser` switches are derived from
it.

### Running a generator again

You can run a generator again, for example after the templates change:

- A file that does not exist is created.
- A file you have edited is left alone.
- A file that `phx.new` wrote and nobody has changed is replaced. This is how the
  stock layouts and core components are swapped out.
- Config, dependencies, aliases and the router are changed only where a setting
  is missing or still has its `phx.new` value.

The end-to-end test checks this: it runs the installer a second time on an app it
has just created and expects no changes.

## Features

### LiveView pages with React islands

Pages are LiveViews and HEEx, as in any Phoenix app. A widget that needs state in
the browser, such as a rich editor, a chart or a drag-and-drop list, is written
in React and embedded in the page:

```heex
<.react id="counter" name="Counter" initialCount={0} />
```

The server renders the component first, so the page arrives with its HTML and
works before the JavaScript loads. React then takes over in the browser. The
island sends events to its LiveView with `pushEvent`, and the LiveView passes new
props down when its assigns change. This is
[live_react](https://hexdocs.pm/live_react).

In development, Vite does the server rendering, so changes to a component show up
straight away. In production, `mix assets.deploy` builds a Node bundle into
`priv/react-components`, and the [nodejs](https://hexdocs.pm/nodejs) package runs
it in a small pool of Node processes. Node must be installed where the app runs.
Server rendering is off in tests.

The home page is a working example: a counter island that sends each click to the
LiveView, which shows the count it has received.

### Vite, Tailwind v4, shadcn and Zustand

Vite replaces esbuild and the Tailwind binary. `mix phx.server` starts it as a
watcher, so you still run only one command. It listens on 127.0.0.1 only.

- Tailwind v4 runs as a Vite plugin. Theme colours are CSS variables in
  `assets/css/app.css`, in the format shadcn uses. A `dark` class on an ancestor
  turns on the dark variant.
- [shadcn](https://ui.shadcn.com) components are copied into
  `assets/islands/components/ui`, so you own and can edit them. To add more, run
  `npx shadcn add <name>` in `assets`.
- [Zustand](https://zustand.docs.pmnd.rs) holds state inside an island. Create
  the store once per component instance, as the counter does. A store created at
  module level would be shared between visitors while the server renders.
- TypeScript runs with strict settings, and Vitest runs the frontend tests.
  `mix assets.check` runs both.
- Heroicons come from npm. A small Tailwind plugin keeps the
  `<.icon name="hero-x-mark">` component from `phx.new` working.
- daisyUI is removed. The core components and layouts are rewritten with plain
  Tailwind classes and the shadcn colours.
- LiveView's colocated hooks (`<script :type={Phoenix.LiveView.ColocatedHook}>`)
  work as they do in a stock app.

### PostgreSQL in Docker Compose

`compose.yml` runs PostgreSQL 18 with a health check. Its port is published on
127.0.0.1 only, and on 5434 by default instead of 5432, so it does not clash with
a PostgreSQL installed on your machine. `--db-port` changes the port, and the dev
and test repos are configured to match. A named volume keeps the data between
runs.

### Phoenix and Vite in Docker

`docker/development` holds a Dockerfile, its entrypoint and a Compose file for the
`app` service. The root `compose.yml` includes that file, so `just dev up`
runs the database, Phoenix and Vite.

To run Phoenix and Vite on your machine instead, stop the containers, then use
`just dev services-up` for the database and `just dev server`. The two cannot run
at the same time, because both use ports 4000 and 5173.

- The code is mounted at `/app`, so edits reload as usual. `_build`, `deps` and
  `node_modules` are volumes, kept apart from the copies on your machine.
- On every start, the entrypoint installs the dependencies, creates and migrates
  the database and runs `mix phx.server`.
- The container runs as your user ID. `just dev up` passes it on; with
  plain `docker compose up` it is 1000 unless you set `HOST_UID`.
- Compose sets `DB_HOST`, `DB_PORT` and `BIND_IP`. Without them, the config falls
  back to the values for running on your machine.
- Ports are published on 127.0.0.1 only.
- Tidewave refuses requests that come in through Docker, because they are not from
  localhost inside the container. Use `just dev server` when an agent needs it, or
  pass `allow_remote_access: true` to `plug Tidewave` after reading its
  [security notes](https://tidewave.hexdocs.pm/security.html).

```sh
docker compose exec app mix test
docker compose exec app iex --sname shell --remsh backend
docker compose exec app npm install --prefix assets <package>
```

### Pinned tools with mise, and `just` commands

`mise.toml` pins Erlang, Elixir, Node and `just`, so everyone on the project uses
the same versions. It also installs the
[Expert](https://github.com/expert-lsp/expert) language server and
[beadwork](https://github.com/jallum/beadwork). Hex archives are kept in the
project, in `.mix/`, so copies built for other Elixir versions do not get in the
way. Personal additions go in `mise.local.toml`, which Git ignores.

The `justfile` puts the everyday commands in one place:

| Command | What it does |
| --- | --- |
| `just dev setup` | Install tools and dependencies, start and create the database, build the assets |
| `just dev up` | Run the database, Phoenix and Vite in Docker |
| `just dev server` | Start Phoenix and Vite on this machine instead |
| `just dev shell` | Open IEx with the app loaded |
| `just test` | Start the database if needed and run the Elixir tests; arguments are passed on. Same as `just dev test` |
| `just dev test-frontend` | Type-check the frontend and run its tests |
| `just dev lint` | Compile without warnings, check formatting, run strict Credo |
| `just dev services-up` | Start the database and wait until it is healthy |
| `just dev services-down` | Stop everything in Docker and keep the data |

`just --list dev` lists them.

### No `.env` files

Development settings live in `config/` and the Compose files. Production settings
are read from the process environment in `config/runtime.exs`, as `phx.new` sets
up. `just` is told not to load `.env` files, Git ignores `.env` and `.env.*`, and
the agent instructions say not to create them.

### Strict linting

`mix lint` compiles with warnings as errors, checks formatting and runs
`credo --strict`. `mix precommit` runs the tests, the frontend checks and Credo.

Credo keeps all its default checks, and these are added:

- The recommended checks from [ExSlop](https://hex.pm/packages/ex_slop), which
  catch patterns common in generated code.
- Six checks from [LexCredo](https://hex.pm/packages/lex_credo): names for OTP
  built-ins, no complex `with ... else` blocks, no `Enum.all?` inside assertions,
  no `Process.sleep` in tests, no strict boolean operators on values that may not
  be booleans, and `start_supervised` in tests.
- Three checks in the app's own `credo/` folder:

| Check | Rule |
| --- | --- |
| `AsyncTests` | Every test module runs with `async: true` |
| `NoGlobalStateInTests` | Tests do not change the application or system environment, persistent terms, registered names, named ETS tables or global mocks |
| `NoUnsupervisedProcesses` | No bare `spawn` or `Task.start`; processes run under a supervisor |

They are ordinary Elixir modules, so you can change them or add your own next to
them.

A new app passes all of this out of the box. A few files that `phx.new` writes,
such as `test/support/conn_case.ex` and `data_case.ex`, would fail these checks,
so the generator replaces them with versions that pass.

### Coding agents

- [Tidewave](https://tidewave.ai) runs in development, at `/tidewave/mcp`. With
  it, an agent can read logs, evaluate code and query the database in the running
  app. It is not part of test or production builds.
- `.mcp.json` registers Tidewave, so Claude Code finds it.
- `CLAUDE.md` contains only `@AGENTS.md`, so every agent reads the same file.
- `AGENTS.md` keeps the guidelines that `phx.new` writes and gets a "Project
  conventions" section: run commands through `just`, never use `.env` files,
  build pages with LiveView and use React only for widgets that need it, and run
  `mix precommit` before finishing.

## What each generator changes

### `phoenix_starter.gen.toolchain`

- Adds `mise.toml`, `justfile` and `just/dev.just`.
- Replaces the stock `README.md` with one that explains the commands.
- Adds `/.mix/`, `/.expert/`, `mise.local.toml`, `.env` and `.env.*` to
  `.gitignore`.

### `phoenix_starter.gen.postgres`

- Adds `compose.yml`.
- Sets the repo's `port` in `config/dev.exs` and `config/test.exs`.

### `phoenix_starter.gen.frontend`

- Adds the `assets/` project: `package.json`, the Vite, Vitest, TypeScript and
  shadcn config, `js/app.js`, `js/server.js`, `css/app.css`, the heroicons plugin
  and the islands in `assets/islands`.
- Replaces the stock `core_components.ex`, `layouts.ex` and `root.html.heex`.
- Adds the `SSR` module to the web folder and starts it in the supervision tree,
  before the endpoint.
- Adds `HomeLive` and its test, routes `/` to it, and removes `PageController`,
  its templates and its test.
- Adds the `live_react` and `nodejs` dependencies and imports `react/1` into
  every view.
- Config: the Vite watcher and Vite server rendering in dev, Node server
  rendering in prod, and server rendering off in test.
- Aliases: `assets.setup` (`npm ci`), `assets.build`, `assets.check` and
  `assets.deploy`. `setup` installs and builds the assets, and `precommit` runs
  `assets.check`.
- Removes the prebuilt files in `priv/static/assets` and adds
  `/priv/react-components/` to `.gitignore`.
- Runs `npm install` in `assets` when it is done.

### `phoenix_starter.gen.docker`

- Adds `Dockerfile`, `entrypoint.sh` and `compose.yml` in `docker/development`.
- Includes that Compose file in the root `compose.yml`.
- Makes the repo's `hostname` and `port` in `config/dev.exs` and
  `config/test.exs` read `DB_HOST` and `DB_PORT`.
- Makes the endpoint's `ip` in `config/dev.exs` and Vite's `host` read `BIND_IP`.

### `phoenix_starter.gen.lint`

- Adds `credo`, `ex_slop` and `lex_credo` as dev and test dependencies.
- Adds `.credo.exs` and the checks in `credo/`.
- Replaces the stock `test/support/conn_case.ex` and `data_case.ex`.
- Adds the `lint` alias and puts `credo --strict` in `precommit`.

### `phoenix_starter.gen.agents`

- Adds `tidewave` as a dev dependency and plugs it into the endpoint when it is
  loaded.
- Adds `.mcp.json` and `CLAUDE.md`.
- Adds the "Project conventions" section to `AGENTS.md`.

## Layout of a generated app

This lists only the files that differ from a stock `phx.new --no-assets` app.

```text
my_app/
├── AGENTS.md                  phx.new guidelines and project conventions
├── CLAUDE.md                  @AGENTS.md
├── .mcp.json                  Tidewave for Claude Code
├── .credo.exs                 strict Credo with the extra checks
├── compose.yml                PostgreSQL 18; includes the file below
├── docker/development/        Phoenix and Vite in Docker
│   ├── compose.yml
│   ├── Dockerfile
│   └── entrypoint.sh
├── mise.toml                  pinned tool versions
├── justfile                   loads just/dev.just as `just dev ...`
├── just/
│   └── dev.just
├── credo/                     the project's own Credo checks
│   ├── async_tests.ex
│   ├── no_global_state_in_tests.ex
│   └── no_unsupervised_processes.ex
├── assets/
│   ├── package.json
│   ├── vite.config.js
│   ├── vitest.config.js
│   ├── tsconfig.json
│   ├── components.json        shadcn settings
│   ├── css/app.css            Tailwind and the theme colours
│   ├── js/
│   │   ├── app.js             LiveView socket, hooks, islands
│   │   └── server.js          entry point for server rendering
│   ├── vendor/heroicons.js    Tailwind plugin for <.icon>
│   └── islands/               React components; imported as "@/..."
│       ├── index.ts           components available to <.react name="...">
│       ├── counter/
│       │   ├── Counter.tsx
│       │   ├── store.ts       Zustand store, one per island
│       │   └── store.test.ts
│       ├── components/ui/     shadcn components
│       │   └── button.tsx
│       └── lib/utils.ts
├── lib/my_app_web/
│   ├── ssr.ex                 starts the renderer
│   ├── live/home_live.ex      the home page
│   └── components/
│       ├── core_components.ex rewritten without daisyUI
│       ├── layouts.ex
│       └── layouts/root.html.heex
└── test/
    ├── my_app_web/live/home_live_test.exs
    └── support/
        ├── conn_case.ex
        └── data_case.ex
```

`config/`, `mix.exs`, `router.ex`, `endpoint.ex` and `my_app_web.ex` are edited
in place, as described above. `mix assets.build` writes the browser bundle to
`priv/static/assets` and the server bundle to `priv/react-components`.

## Working on this package

```text
phoenix_starter/
├── lib/
│   ├── mix/tasks/
│   │   ├── phoenix_starter.install.ex         runs every generator
│   │   └── phoenix_starter.gen.*.ex           one file per generator
│   └── phoenix_starter/
│       ├── files.ex                           copies template folders
│       └── options.ex                         NimbleOptions schemas for task options
├── priv/templates/                            one folder per generator
│   ├── toolchain/
│   ├── postgres/
│   ├── frontend/
│   ├── docker/
│   ├── lint/
│   └── agents/
├── installer/                                 the phoenix_starter.new archive
│   ├── mix.exs
│   └── lib/mix/tasks/phoenix_starter.new.ex
└── test/
    ├── mix/tasks/                             one test per generator
    ├── credo/checks_test.exs                  the Credo checks in the templates
    ├── phoenix_starter/options_test.exs
    ├── e2e_test.exs                           creates and checks a real app
    └── support/
```

### Templates

Each folder in `priv/templates` holds ordinary source files for an app called
`sample_app` (`SampleApp`). Edit them as you would edit an app. When they are
copied, `sample_app` and `SampleApp` are replaced in both file paths and file
contents, and `5434` in `compose.yml` becomes the `--db-port` value.

Every file a generator copies comes from its template folder. Changes that cannot
be a whole file, such as dependencies, config, aliases, the router and the
supervision tree, are made in the generator with Igniter, so they also work on an
app that has changed since `phx.new`.

The installer is a separate Mix project because archives cannot have
dependencies. It only runs `mix` commands, so it needs nothing but Elixir.

### Checks

You need [mise](https://mise.jdx.dev), and Docker for the end-to-end test.

```sh
mise install
just dev test   # generators and Credo checks, in memory
just dev lint
just dev e2e    # creates a real app and runs its checks, about three minutes
mix precommit   # test and lint
```

The end-to-end test creates an app with `--source` and `--db-port 5499`. It
starts the app's database and runs its lint, Elixir tests and frontend checks. It
loads the home page from the app's Docker container. It builds the assets and renders the counter with the production Node bundle. Then
it runs the installer a second time and checks that nothing changes.
