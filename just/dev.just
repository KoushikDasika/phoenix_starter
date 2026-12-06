# Development workflows. Recipes run from the repository root.

# Start the Phoenix server.
up:
    mise exec -- mix phx.server

# Run the test suite (Mix + frontend) with warnings as errors.
test *ARGS:
    mise exec -- mix test --warnings-as-errors {{ARGS}}
    mise exec -- npm --prefix assets run test-frontend

# Run only the frontend (Vitest) tests.
test-frontend:
    mise exec -- npm --prefix assets run test-frontend

# Static analysis: compile, strict Credo, and format check.
lint:
    mise exec -- mix lint

# Open an IEx shell with the app loaded.
shell:
    mise exec -- iex -S mix

# Start the local database services and wait for health.
services-up:
    docker compose up -d --wait postgres

# Stop the local database services, keeping volumes and data.
services-down:
    docker compose down
