# Development workflows. Recipes run from the repository root.

# Start the Phoenix server.
up:
    mise exec -- mix phx.server

# Run the test suite with warnings as errors.
test:
    mise exec -- mix test --warnings-as-errors

# Open an IEx shell with the app loaded.
shell:
    mise exec -- iex -S mix
