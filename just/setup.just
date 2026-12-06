# One-time toolchain setup.

# Trust and install the pinned toolchain.
toolchain:
    mise trust
    mise install

# Prepare toolchain, database, and dependencies for development.
dev: toolchain
    docker compose up -d --wait postgres
    mise exec -- mix deps.get
    mise exec -- mix ecto.create
    mise exec -- mix ecto.migrate
