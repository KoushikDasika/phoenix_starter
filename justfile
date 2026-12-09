# Root command surface. Recipes live in just/ modules; `just --list` discovers them.
set dotenv-load := false

mod dev "just/dev.just"
mod setup "just/setup.just"
