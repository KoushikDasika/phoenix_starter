# HANDOFF — phoenix_starter epic (overnight run)

Owner: HoorayHarness agent. Started: overnight, user asleep. User expects the
epic `phoenix_-b6n` (Phases 0–9) driven to completion with one PR per ticket.

## Delivery decisions (pragmatic, authorized by user)

- **Inline stacked branches, not per-ticket worktrees.** The user said "make the
  phoenix app in the current folder" and is asleep expecting throughput. The
  worktree-per-ticket work loop proved unreliable earlier. Each phase lands on
  its own branch off the previous phase, pushed with an open PR. The user keeps
  merge control and merges in the morning, in order.
- **Bootstrap commit** = raw `mix phx.new` generator output, kept distinct from
  phase work, per the Phase 0 ticket.
- **MIX_ARCHIVES** is a project-local path (`{{config_root}}/.mix/archives`),
  not `false`. `false` is not a boolean flag for Mix; it would repoint Mix at a
  relative dir named `false`. Confirmed the path form expands (archives landed
  in `.mix/archives/`).
- **Expert LSP** is pinned via the `ubi:` fallback because the sandbox cannot run
  `gh release view` to confirm the aarch64 asset name. Asset selection is
  UNVERIFIED; re-check on a real host (`gh release view --repo expert-lsp/expert`).

## Phase 3 notes (deviations)

- Removed the phase-2 example components (`Simple`, `Link`, `LinkExample`) and
  `index.js`; the registry now exports only `Counter`.
- `button.tsx` imports `cn` from `../../lib/utils` because the `@` alias is
  scoped to `react-components` while `lib/utils.ts` lives at `assets/lib`.
- `<.icon>` renders inline Heroicon SVGs; the old class-based path depended on a
  v3-era heroicons Tailwind plugin that is not installed.
- Deleted a stray 0-byte root `package.json` (git-excluded, invalid JSON) that
  broke Vitest's config load.
- The working tree contains stray, git-ignored artifacts not committed by any
  phase (`.env*`, root `node_modules`, `yarn.lock`, `pnpm-lock.yaml`,
  `bunfig.toml`, `.npmrc`, `.yarnrc`, `erl_crash.dump`). They are local-only;
  the user may want to clean them. No dotenv file is committed or loaded.

## Phase 4 notes

- Expert installs cleanly from the `github:` backend on aarch64 (asset
  `expert_linux_arm64`); no `mise.toml` asset-pattern change was needed.
- `MIX_ENV=prod mix deps.tree` prints the whole dependency graph (dev-only
  `phoenix_live_reload` appears too), so it cannot prove Tidewave's absence.
  Absence in prod rests on `only: :dev` plus the `Code.ensure_loaded?` guard.
- MCP client initialization and the `/tidewave/mcp` HTTP smoke check need a
  running server + DB; reported as incomplete verification, not claimed.

## State at handoff

- `main` is at the merged Phase-0-config state (PR #1, `hh/phoenix_-m2m`).
- Phoenix 1.8.17 app generated in the working tree (`phoenix_starter` /
  `PhoenixStarter`, Postgres, `--no-esbuild --no-tailwind`); `mix compile` clean.
- Phase 0 in progress: toolchain pins, modular justfile, ignore rules.

## Phase status

| Phase | Ticket | Status | PR |
| --- | --- | --- | --- |
| 0 bootstrap+tooling | phoenix_-b6n.1 | done | #2 |
| 1 Postgres 18 | phoenix_-b6n.2 | done | #3 |
| 2 Vite/live_react SSR | phoenix_-b6n.3 | done | #4 |
| 3 Tailwind/shadcn/Counter | phoenix_-b6n.4 | done | #5 |
| 4 Tidewave/Expert | phoenix_-b6n.5 | done | #6 |
| 5 Credo/custom checks | phoenix_-b6n.6 | pending | — |
| 6 LiveView tests/browser | phoenix_-b6n.7 | pending | — |
| 7 lean AGENTS.md | phoenix_-b6n.8 | pending | — |
| 8 release image | phoenix_-b6n.9 | pending | — |
| 9 workflows/README/final | phoenix_-b6n.10 | pending | — |

Update this table as each PR opens. Merge order = phase order.
