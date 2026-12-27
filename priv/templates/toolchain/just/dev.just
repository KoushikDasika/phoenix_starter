# Recipes in a module start in the module's own folder.
set working-directory := ".."

# Install tools and dependencies, start the database, and prepare the app.
setup:
    mise install
    mise exec -- mix local.hex --if-missing --force
    mise exec -- mix local.rebar --if-missing --force
    docker compose up -d --wait postgres
    mise exec -- mix setup

# Run the database, Phoenix and Vite in Docker.
up:
    # Docker would create missing mount points as root.
    mkdir -p _build deps assets/node_modules
    HOST_UID="$(id -u)" docker compose up --build

# Start Phoenix and Vite on this machine instead. Needs `setup` and `services-up`.
server:
    mise exec -- mix phx.server

# Open IEx with the app loaded.
shell:
    mise exec -- iex -S mix

# Start the database if needed and run the Elixir tests.
test *ARGS: services-up
    mise exec -- mix test {{ARGS}}

# Type-check the frontend and run its tests.
test-frontend:
    mise exec -- mix assets.check

# Compile without warnings, check formatting, and run strict Credo.
lint:
    mise exec -- mix lint

# Start the database and wait until it is healthy.
services-up:
    docker compose up -d --wait postgres

# Stop everything in Docker. Data is kept.
services-down:
    docker compose down
