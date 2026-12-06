# Editor and agent setup

## Expert (Elixir LSP)

Installed through mise (`mise install`). Start it with `expert --stdio`.

Neovim 0.11+ (native LSP; root markers and filetypes for this project):

```lua
vim.lsp.config("expert", {
  cmd = { "expert", "--stdio" },
  root_markers = { "mix.exs", ".git" },
  filetypes = { "elixir", "eelixir", "heex" },
})
vim.lsp.enable("expert")
```

Zed downloads its own Elixir language server the first time an Elixir file is
opened, so no manual install is required; Expert remains available for editors
that speak plain LSP over stdio.

## Tidewave (dev-only MCP)

While `just dev up` is running, Tidewave exposes an MCP server at
`http://localhost:4000/tidewave/mcp`. `.mcp.json` registers it for MCP clients.
Tidewave is a dev-only dependency and is not present in production.
