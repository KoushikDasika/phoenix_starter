set working-directory := ".."

# Run the generator tests.
test *ARGS:
    mise exec -- mix test {{ARGS}}

# Compile without warnings, check formatting, and run strict Credo.
lint:
    mise exec -- mix lint
