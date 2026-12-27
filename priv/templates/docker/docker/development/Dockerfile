# The development image: Elixir and Node only. The code is mounted at /app, and
# entrypoint.sh installs the dependencies. Keep the versions in step with mise.toml.
FROM node:26-trixie-slim AS node

FROM hexpm/elixir:1.20.2-erlang-29.0.3-debian-trixie-20260713

# inotify-tools is for live reload, build-essential for packages with C code.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential ca-certificates curl git inotify-tools && \
    rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Use your own user ID, so files written to the mounted code belong to you.
ARG UID=1000
RUN useradd --create-home --non-unique --uid "$UID" --shell /bin/bash dev

# New volumes take their owner from these folders.
WORKDIR /app
RUN mkdir -p _build deps assets/node_modules && chown -R dev /app
USER dev

RUN mix local.hex --force && mix local.rebar --force

EXPOSE 4000 5173

# Through sh, so the script does not need to be executable.
ENTRYPOINT ["sh", "/app/docker/development/entrypoint.sh"]
