#!/bin/sh
set -e

# Elixir dependencies first: assets/package.json links to packages in deps/.
mix deps.get
npm install --prefix assets --no-audit --no-fund

mix ecto.create
mix ecto.migrate

# Phoenix starts Vite as a watcher. The node name lets you attach IEx:
#   docker compose exec app iex --sname shell --remsh backend
exec elixir --sname backend -S mix phx.server
