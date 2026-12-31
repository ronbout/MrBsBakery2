# Mr. B's Magical Bakery — Development

**Working title.** A neighborhood bakery where players bake by hand, run the business and discover culinary magic. See the [creative direction](Architecture/GAME_PLAN.md#creative-direction). The Roblox development experience remains `Mr. B's Bakery - Development`.

**0.2.0 — Cooking Experience** is in development. Start Play with one client. The bakery resets each session.

In [Content.luau](ScriptSync/BakeryServer/Content.luau), `Testing = true` starts Studio playtests with 50 coins, four stocked ingredients and four oven recipes. Set it to `false` before Play to test the normal start. Live servers ignore this switch.

Choose a recipe and approach the pantry. Tap the highlighted ingredients in any order on each shelf. The basket moves to the refrigerator only when needed. Back cancels the entire trip without using ingredients. Check both locations under Stock. To return a full basket, revisit the pantry.

To inspect the refrigerator without gathering, tap the upper door. Tap again or walk away to close it.

At Prep, tap the measured ingredients, stir or hold the spoon, then round each portion and drag it to the tray. You can also tap a portion and then a tray spot. Back leaves the batch on the board after the first pour.

Use the oven-facing side of the island for Prep. The three tray mats are on the back counter to the right of the oven. Keep the island's `PrepBoard`, pantry's `PantryPoint`, oven's `Tray` and counter's `Bench 1`–`Bench 3` with their stations when moving them.

Load a prepared tray at the upper oven. Choose Watch Bake for a close-up or keep working. Step Away leaves the timer running. Collect the finished tray at the oven.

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
