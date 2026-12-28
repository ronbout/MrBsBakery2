# Mr. B's Bakery — architecture

[Operating guide](../AGENTS.md) · [Product decisions](GAME_PLAN.md) · [Verification and milestones](TEST_PLAN.md)

This specification governs the single-player rewrite. Requirements describe intended behavior. No gameplay implementation is implied. Examples are **conceptual, non-executable contract sketches**. Earlier Luau examples have not been independently type-checked. Verify representative contracts and negative cases at 0.0.1 before relying on them. Implementation types will own exact field syntax. Preserve these meanings, authority boundaries and invariants.

**Navigation** · [Authority](#authority-map) · [Composition](#source-layout) · [Catalog](#identity-and-content) · [Production](#production-planning) · [Allocations](#allocation-and-execution) · [Clock](#clock-and-business) · [World](#world-and-interaction) · [Persistence](#persistence-and-recovery) · [Commerce](#commerce-boundary)

## Design and vocabulary

One game session represents one player's world, including their bakery. No shared plots, multiplayer ownership, collaborative production or speculative cross-player framework. The server decides economic and gameplay facts. Models, client views and animations represent committed results. The same rules must run in a headless scenario.

| Term | Meaning |
| --- | --- |
| Definition and reference | Immutable authored specification and a category-checked key resolving to it. |
| Instance | A particular owned object, lot, character activity, order or job with its own identity. |
| Durable fact | A value needed for correct continuation after a successful save. |
| Runtime fact | Session-only state such as a gesture or pending navigation request. |
| Derived value | Reconstructible result such as remaining free stock, slot occupancy or a shopping list. |
| Projection | A client-safe view of relevant facts, including guidance targets and failure reasons. |
| Plan, job and operation | Resolved requirements, an individual execution and one dependency-bound step. |
| Batch and lot | A production occurrence and a quantity of interchangeable units. A batch can create several lots. |
| Allocation | The single record of a claim against existing resources. A planned output is a dependency until produced. |

## Authority map

Each row names a responsibility. Small modules can serve several related responsibilities. Readers use queries and committed outcomes. Only the named owner writes the fact. A coordinator validates changes spanning several owners and commits them as one transition.

| Fact | Authority and requests | Durable or rebuilt |
| --- | --- | --- |
| Definition identity, effective configuration | Registry and resolver at startup | Reload published catalog and edition |
| Currency, costs paid, financial entries | Finance on approved sales, purchases and grants | Balance and necessary records persist |
| Achievements, statistics, unlock eligibility | Progression evaluates committed outcomes | Earned facts persist, current eligibility derived |
| Rights, possession identity and acquisition history | Ownership accepts authorized grants, reconciles platform evidence | Persist records, recheck platform rights |
| Equipped, stored or installed selection | Assignment owner validates player commands | Persist one assignment, derive occupancy |
| Equipment improvements | Equipment accepts compatible paid or earned upgrade | Persist upgrade IDs, derive effective capabilities |
| General stock, quantities, location, variant and cost | Inventory accepts supply, transfer, production and sale changes | Persist lots, derive display and available quantities |
| Job plan, private intermediates and checkpoints | Production accepts start, participation, priority and cancellation requests | Persist active work and required history |
| Stock claims, equipment bindings, order allocations | Allocation owner accepts validated coordinator changes | Persist meaningful claims once, rebuild indexes |
| Task participation and transport | Work coordinator validates actor, qualifications and access | Rebuild temporary tasks, preserve material custody or safe checkpoint |
| Character facts, role availability and visits | Community selects compatible activities | Persist meaningful history, recreate ordinary visits |
| Employment and delegated responsibilities | Employment validates future hiring and assignments | Persist hired state and policies when introduced |
| Hours, daily override and actual status | Business accepts sign, menu and scheduled transitions | Persist settings and relevant current state |
| Calendar and scheduled effects | Clock advances, owning domain applies each consequence | Persist instants and obligations, rebuild due queue |
| Order promise and fulfillment | Orders validate acceptance, allocations and sale | Persist accepted obligations, discard ordinary offers |
| Sale record | Commerce coordinates inventory, finance and order changes | Persist necessary identity and summaries |
| Player preferences and assistance history | Settings and guidance consume choices and demonstrated competence | Persist choices and meaningful completions |
| Presentation, camera, prompts and focus | Client renders server-approved selections and local drafts | Recreate, never use as economic authority |

A saved profile serializes the durable parts of this state. Do not maintain independently mutable profile and live copies. In particular, a selected recipe, installed appliance, display count or equipped hat must not acquire a second authority in a UI controller.

## Source layout

The intended Script Sync roots below are future mappings. Verify the two sides, file conventions and actual instance types in 0.0.1. No existing mapping is implied.

| Repository path | Studio destination | Responsibility |
| --- | --- | --- |
| `ScriptSync/Shared` | `ReplicatedStorage/BakeryShared` | Pure shared contracts, protocol, unit and display helpers |
| `ScriptSync/Server` | `ServerScriptService/BakeryServer` | Server bootstrap, references, content, configuration, catalog, domain, application, validation and adapters |
| `ScriptSync/Client` | `StarterPlayer/StarterPlayerScripts/BakeryClient` | Client bootstrap, logical actions, controllers, views and presentation |

Use `ServerBootstrap.server.luau`, `ClientBootstrap.local.luau` and ordinary `.luau` ModuleScripts after verifying [Script Sync conventions](https://create.roblox.com/docs/scripting/sync). Keep tests in `Tests` outside commercial roots. Use `Tools` only for justified project tooling. Keep model templates in server storage, live representations and anchors in the world, UI instances in the appropriate UI containers. Scripts and folders sync separately from models, attributes and tags. Coordinate the place and Git revisions.

### Dependencies and readiness

`Bootstrap → application coordinators → domain rules → pure contracts and read-only catalog queries`

`Bootstrap → Roblox adapters → integration contracts`

`Reference declarations → authored definitions → registration → resolution → effective validation` describes data flow. Definitions import named references. They never require each other to resolve reciprocal relationships. No domain module imports a bootstrap, controller, world service or persistence implementation. Supply time, movement, storage, randomness and IDs through small explicit arguments. No dependency framework required.

1. Select the authorized environment and compose the necessary adapters. Use memory by default in Studio.
2. Load declarations, base, supported seasons and legacy content. Reject duplicates before building maps. Resolve and validate, select the server edition, apply allowed overlays, then validate the effective catalog and starting paths.
3. In physical mode validate required bindings and assets. In headless mode validate logical contracts without waiting for models.
4. Establish safe profile access. Distinguish confirmed new player from failure. Validate, migrate and restore. Apply configured starting grants once only for a new profile.
5. Rebuild indexes, due events and tasks. Reconcile rights, bind presentations and send the initial projection. Unlock gameplay only when authoritative state is safe. Degrade unavailable optional features independently.

Use the same composition boundary incrementally. Omit adapters for features outside the milestone. 0.0.2 resolves content without a world. 0.0.3 runs production and a sale without a player, navigation or production persistence. Connect the proven domain at 0.1.0.

### Public verification boundary

Expose the same commands, outcomes and read-only queries in headless and live composition. A reviewer should be able to establish starting conditions, advance controlled time and observe stock, claims, capabilities, order and balance changes without inspecting private indexes. Keep expected results independent of implementation algorithms. The verification boundary grants no privileged client access.

## Identity and content

Use small, statically shaped named reference catalogs for authoring. Keep autocomplete and missing-member checks by preserving named fields. A declaration supplies the sole stable namespaced ID. Its definition uses that reference, never an independently repeated ID. Runtime IDs are serialized strings. Luau string aliases document intent but do not prevent swapping IDs. Use discriminated relationships and checked resolution at boundaries. Do not compare reconstructed table references by object identity.

| Conceptual contract | Example |
| --- | --- |
| Named item reference | `Items.Flour → (Item, item.flour)` |
| Item definition | `Ref = Items.Flour · unit = Gram · increment = 1 · portion = 30` |
| Capability reference | `Capabilities.Bake → (Capability, capability.bake)` |
| Recipe requirement | `Mix consumes 30 g of Items.Flour. Heat requires Capabilities.Bake at 180 °C.` |
| Runtime relationship | `EquipmentSlot(possessionId = oven-7, slotId = chamber-1)` |
| Separate instance | `InventoryLot(lotId = lot-42, itemId = item.flour, quantity = 500)` |

Check every key and reference, including maps, options, overlays, local operation/output pairs, handler keys, roles, placements and asset targets. Validate quantity dimensions, operation parameters and cross-definition compatibility. Reject missing handlers, duplicate or dangling declarations and unreachable required content. Report a stable diagnostic category, configuration, definition path, offending reference, expected relationship and actual reason. Never silently discard bad references.

### Configurations and editions

- Keep all still-supported definitions registered. A season is recurring, an edition is a specific release, a collection groups merchandise. Returning classics keep identity. Unique annual merchandise retains its own definition or appearance ID and acquisition record.
- Resolve base defaults, then season, then edition using explicit permitted operations such as replacing a default, changing a featured list or multiplying demand. Avoid a generic recursive merge. Keep structural environment constraints intact. In customizable spaces player selection, including explicit empty, wins over defaults. Existing possessions retain selected appearances or compatible definition defaults.
- Separately query existence, initial offer, ownership, supply access, use now, demand and automatic appearance. Switching edition changes offers, appearance, packaging, clothing, customer weights and approved rules. It does not revoke rights or change installed appliance capabilities.
- Select the global edition at initialization. Real calendar availability and simulation day are independent. New starting configurations do not reissue grants to existing players.
- Unlock a seasonal recipe together with permanent access to replenishment of its mandatory exclusive ingredients. Ensure compatible tools or a continuing supply route for exclusive capabilities. Validate legacy owners under later configurations. Unavailable initial purchase and eligible replenishment can coexist.
- Prove standard and one minimal override first. Grow representative Standard, Valentine's and Easter regression configurations without requiring full seasonal catalogs.

## Items, possessions and commerce facts

One item definition can participate as an ingredient, manufactured component or finished good. Its uses follow from actual inputs, outputs and supported characteristics. Store integer base quantities with declared increments for mass, volume or count. Use defined precision for fractions. Cross-dimensional conversion requires ingredient-specific information. Portions and instructions are presentation.

A supply offer defines merchant, eligibility, pack size, price, availability and resulting lot characteristics. Distinguish permanent supply access from finite stock and unlimited supply. Unlimited inputs use explicit supply rules without fictional large quantities. Several offers may produce the same strawberries at different cost and quality. Market access need not spawn a merchant.

**Lot contract** — ID, item ID, quantity, one logical location, acquisition source, remaining cost, optional quality, time, variant, decoration and bounded provenance. Job-private lots use the same accounting with a job owner and local output origin. One lot has exactly one authoritative owner and location, including transit. Handoff removes the previous ownership atomically. A display is a capacity-limited logical location. Moving stock does not manufacture or sell it.

Split or merge only compatible quantities, preserving allocations, history, cost and distinctions that affect gameplay. Allocate integer costs deterministically, assigning the residual on final consumption. Preserve producing batch/output identity through splits and avoid merging across origins when history would be lost. Summarize relevant sources, such as strawberries from a particular merchant, without retaining unlimited ancestry. A bounded hint cannot prove exclusive origin.

**Possession contract** — individual ID, possession definition ID, acquisition method and actual UTC date, applicable edition, offer or transaction, optional selected appearance. An entitlement can confer continuing access without creating an individual object. One assignment per individual object is stored, installed at a location and placement slot with orientation, or equipped to an actor slot. A building, a location, an owned object and a placement are distinct. Check permitted location type, unlocked area, utilities, dimensions, orientation, clearance, vacancy and access before an atomic move. Protect active bindings. Removal moves to storage. Use stable anchors for predefined expansion areas. No free construction system required.

**Equipment chain** — possession → definition → optional equipment specification → capability provisions and capacity slots. Only instance improvements belong to mutable equipment state. Compute effective limits from registered upgrades. An appearance change preserves functionality. Distinguish batch capacity from simultaneous independent slots and shared settings. A second tray cannot demand conflicting temperatures in a common chamber. Match capability, parameter range, product dimensions, load unit, slot capacity, installation, actor access and current allocations. Return separate reasons for incompatible and temporarily busy. Commit processing parameters at start. Apply later upgrades to future work.

### Introductory working capital

Each supported effective start identifies an intended recipe and batch, starting stock and balance, ordinary sale conditions, a growth ingredient and candidate recipe, and a meaningful positive minimum surplus. Resolve these through actual definitions, available offers and quantities. Validate the opening route separately from the zero-cash recovery invariant. See [introductory acceptance](TEST_PLAN.md#introductory-economy).

- Count only realized ordinary receipts from the configured batch. Sum completed partial sales once. Unsold units have inventory value but contribute no cash. Exclude bonuses, gifts, promotions, premium access and exceptional demand.
- For each finite resource, compare the initial quantity with usable remaining stock after the batch. Restore the full consumed quantity, including mandatory consumables. Aggregate shared needs once. Use the least-cost **available whole-pack** combination covering each shortfall, respecting eligibility and purchase limits. Keep extra units in inventory. Do not price fractional packs or allow leftover free stock to substitute for replacement.
- Price the additional ingredient in accessible packs sufficient for the new route, counting actual supporting inventory after replenishment. Charge every required outlay once. Verify the original and additional route separately from the same resulting state through the normal planner and execution rules.
- **Incremental surplus = realized receipts − mandatory cycle cash expenses − actual replenishment spend − expansion spend.** It must meet the configured positive minimum. With no unrelated transactions, final balance equals starting balance plus that surplus. Neither opening cash nor the zero acquisition cost of free stock can make up a deficit. Check affordability as each payment falls due.
- Cash flow includes whole packs. Inventory retains unused value. Profit reporting separately recognizes costs attributable to units sold and applicable operating expenses. Never count an ingredient purchase twice as both cash expense and stock replacement in the surplus calculation.

### Catalog and feasibility

Expose a filtered server projection of visible opportunities with benefit, applicable price, affordability, shortfall (greater of zero and price minus spendable balance for ordinary currency), eligibility reasons, already-owned state and usability. Recompute after sales, purchases, stock changes and unlocks. Suppress deliberately hidden entries. Server commands recheck current terms, rights and funds even after a valid preview.

Discovery determines what the player knows. Permanent recipe access comes from the existing rights and progression rules. Ingredient possession is a quantity fact. Production feasibility also depends on free supporting quantities, legal variants, capacity and accessible compatible stations. Buying stock can change feasibility without conferring an entitlement. A preview of a feasible recipe or purchase never commits spending.

## Production planning

1. Select a known recipe, legal variants and requested quantity. Validate unlock, permitted batch multipliers, discrete increments, ratios, yields and effective limits. Split only as allowed by recipe, container and equipment. Reject impossible quantities with an explanation. Avoid arbitrary fractional scaling.
2. Expand selected optional operations and reusable components into scoped operation IDs. Derive required dependencies from explicit output references and genuine prerequisite edges. Suggested instructions and source order impose no extra dependencies. Keep independent branches runnable.
3. Use eligible free intermediate stock first when permitted. Resolve residual demand through approved manufacturing batches. Validate cycles across component recipes and the expanded graph. Check cumulative output use, mandatory inputs, selectable variants and viable resource combinations.
4. Produce a versioned plan containing recipe ID and revision, chosen variant, requested quantity, resolved operations, expected outputs, parameters, interruption rules and requirements. **Planning changes no inventory, currency, allocation or world state.** Revalidate stale plans at commitment.
5. Distinguish a stock need, an existing lot and a future output. A planned edge names producer operation, output key and quantity within the plan. It is neither a lot nor a stock reservation. On actual completion, create the output once and allocate committed quantities to dependent work before exposing free surplus.

**Example.** A cake needs 200 g frosting. With 80 g free and a 150 g manufacturing yield, plan 80 g from stock and 120 g from the named future output. Commit the 80 g only when starting. Produce 150 g once, protect the 120 g and leave 30 g eligible for general storage under the output policy. Assembly waits on cooled layers and filling. Frosting is needed at finishing, so it can be prepared independently.

Simple recipes may use linear authoring helpers compiled to the same graph. Methods reference validated handlers. A recipe requests capabilities rather than appliance names. A wait may require only elapsed time. A rolling operation may need a surface, tool and dough together. Adding content using existing handlers requires definitions, offers and appropriate assets. A genuinely new behavior requires a handler and tests. Derive shopping lists, instructions and compatible equipment from the resolved data.

### Worked dependency graph

The arrows mean “requires this output”. They do not require a particular appliance or actor. The quantities below extend the cake example. The two frosting branches converge only at finishing.

    Batter → Bake layers → Cool layers ─┐
    Prepare filling ───────────────────┴→ Assemble cake ─────┐
    Existing stock (80 g) ───────────────────────────────────┤
    Make frosting (150 g) ─┬→ Planned share (120 g) ─────────┴→ Frost cake → Finished cake
                           └→ Surplus (30 g) → General stock

| Conceptual record | Identity and relationship |
| --- | --- |
| Plan input | Job J7, finishing consumes 120 g from J7 / make-frosting / output-1. This edge has no lot ID. |
| Existing material claim | Allocation A1, owner J7 / finishing, target lot L8, 80 g reserved. |
| Completion | J7 / make-frosting / output-1 creates 150 g once. One valid split is private lot L9 of 120 g and general lot L10 of 30 g, both carrying the same batch origin. |
| New material claim | Allocation A2, owner J7 / finishing, target L9, 120 g reserved. A1 remains unchanged. |
| Consumption | Finishing consumes 80 g and 120 g, closes A1 and A2, and records that checkpoint. L10 remains available. Retrying completion cannot create another L10. |

If the player postpones before manufacturing, release eligible real claims and invalidate stale downstream assignments. Revalidate the stock choice on resume. A planned share cannot be transferred or refunded as a physical lot.

## Allocation and execution

**Single source of truth.** One allocation store owns every live claim. Each record identifies its ID, typed owner (job and operation, order and line, or task), typed target (lot quantity, equipment slot, surface, container or other real capacity), extent and phase. A reservation may be releasable. A binding protects executing work or held material until its release condition. State whether the claim survives a save. Index by owner or target as needed. Jobs, orders, UI and appliances must not maintain parallel allocation ledgers.

| Transition | Preconditions and effects |
| --- | --- |
| Plan → reserve | Recheck stock and access. Acquire requested claims together or leave unchanged. Missing stock can leave work planned. Reserve working capacity near actual use. |
| Gather → stage | Consolidate one trip for eligible requirements or allow direct selection. Transfer custody without consuming. If split, move the associated claim to the correct new lot. |
| Ready → execute | Confirm dependencies, actor, station, parameters and all simultaneous resources. Bind the slot. At the defined consumption checkpoint, reduce the lot and close or reduce its claim in the same commit. Record consumed value once. |
| Execute → complete | Validate attempt and outcome. Commit result, batch history, cost, stable outputs, downstream claims and applicable releases together. A tray holding food may remain bound until emptied. |
| Pause → resume | Stop new work. Respect immediate, checkpoint, finish-current or noninterruptible rules. Retain applicable claims. Recheck requirements before continuing. |
| Postpone or override | Show affected jobs and order promises. On explicit authorization atomically release or redirect only eligible claims. Revoke stale tasks. Recompute shortages. Never take consumed inputs or interrupt an unsafe binding. |
| Cancel | Release unused reservations, preserve eligible completed intermediates through explicit transfer and account for nonrecoverable work. No automatic reversal of legitimate consumption. |
| Release | Close the claim once at its actual terminal condition. Reevaluate waiting work and clear obsolete presentation. |

### Invariants

- For each finite lot, **0 ≤ sum of live quantity claims ≤ on hand**. Available equals on hand minus live claims. No negative quantities, orphan claims, conflicting exclusive bindings or capacity excess. A consumed amount cannot remain allocated.
- A planned quantity cannot supply multiple consumers beyond yield. Job-private material cannot be taken by another job without an authorized transfer. A display sale and an order cannot use the same units.
- Preserve material and cost across splits, transfers and cancellation according to declared inputs, yields and waste. No duplicate consumption, output, credit, payment or reward under retries.
- Use stable job, operation, attempt and output keys with terminal completion evidence. A retry cannot mint a new attempt to bypass completion. Selling the last unit does not erase completion evidence. Retain necessary batch origin and compact history safely.
- Prepare all affected changes before a short, non-yielding commit. No storage calls, navigation, animation waits or remote calls inside it. Avoid partial mutation on exceptions by staging coherent replacements. Reject validation failures unchanged. Publish results after success. Presentation and analytics failures cannot reverse a sale.

### Workflow and priorities

A job moves from planned to active, optionally pause-requested then paused and back to active, or into explicit recovery if incompatible. Completed and cancelled are terminal. An operation becomes ready from pending when dependencies exist. Claim, execute and checkpoint before completion. Failure or cancellation follows the operation policy. A blocked branch does not block other independent branches. Derive reasons per operation.

Player priority, accepted deadlines, assignment policy, waiting age and stable tie-breaks order eligible work. Aging mitigates starvation except deliberately postponed work. Permit safe player takeover by changing the actor claim at a checkpoint. Release temporary travel claims on failure. Never time out a container holding material or an occupied oven as a stale request.

**Orders and finance.** An offer can be declined or accepted. Persist the accepted lines, variants, quantities, quality constraints, agreed price and deadline. Derive partial and ready status from allocations. Fulfillment, expiry and cancellation are exclusive terminal outcomes. Release outstanding claims when appropriate. Walk-in sales can skip a long-lived order. Revalidate inventory, price agreement and buyer. Commit removal, order transition, sale ID, cost, currency and transaction once. Record integer amounts in one balance with bakery, personal or general context and transaction category. Pricing and supplier offers are independent of recipes. Track unmet demand separately from sales when useful.

**Recovery.** Every effective configuration must produce a demonstrable route from zero money and depleted paid inventory through free supplies, accessible capability, completion, reachable sale and positive net earnings sufficient through repetition to resume normal trade. Protect the route against storage, rearrangement, obstructed capacity, seasonal availability and progression locks. Fail effective configuration validation on a missing route. Simulate the full path as well as checking references. Product choice remains open.

## Clock and business

Maintain active elapsed time, a monotonic simulated calendar with configurable rate, and separate real UTC for acquisition history and real availability. Derive the 24-hour day and business-period boundaries. Ordinary active time advances while closed. Start with generous finite preparation via morning time, guidance and rate. Offline elapsed time causes no routine progression. Resolve each timed operation to a due instant under its declared policy at start. Preserve its due instant and clock together or an equivalent remaining duration, never two competing timers. A rate change must not replay completed events.

**Schedule, override, status.** Store editable opening and closing times and automatic flags separately from actual Closed, Open or Closing state. Default to manual opening and automatic closing. A schedule reminder does not open a manual bakery. Sign and menu submit the same command. A manual decision suppresses conflicting automatic action for that business day. An early opening still allows normal closing. A deliberate reopening after close is a new decision. Clear expired overrides at the next configured business boundary. Closing stops arrivals and resolves current service. Preparation and accepted promises continue.

**After service.** When Closing reaches Closed, publish one decision opportunity keyed to that closure, including manual and scheduled transitions. Initial closed state is not a closure. The client can show available choices after active interactions, remember dismissal for that occurrence and allow voluntary reopening of the choices. Repeated state updates must not prompt again. Revalidate the actual state before acting. Continuing work or visiting a reachable destination preserves production, orders and normal clock progression. Only explicit advance invokes the preview below. No employee or neighborhood simulator is required.

### Advance to morning

1. Require closure and resolved checkout. Reach a safe checkpoint for interactive work, otherwise explain the blocker. Calculate the next configured morning strictly after now. No dependency on a home interior. Preview relevant completions, order risks and other consequences. Confirmation binds the destination and relevant state revision. Recompute if elapsed time or changed commitments affect the preview. Require fresh consent for changed consequences.
2. Advance a staged state through the same due-event rules as ordinary play. Jump to the next due timestamp through and including the target. No second-by-second loop. Revalidate event owner, attempt and terminal status. Ignore stale cancelled events. Include newly scheduled applicable events. At a tie, finish due processing and valid timely fulfillment, apply its outputs and releases, resolve expiries and outstanding obligations, apply deliveries and period transitions, then reevaluate schedules and availability. Use stable event identity within a phase. Fulfillment at the deadline counts. Merely finishing a product is not delivery.
3. Complete safe unattended work once. Do not invent gestures, serve nonexistent buyers or automatically frost baked goods. Disable burning and spoilage initially. If introduced later, register explicit policies for unsafe cooking, expiration, shifts and pay, deliveries and events before allowing a jump across them. A jump may not bypass a cost or obligation. Derive NPC availability at destination. Never switch a real seasonal edition by advancing the bakery calendar.
4. Stop when no applicable due event remains through the destination. Guard against repeated keys, non-progressing rescheduling and excessive work. On unresolved hazard, invalid result or cancellation before commit, abandon the staged transition. Do not advance the live session twice. Commit validated results and destination together, request a consistent save and refresh projections. On interruption restore a complete saved boundary and rebuild the queue. A repeated request for the same advance cannot skip another day.

## World and interaction

**Commands** carry intent, relevant IDs and attempt or revision where required. Derive actor from the trusted session. Validate shape, finite bounded values, rate, proximity, authorization, dependencies, resources and current state. Return committed revision and typed outcomes or a failure reason with no partial change. Resynchronize stale views. Never trust client-declared currency, completion, quality, selected ownership or price.

**Cooking.** Detailed gestures, simplified controls, a test actor and future qualified staff can drive the same operation. Keep device gesture state local. Validate stage, target unit, timing and allowed result before calculating quality server-side. Resume from completed stages or units. A gesture restart does not duplicate ingredients. Keep ordinary success useful.

**Decoration.** Separate matchable product attributes from cosmetic detail. Split a distinct unit when decorating. Store a bounded, versioned surface design with permitted style IDs, normalized positions, rotations, scales and colors or bounded stroke controls. Validate limits, surface, ownership and materials. Repeat only on eligible remaining units after showing quantity and cost. Commit all selected consumption and results once or reject unchanged. Merge only compatible units. Show the matching product state immediately after commitment.

**Physical contract.** Resolve model assets by validated ID and revision. Check pivot, orientation, dimensions, placement and interaction anchors, approach clearance, load, output and slot anchors, carry attachment, applicable camera points and animation support. Distinguish required functionality from optional visuals. Do not instantiate both a preview and an installed appliance. No general startup wait for a named oven. Inspect the [historical inventory](BASELINE_INVENTORY.md) before integration.

**Movement.** Use a logical origin, destination, actor, custody and arrival, blocked or cancelled result. A test provider can assign route durations. Live movement uses validated arrival. Charge one travel duration. Preserve custody on blockage and return to safe holding or replan. Accessibility and travel may affect efficiency independently of scene rendering. Track a bowl or tray individually when occupied capacity matters. Visual whisks need no durable identity. Functional piping still requires a registered capability.

**Characters and work.** Persistent identity owns appearance, preferences and relevant history. Role assignments link to merchants, customers or future employment. Derive reciprocal lookups. A schedule permits activities. One exclusive activity prevents simultaneous incompatible appearances. Incidental visitors use shared presentation without long-term records. Small conditional conversations can consume committed facts. Future actors need qualifications and physical ability independent of appliance capability. Employment, wages and personal identity are separate. A task points to its source, never a copied recipe. Delegate within priorities, spending limits and reserves. Count pending orders and production before replenishing. No employee simulator or animal behavior is needed to prove the boundary.

**Presentation.** Bind logical actions to touch, pointer, keyboard and controller contexts. Use responsive layouts, accessible focus and close-up cameras that leave targets visible. Device changes replace prompts and transient gestures, retaining authoritative stage and completed work. Guidance evaluates typed outcomes and current facts against preferences, prior success, delegation, cooldown, priority and resolvable targets. Clear resolved guidance, support requested help and suppress interruptions. Avoid a general event framework.

## Persistence and recovery

Use memory for ordinary Studio and the initial headless milestones. No production persistence in 0.0.1–0.0.3. Implement the durable repository at 0.3.0 with isolated testing. One coherent versioned profile is the economic save boundary.

- Record profile schema, minimum compatible reader, save revision and writer release. Version content, plan and asset contracts independently. Serialize identifiers and bounded data, never Instances, callbacks, camera state or a live definition table.
- Include durable facts from the authority map. Save timed work, committed input evidence, private outputs, resolved plans, required allocations, order promises and relevant checkpoints together. Bound history without dropping evidence still needed for idempotency. Monitor serialized size.
- Establish exclusive session ownership even for a single player reconnecting rapidly. Order saves and reject stale writers. Use periodic and significant-transition checkpoints, bounded retries and final save attempts. Track confirmed revision separately from unsaved changes. A crash can lose recent unsaved play. Promise consistency at the last successful boundary, not zero data loss.
- Never initialize defaults on a read failure. Check compatibility before mutation. Migrate a copy sequentially, validate all references and invariants, then save safely. Rebuild indexes from the one allocation set. Validate held resources and attempts before resuming. Recreate employee tasks from durable assignments when applicable.
- New jobs take current definitions. Resume compatible old resolved plans or migrate explicitly. Preserve unsupported possessions and value. Move displaced objects safely to storage only after resolving active bindings. Suspend unsafe work for explicit recovery. Never silently replace or delete paid content. Unsupported newer profiles must not be written.

**Release record.** Pair version, Git commit, place version, matching local backup, schema and reader ranges, plan and asset revisions, active edition, commerce mappings and test evidence. Verify restoration as a unit. Restoring a place cannot undo data writes. Roll back only to a compatible reader and assets. Otherwise forward-repair with a compatible reader. See [Roblox player data guidance](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).

## Commerce boundary

Separate achievement recognition, offer visibility, purchase eligibility, acquisition method, grant, entitlement, possession, assignment, current use and physical appearance. One registered benefit can have earned, ordinary-currency and premium routes. Check eligibility and existing rights on the server before an in-game offer. Commit ordinary spending and benefits together. Earned qualification survives a later threshold increase for a legitimate acquisition.

Use a small permanent cosmetic pass catalog for commercial release. Map verified platform IDs to stable benefits. A prompt closing is not proof of paid ownership. Distinguish trials from purchased rights using the supported verified ownership response. Reconcile on join, after purchase and after uncertain results. Treat unavailable verification as unknown, preserve records and retry without duplicate grants. Apply confirmed platform ownership changes deliberately. Preserve compatible benefits when offers retire. A successful platform purchase must be recoverable after a local save interruption.

Do not assume an in-game gate controls external checkout. Achievement-gated payment is optional. Withhold unsafe gated offers. An immediately usable benefit with disclosed achievement variants is permissible. Verify actual behavior in a published test before commercial use. Consult current [passes](https://create.roblox.com/docs/production/monetization/passes) and [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService) documentation at integration.

**Deferred developer products.** Only when justified, use one receipt authority. Deduplicate by PurchaseId, commit grant and receipt evidence in the same durable boundary and acknowledge only after confirmed storage or confirmed prior grant. Recover repeated, concurrent or out-of-order delivery without assuming periodic retries. No consumable infrastructure is required for the playable loop.
