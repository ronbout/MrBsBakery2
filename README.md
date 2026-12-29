# Mr. B's Bakery - Development

**0.1.0 — First Playable Bakery** is under review. Start Play with one client. The bakery resets each session.

Walk up to a station and use its action button, E or controller X. Recipes (R) sets the next batch. Pantry (I) shows current quantities. Kitchen (K) lists trays and display quantities. Market (M) dims packs you cannot afford. Use the sign and register with empty hands. Serve waiting customers before closing. See [verification](Tests/README.md).

Move or rotate whole models under `SprinkleBakery/Stations/DisplayCases` in Edit mode. Play discovers each uniquely named case and uses its `DisplayBase` attachments for interaction and merchandise. Duplicate and rename a case to add another 12 spaces.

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
