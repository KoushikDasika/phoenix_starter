set working-directory := ".."

# Run the generator tests.
test *ARGS:
    mise exec -- mix test {{ARGS}}

# Compile without warnings, check formatting, and run strict Credo.
lint:
    mise exec -- mix lint

# Create a real app and run its checks. Needs network, Node and Docker.
e2e:
    mise exec -- mix test --only e2e
