# Mr. B's Bakery - Development

Version 0.0.1 — Engineering Foundation approved

The development copy retains provisional art and world geometry. **0.0.3 — Inventory and Headless Production** is implemented for review using the typed catalog. Run `.cache/luau/luau.exe Tests/Demo.luau` for the [business cycle](Tests/README.md#inventory-and-headless-production).

## Start here

- [Agent guide](AGENTS.md) — project identity, authorized workflow and change reporting.
- Git maintains source history and Roblox Studio maintains experience history. Ron includes the relevant place version and useful context in Git commit messages.
- [Foundation checks](Tests/README.md) — toolchain, suite, controls and Studio verification.
- [Game plan](Architecture/GAME_PLAN.md) — product commitments, provisional scope and release decision.
- [Architecture](Architecture/ARCHITECTURE.md) — domain contracts, authority, recovery and integration.
- [Test plan](Architecture/TEST_PLAN.md) — planned scenarios, milestone gates and commercial evidence.

See the [baseline inventory](Architecture/BASELINE_INVENTORY.md) for the Edit-mode audit and exceptions.

| Directory | Purpose |
| --- | --- |
| ScriptSync | Shared source and server and client entry points |
| Tests | Independent Luau cases and type fixtures |
| Tools | Shared development utilities |
| References | Reference material |
| Screenshots | Local captures, ignored |
| Architecture | Historical inventory and authoritative specifications |
| PlaceBackups | Optional local backups for exceptionally significant milestones, ignored |

Git omits empty directories. Recreate any missing directories from this list after cloning. The Studio place is separate from this repository.
