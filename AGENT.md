# Agent instructions

## Secrets: no dotenv files

- Do not create `.env` files or add any code path that loads dotenv files.
- Secrets must arrive through Docker Compose (`compose.yml` `environment:` or
  `secrets:`) or the real process environment.
- Read secrets with `System.get_env/1` or configuration in `runtime.exs`, and
  document each variable in `compose.yml`. Never commit a secret.
