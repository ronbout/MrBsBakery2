# Mr. B's Bakery — verification and release gates

[Operating guide](../AGENTS.md) · [Game plan](GAME_PLAN.md) · [Architecture](ARCHITECTURE.md) · [Status](../README.md)

**Planning status.** These are required checks and proposed fixtures, not implemented tests or reports of success. Version 0.0.0 has a [historical physical audit](BASELINE_INVENTORY.md). No new software milestone has begun. Read [milestone gates](#milestone-gates) for the minimum scope at each version and [commercial readiness](#commercial-readiness) for release evidence.

## Environments and isolation

| Code | Run here | Evidence and limits |
| --- | --- | --- |
| S | Local source tooling | Strict analysis, lint, formatting, dependencies and intentional negative controls. No runtime proof. |
| H | Independent Luau execution | Pure catalog, rules, scenarios, fake time, serialized fixtures, failures and deterministic results. No Studio, camera, navigation or live services. |
| I | Development Studio | Instance types, startup, engine services, model contracts, server and client interaction, respawn and presentation. Memory profiles by default. |
| E | Studio emulator | Small and large layouts, aspect ratios, touch affordances, controller focus and prompt changes. Cannot certify hardware or checkout. |
| P | Explicitly isolated published test environment | Profile locking, actual service behavior, product mappings, platform ownership, analytics and reconnects. No accidental live data. |
| D | Physical devices and fresh players | Windows, macOS, phones and tablets. Verify real gestures, focus, camera, performance, enjoyment and clarity. |

Before a persistent test, positively verify the approved test experience and universe, test storage namespace, test identity and explicit opt-in. Another place within a production universe alone is insufficient isolation. Refuse an uncertain target. Never fall back to production or reset real progress. Use isolated accounts and authorized purchase procedures. No paid transaction, external settings change or publication follows from this plan alone.

Keep the same authoritative domain in H and I. Pass a controlled clock, stable IDs, seeded choices, movement duration or result and replaceable storage at the boundary. Prove a standalone loading convention with the same source at 0.0.1. Evaluate existing tools before considering an external Luau runner. No paid service or new dependency is presumed.

Use development-only fixtures to select editions and starts, grant funds, unlock content, install new equipment without grinding, simulate shortages, generate orders, adjust arrivals or timers, inspect jobs and allocations, and reset temporary profiles. Use ordinary commands where practical. Mark deliberate fault injection. Exclude development privileges from production on the server. Hiding UI is insufficient. Add only the helpers that serve current tests.

## Verification discipline

- Record test ID, version or revision, environment, inputs, expected and observed result, failure reproduction and unverified gaps. Use pass, fail, blocked or not run. A blocked required gate is not a pass.
- Run relevant S and H cases on each affected change. Before milestone acceptance rerun prior applicable cases, then add I, E, P and D evidence as indicated. Keep a fixture for each defect. Retain IDs when rewriting a test. Add a new ID if the promise changes materially.
- Compare authoritative state before and after rejected commands. Check resource quantities, costs, ownership, allocations, balances and committed revision. A UI animation is not proof of a transition.
- Start with standard and one minimal override. Grow Standard, Valentine's and deliberately different Easter fixtures as the corresponding functionality arrives. Reuse returning-owner fixtures across editions. A full second seasonal catalog is unnecessary.
- Every player-facing increment requires desktop and small-phone checks. Record the smallest tested viewport and actual device evidence. Repeat after interaction, camera or layout changes.

## Engineering and content cases

| ID | Environment | Procedure and oracle |
| --- | --- | --- |
| ENG-01 | S, I | Verify Git root, correct target and intended roots. Inspect both sides of authorized sync, startup instance classes and one startup per context. Confirm no unrelated or physical changes. |
| ENG-02 | S | Record actual tools, versions and commands. Verify a valid typed reference, then a missing named member and wrong reference category. Show diagnostics, fix the negative specimen and rerun. Do not rely on string aliases to catch category mistakes. |
| ENG-03 | S, H | Exercise formatter check, lint and strict analysis separately. Demonstrate an intentionally failing assertion reaches the runner's failure result and a restored valid case passes. No failing specimen in normal startup. |
| CAT-01 | H | Duplicate ID, invalid map key, missing definition, wrong category and missing handler each fail with path, relationship and reason. Changing a display name preserves identity. |
| CAT-02 | H | Reject nonpositive amounts, fractional counts, incompatible dimensions, invalid parameters, missing output, cycles including nested recipes, and consumers claiming more than yield. |
| CAT-03 | H | Resolve the same start logic with oven and fryer-only setups. No oven instance, lookup or wait required. Reject no reachable first sale. Add an ingredient, offer, appliance variant and recipe using existing handlers by data alone. |
| CAT-04 | H | Check effective overlay precedence, demand changes, explicit empty override and missing seasonal dependencies. A valid base with an invalid override fails. Initial grants occur only once. |
| CAT-05 | H | Validate scaled quantities, nondivisible eggs, constrained containers, repeated batches, required dimensions, incompatible shared chamber settings, upgrade compatibility and impossible order variants. |

## Headless simulation and accounting

**SIM-01 · Minimum demonstration, H** — Use a controlled temporary start, one shop and one usable slot. The following numbers describe an illustrative fixture, not game balance. Start with 10 coins and 500 g flour. Supply all other declared inputs explicitly. Plan a six-unit batch using 180 g flour. Planning leaves state unchanged. Reserve 180 g, leaving 500 g on hand and 320 g available. At preparation commitment, consume once and close that claim, leaving 320 g on hand. Start timed processing, reject a second user of the slot, advance to just before completion and then exactly to completion. Expect zero finished units before and six after. Sell two at 5 coins each. Expect four left, 10 revenue and a balance of 20 with no other financial entries. Replay consumption, completion and sale requests. No quantity or payment changes. Check duplicate completion after the entire lot has been sold too.

| ID | Environment | Procedure and oracle |
| --- | --- | --- |
| SIM-02 | H | Try unavailable milk, stale interaction, unsupported temperature, uninstalled appliance, missing tool and competing claims on the last flour. Reject atomically with no partial claims. Reject intentionally corrupt negative or over-allocated state. |
| SIM-03 | H | Manufacture 500 g frosting. Use 120 g for cupcakes, 80 g for cookies and 150 g for cake. Preserve 150 g and conserve allocated cost including integer rounding. Distinguish private batter from shared stock. |
| SIM-04 | H | With 80 g free against 200 g required and 150 g yield, use existing stock first. Before completion the 120 g dependency cannot be sold or reserved as stock. After production protect 120 g and leave 30 g surplus. Assemble only after mandatory branches. |
| SIM-05 | H | Of 600 g flour, reserve 300 g for display work. A 400 g custom job is short. Postpone with explicit permission, reassign 400 g and report 100 g short on resuming the earlier job. Preserve an unrelated occupied oven. Revoke stale task claims. |
| SIM-06 | H | Pause at permitted checkpoints, finish irreversible work safely, cancel and recover eligible components once. No consumed inputs return. Retry an obsolete attempt and verify no second output. |
| SIM-07 | H, I | Decorate one of twelve units. Show one changed and eleven plain. Repeat charges materials for eleven, preserves unit count and visual match. Reject unsupported elements, excessive payload, insufficient stock and duplicate requests without extra consumption. |
| SIM-08 | H | Preserve supplier, quality and costs for two lots of strawberries. Consume compatible portions across lots. Reject incompatible quality. Confirm transfer and splitting preserve location, origin and costs. |
| SIM-09 | H, I | Reserve two display items for an order. Prevent a walk-in from taking them. Fulfill from partial stock plus fresh work. Preserve agreed price. Release on expiry. Failed checkout changes no stock or money. |
| ECO-01 | H, I | For every supported start and effective edition set zero money, no paid ingredients and no finished goods. Store rearrangeable equipment. From normal commands obtain free inputs, reach working capacity, prepare, finish, find a buyer and collect positive net income. Repeat until an ordinary purchase is possible. Try inaccessible display capacity separately. Mutate away essential capability or buyer and verify validation fails. No grants, special debug buyer or Robux in the recovery run. |

## Time, persistence and compatibility

| ID | Environment | Procedure and oracle |
| --- | --- | --- |
| CLK-01 | H, I | Clock advances while closed. Manual default sends one opening reminder. Sign changes actual status. Automatic opening respects early closure. Normal closing stops arrivals, resolves current service and leaves preparation possible. Expire the daily override at the defined boundary. |
| CLK-02 | H | Compare normal elapsed advancement with a jump over equivalent supported unattended events. At the deadline, valid fulfillment wins over expiry. Product completion alone does not deliver. Cancelled events do nothing. Process due events created during the jump exactly once, including at target. |
| CLK-03 | H, I | Block unsafe activity, checkout and invalid targets. Cancel preview with no mutation. Change an order after preview and require fresh consent when consequences change. Stop a non-progressing event loop safely. Duplicate confirmation cannot skip a second day. |
| CLK-04 | H, P | Interrupt before and after the overnight commit. Restore a complete saved boundary, never mixed state. Preserve due work and no offline growth. Bakery time cannot switch edition. |
| SAV-01 | H, P | Save 18 seconds into a 45-second bake at fixed test rate. Restore 27 seconds of processing, one bound slot and no new ingredient charge. Finish once. Restore private components, accepted orders, selected appearances and interactive checkpoints. |
| SAV-02 | H, P | Inject read failure, stale lock, delayed write, out-of-order completion and disconnect. No replacement default, older overwrite or half sale. Rejoin rapidly and confirm one safe writer. Distinguish unsaved play from successful snapshots. |
| SAV-03 | H | Migrate historical fixtures sequentially. Preserve 2027 acquisitions in 2028 and Valentine's ownership under Easter. Verify off-season supply purchase and production. No repeat starting grants. Removed location goes to safe storage after binding resolution. Unsupported work enters explicit recovery. |
| SAV-04 | H, P | Present newer unsupported profile and plan versions to an older reader. Block unsafe writes. Rehearse restoration with matching place, Git and asset revisions. Require forward repair if reader incompatible. Test compatible recipe revision changes without replay. |

## Commerce

**COM-01 · H** — Grant an achievement once. Verify meaningful ordinary recognition. Check already-owned and alternative acquisition routes, prior legitimate qualification after a changed threshold, invalid client claims and changed offer availability. An appearance selection cannot grant ownership.

**COM-02 · H, P** — Verify a real supported cosmetic flow in the approved published test context. Check product mapping, actual shown price, cancellation, pre-existing ownership, successful paid ownership, trials where applicable, reconnect and duplicate prompt results. Verify the ownership method actually available in the target build and distinguish purchased from temporary access. Never equate a successful prompt with a permanent right. Test service unavailable separately from confirmed loss of platform ownership.

**COM-03 · H, P** — Interrupt local saving after platform success. Reconcile the benefit exactly once on reconnect. Preserve rights during transient verification failure. Test legacy mapping or replacement when an offer retires. Verify the actual benefit can be equipped or installed.

**COM-04 · P, conditional** — Before any achievement-gated payment is offered, evaluate relevant in-game and external surfaces, listing status and whether checkout can precede server qualification. If safe delivery cannot be demonstrated, omit the offer or provide the approved, immediately useful benefit with clearly disclosed additional variants. Gated payment itself is not a release gate.

**COM-05 · Deferred, H and P** — If developer products are later authorized, replay the same receipt concurrently and out of order. Simulate a failed durable write and retry. No duplicate delivery or acknowledgement before a durable combined receipt and grant. No developer-product implementation is required for cosmetic passes.

## Engine, presentation and devices

| ID | Environment | Procedure and oracle |
| --- | --- | --- |
| WLD-01 | I | Validate asset IDs, revisions, pivots, dimensions, anchors, animations, navigation clearance and usable camera. Missing required slots identify exact contract failures. Optional cosmetic omissions degrade safely. Detect duplicate preview/installed models and embedded gameplay scripts. Replace an idle starting oven with a different compatible model and run the unchanged recipe. An incompatible replacement must give a specific reason. |
| WLD-02 | H, I | Transfer one compatible table from bakery through storage to home using test locations. Preserve its ID. Reject a commercial fryer there. Reject moves of bound equipment. Compare two logical route durations. No double travel charge or lost tray on blockage. |
| NPC-01 | H, I | Reuse one character as morning vendor and afternoon customer in fixtures. Preserve identity and reject concurrent incompatible activities. No full merchant simulation needed. |
| UX-01 | I, E, D | Complete one-trip gathering and optional direct selection. Compare equivalent material changes. Verify preparation, decoration, stocking, sign, Market, camera exit, order and morning confirmation at small sizes. No obscured targets or hover-only or keyboard-only path. |
| UX-02 | I, E, D | Switch active input midway through decorating. Update prompts and focus, retain interaction and completed units, discard only transient gesture. Verify keyboard, touch, pointer and controller navigation, including menus and cancellation. |
| UX-03 | H, I, D | A first shortage explains the Market. Repeated competence reduces prompts. Independent resolution clears the hint. Delegated fixture suppresses routine guidance and escalates blocked work. Requested help remains available. |
| UX-04 | I, P, D | Confirm rejection of unauthorized commands, visibility of correct inventory and absence of production debug grants. Repeat customer cycles, reconnect and inspect frame pacing, memory, accumulating models, abandoned tasks, allocations and camera recovery. Record device and observed limits. |

### Round 4 traceability

| Scenario | Primary cases |
| --- | --- |
| A · first morning | SIM-01, CLK-01, UX-01 |
| B · partial intermediate | SIM-03, SIM-04 |
| C · competing plans | SIM-02, SIM-05 |
| D · authorized override | SIM-05, SIM-06 |
| E · compatible replacement | CAT-03, CAT-05, WLD-01, WLD-02 |
| F · decorate and repeat | SIM-07, UX-02 |
| G · display sale | SIM-01, SIM-09 |
| H · economic recovery | ECO-01 |
| I · overnight consequences | CLK-01 through CLK-04 |
| J · changing NPC role | NPC-01 |
| K · qualify and purchase | COM-01, COM-02, conditional COM-04 |
| L · transaction interruption | COM-03, deferred COM-05 |
| M · loading after release change | SAV-01 through SAV-04 |
| N · move an owned object | WLD-02 |
| O · change input | UX-02 |

## Milestone gates

Dependencies follow the previous accepted gate. Each row specifies the purpose, included work, explicit exclusions, evidence and demonstration. Run cases for the applicable scope and environment at each step. Later parts of a case remain pending until their feature exists. Compatibility fixtures do not mandate a live home interior, employee AI or physical vendor.

### 0.0.0 — Physical Baseline

Historical starting point with no software prerequisite. Preserve the privately prepared physical environment and removed legacy gameplay. No new synchronization or implementation. The baseline inventory supplies recorded structural counts and exceptions. No automated gameplay suite is claimed. Refer to the existing inventory and backup for manual comparison.

### 0.0.1 — Engineering Foundation

Requires 0.0.0 and separate engineering authorization. Prove project identity, controlled three-root sync, strict Luau, minimal startup, lint, formatting, analysis and independent test execution. Exclude gameplay, catalogs and persistence.

- **Automated** — ENG-02 and ENG-03, including representative valid and intentionally invalid type cases and a detected test failure.
- **Manual demonstration** — ENG-01. Show the commands, startup contexts, correct sync direction and untouched preferences and world.

### 0.0.2 — Typed Catalog and Configuration

Requires 0.0.1. Resolve named references, cross-catalog items, recipes, capabilities, equipment specifications and starting grants in standard and one minimal seasonal override. Exclude full holiday catalogs, runtime production and physical binding.

- **Automated** — CAT-01 through CAT-04 for authored definitions, structural feasibility and override integrity without Workspace.
- **Manual demonstration** — Inspect useful autocomplete and errors. Change the starting equipment to a fryer with compatible recipes using data alone. No application startup edit.

### 0.0.3 — Inventory and Headless Production

Requires 0.0.2. Run the real domain with temporary inventory, recipe resolution, preparation, allocation, timed processing, capacity, controlled time, output, partial sale and recovery. Exclude a player, NPC movement, physical kitchen, UI and production persistence.

- **Automated** — SIM-01, SIM-02, ECO-01 in H and reference regressions. Demonstrate checks reject incorrect remaining quantities, revenue, negative inventory, over-allocation, invalid appliances and duplicate consumption, output and sales.
- **Manual demonstration** — Trace before and after inventory, occupied slot, time and currency through one repeatable run. Review that no parallel test-only economy exists.

### 0.1.0 — First Playable Bakery

Requires 0.0.3 and a minimal physical contract. Bind one recipe, gathering, station, display, clock, sign, customer, sale, income and replenishment. Exclude broad content, employee logic and paid commerce.

- **Automated** — Rerun the headless loop and basic WLD-01, CLK-01 and command validation as applicable.
- **Manual demonstration** — UX-01 on desktop and small phone. Prepare, cook, display, open, observe payment, replenish and repeat. Begin uncoached player observation now.

### 0.2.0 — Cooking Experience and Composable Production

Requires 0.1.0. Prove enjoyable preparation, decoration, independent branches, manufactured components, partial stock, equipment limits and postponement. Exclude general staff AI, burning and advanced realism.

- **Automated** — CAT-05, SIM-03 through SIM-08 and supported interaction validation.
- **Manual demonstration** — Complete two products sharing frosting. Interrupt and resume safely. Verify UX-01 and UX-02, accurate individual results and the repeat cost.

### 0.3.0 — Persistence and Daily Business

Requires 0.2.0. Introduce isolated profile integration, checkpoints, accepted commitments, opening rules, safe morning advancement and simple daily reporting. Exclude routine offline simulation, payroll and spoilage.

- **Automated** — CLK-01 through CLK-04, SAV-01 through SAV-04 and SIM-09 fixtures. Compare restored snapshots and indexes.
- **Manual demonstration** — Authorized isolated reconnect during baking and partial decoration. Close early, preview obligations, cancel once, then advance safely. Verify actual saved progress.

### 0.4.0 — Progression and Community

Requires 0.3.0. Integrate custom requests, earned recognition, improvements, returning characters, home exterior, guidance and basic analytics. Exclude full housing, neighborhood simulation and employee management.

- **Automated** — COM-01, NPC-01, WLD-02, UX-03, SIM-09 and seasonal profile regressions. Use fixtures for deferred behavior.
- **Manual demonstration** — Complete a custom request, obtain and place a decoration, return to it, recognize a repeat visitor and find the identified home. Verify early-edition communication and analytics flow.

### 0.5.0 — Commercial Integration

Requires 0.4.0 and an authorized isolated commercial target. Prove permanent cosmetic delivery. Exclude developer products and any requirement to introduce gated payments.

- **Automated** — COM-01 through COM-03 fixture coverage, including failure injection.
- **Manual demonstration** — Published COM-02 and COM-03, plus COM-04 only if pursued. Confirm advertised value, restoration and free progression.

### 0.9.0 — Commercial Readiness Candidate

Requires 0.5.0. Evaluate the selected polished edition without new speculative systems.

- **Automated** — Full applicable regression set, cross-edition fixtures, model checks and profile compatibility. Record exclusions for optional cases explicitly.
- **Manual demonstration** — Apply the commercial gate below. Review A–O coverage, player evidence, supported devices, recovery rehearsals and coordinated release record.

### 1.0.0 — Commercial Release

Requires accepted 0.9.0 and explicit release authorization. Freeze the approved candidate except verified fixes. Exclude new feature work.

- **Automated** — Rerun affected regressions plus critical startup, economic, persistence, commerce and compatibility checks on the exact release revision.
- **Manual demonstration** — Confirm matching Git, place and backup records, publication authorization and recovery procedure. After authorized publication verify safe new and returning sessions, catalog, sales, analytics and errors without destructive live tests.

## Commercial readiness

Use [product objectives](GAME_PLAN.md#release-decision) for the January 25, 2027 decision. February 1 is a development target. Record a release, reduce-scope or defer decision with evidence and owners for remaining risks.

- Require a complete positive-income loop, no known reproducible significant loss, duplication or undelivered paid benefit, isolated recovery evidence, successful commercial verification and no blocked required gate. Verify ordinary progression without Robux.
- Observe fresh players without coaching. Record first meaningful action, first sale, shortages resolved, voluntary second batch, perceived repetition, request comprehension and purchases chosen. Investigate recurring confusion before sign-off. Evaluate visual transformations, readability, character recognition, art cohesion, home access and early-edition language.
- Record Windows, macOS, small phone and tablet results with devices, layouts, latency observations, frame pacing and growth across repeated business cycles. No essential interaction may be unreachable. Require controller design checks now and separate actual console acceptance before console availability. VR remains deferred.
- Verify analytics distinguish first preparation, completion, display, opening, first sale, reinvestment, voluntary repeat production, recovery, orders, return and restoration failures. Count legitimate alternate action orders. Use bounded categories. Analytics failure cannot block gameplay.
- Compare feedback and continued voluntary play with current market research. Record commercial appeal, differentiation, stability, progression and retention evidence. Revisit seasonal investment after observing return behavior beyond initial curiosity. No unsupported industry benchmark determines release.
