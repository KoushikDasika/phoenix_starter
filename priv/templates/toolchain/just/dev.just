# Recipes in a module start in the module's own folder.
set working-directory := ".."

# Install tools and dependencies, start the database, and prepare the app.
setup:
    mise install
    mise exec -- mix local.hex --if-missing --force
    mise exec -- mix local.rebar --if-missing --force
    docker compose up -d --wait
    mise exec -- mix setup

# Start the Phoenix server.
up:
    mise exec -- mix phx.server

# Open IEx with the app loaded.
shell:
    mise exec -- iex -S mix

# Run the Elixir tests.
test *ARGS:
    mise exec -- mix test {{ARGS}}

# Type-check the frontend and run its tests.
test-frontend:
    mise exec -- mix assets.check

# Compile without warnings, check formatting, and run strict Credo.
lint:
    mise exec -- mix lint

# Start the database and wait until it is healthy.
services-up:
    docker compose up -d --wait

# Stop the database. Data is kept.
services-down:
    docker compose down
