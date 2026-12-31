# Changelog

## In development — Cooking Experience (0.2.0)

- Adopted **Mr. B's Magical Bakery** as the working title and established culinary magic as part of the [creative direction](Architecture/GAME_PLAN.md#creative-direction). The Roblox experience name is unchanged.

- Added a hinged, illuminated refrigerator and continuous gathering across dry and chilled shelves.

- Separated the Studio test start from the zero-coin opening. Added milk and brioche buns for testing.

- Added hands-on pantry gathering with ingredient bags, shelf quantities and a woven basket.

- Restored automatic oven close-ups, hinged loading and retrieval, visible rising and browning, and optional Watch Bake and Step Away controls.

- Expanded the kitchen to 36 studs deep, moved preparation to the central island and fitted arched windows, timber beams, tiled floors and perimeter cabinets.

- Added close-up preparation for buns and sweet buns, with individually poured ingredients, stirring, shaping and tray placement. Players can leave the board and resume.

## Unreleased — First Playable Bakery (0.1.0 target)

- Connected three movable display cases to individual stock, labels and Kitchen counts. Each case holds 12 products.
- Disabled unaffordable purchases and unavailable station actions. The register and sign require free hands. Finished trays can stay in the oven until there is room.
- Replaced automatic routing with local station actions. Mix and shape dough, leave trays on the bench, and collect independently of recipe choice.
- Added ingredient commitments, a kitchen overview and a 12-product case. The physical sign controls customer arrivals. Removed the business clock and schedules.
- Replaced free Market dates and date bites with emergency pantry flour. Added regression tests for interrupted production, full displays and manual checkout. Customers wait for service and the sign stays open until they are served.

## Unreleased — Inventory and Headless Production (0.0.3 target)

- Fixed hand preparation blocking the oven or fryer. Each resource now finishes and becomes available independently.
- Added temporary stock, reservations, timed batches, partial sales and pack purchases with replay protection.
- Demonstrated oven and fryer starts, optional expansion and zero-cash recovery using the same [bakery operations](ScriptSync/BakeryServer/Bakery.luau).

## Unreleased — Typed Catalog and Configuration (0.0.2 target)

- Added direct typed definitions, equipment compatibility and one-time starting grants for oven and fryer-only configurations. Trusted content needs no startup catalog audit.
- Added selectable catalog tests and aggregate failure reporting.

## Version 0.0.1 — Engineering Foundation

- Added strict server and client entry points with one shared startup message function. Verified one startup per context in Studio Play.
- Added [repeatable checks](Tests/README.md) for formatting, lint, strict analysis, standalone tests and intentional failures. Verified bidirectional Script Sync for BakeryShared, BakeryServer and BakeryClient with matching disk folder names.
- Simplified versioning to use Git source history and Roblox Studio experience history.

## Documentation refinements — no software version change

- Defined first-cycle working capital, visible spending goals, after-hours choices and the long-term value of delegation.
- Added independent economy checks, atomic test guidance and optional reviewer separation. The completed baseline remains 0.0.0.

## Documentation update — no software version change

- Established the [operating guide](AGENTS.md), [game plan](Architecture/GAME_PLAN.md), [architecture](Architecture/ARCHITECTURE.md) and [test plan](Architecture/TEST_PLAN.md).
- The completed baseline remains 0.0.0. Engineering Foundation (0.0.1) has not started. No synchronization, software or place changes accompany this update.

## Version 0.0.0 — Physical Baseline

- Initialized the local workspace and Git repository without importing prior history.
- Removed prototype gameplay code, recipe and equipment configuration, version UI, customer emote binding and route markers from the development copy in Edit mode.
- Preserved the world, equipment, customer rig and animation assets. Documented the [inventory and verification](Architecture/BASELINE_INVENTORY.md).
- Left Script Sync disconnected and gameplay implementation pending approval.
