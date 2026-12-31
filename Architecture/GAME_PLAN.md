# Mr. B's Magical Bakery — game plan

[Development guide](../AGENTS.md) · [Technical design](ARCHITECTURE.md) · [Verification](TEST_PLAN.md) · [Current status](../README.md)

This is the authority for product intent and scope. **Required** means a commercial release expectation unless a milestone narrows it. **Default** means an initial setting that may be tuned. **Target** expresses a provisional amount or experiment. **Deferred** preserves a direction without a delivery commitment. **Exploratory** requires evidence before investment.

## Player promise

**Mr. B's Magical Bakery** is the working title for a single-player game about baking by hand, running a neighborhood bakery and growing a business in a living, explorable community. Culinary magic is part of everyday life here. The bakery is the first playable center. Its earnings support the player's business, creativity and eventually a life beyond the shop. No cooperative bakery, Bakery Team, player trading or multiplayer coordination.

- **Depth without compulsory complexity.** A hands-on pastry maker, a careful manager and a decorator should all find satisfying decisions. Show detail on demand. Use assistance to remove repetitive work while retaining decisions about products, supplies, timing and spending.
- **Playing alone shouldn't mean feeling alone.** Let a familiar customer remember a preference, return for a favorite pastry or recognize an accomplishment. A few distinctive encounters carry more weight than a crowd of interchangeable visitors.
- **Respect time and effort.** Ordinary successful attempts have value. Preserve progress, acquired goods and the ability to recover. Players can leave and resume without routine offline penalties. No deliberately frustrating obstacle exists to sell relief.

The intended appeal is the combination of making something visibly personal, seeing someone choose it, earning useful income and choosing how to improve the shop or personal surroundings. A player's idea of success may change from chef to entrepreneur to collector.

## Creative direction

**A bakery first, with magic woven throughout.** Keep the shop recognizable and the approved kitchen aesthetic intact. The neighborhood should feel warm, whimsical, mysterious and alive. Small touches in ordinary cooking, equipment and surroundings can suggest magic. A curl of steam might briefly take the shape of a wheat stalk while the player can still see the crust browning.

Ordinary recipes and ingredients coexist with magical ingredients, spells and enchantments. A recipe may require a magical ingredient, an enchantment the player has acquired, both or neither. Keep production composable so players can experiment with individual components and discover how they work together. Give magic consistent rules and playful, visible consequences. Even a surprising result should leave a clue about what caused it.

**Mr. B** is the bakery's mysterious elderly owner and a powerful practitioner of culinary magic. He occasionally appears to mentor the player, teach spells and recognize their progress. The player makes the day-to-day cooking and business decisions.

**Future possibilities** include magical customer reactions, hidden recipes, quests, magical progression and unexpected outcomes from experimentation. This direction guides creative choices without adding systems or acceptance requirements to the current milestone.

## First session and returning play

| Moment | Intended experience | Evidence to seek |
| --- | --- | --- |
| First minute | Arrive in a welcoming bakery with basic equipment and limited supplies. Make a meaningful choice and start preparing something. | Can a new player begin without a lecture or compulsory shopping trip? |
| First five minutes | See a product transform, finish it, stock the display, open and observe a purchase. | Does the player connect the sale to their own work? |
| First fifteen minutes | Choose between another batch, a request, supplies and a visible improvement. | What does the player voluntarily do after the first payment? |
| First service | Open when ready, sell, replenish and close freely. | Can the player work on a second batch while serving? |
| Return | Recognize the bakery, recover unfinished work and choose the next goal. | Does the player understand what resumed and want to continue? |

These are pacing hypotheses for playtests. Do not gate player actions on elapsed tutorial time.

## Kitchen and sales

The oven briefly takes the camera for loading and retrieval. Watch Bake is optional. Buns rise and brown while the player watches or works elsewhere. Step Away and completion both return control without collecting the tray.

**Advance production** starts with the player choosing products, batch sizes and supported options. At the pantry, pick the highlighted ingredients from the shelf in any order. Completing the basket gathers the whole batch in one trip. Leaving early changes no stock. Carry the filled basket to Prep or return its contents by revisiting the pantry. Prepare, process, cool, assemble or finish only as the recipe requires. Move a tray or bowl when possession or travel matters. Do not require a separate trip for every spoonful.

**Custom orders** describe desired products, quantities and supported attributes. A player can serve an order from existing stock, new production or both. An order can span several batches. A batch can supply several customers. Explain optional challenges requiring purchases before acceptance. Avoid offering impossible requests. Honor the agreed reward and show any deadline and consequences.

**Production choices** include parallel jobs, independent recipe components, existing manufactured stock and selective postponement. Explain which materials can be reassigned, which have been consumed and which earlier commitments will become short. Preserve eligible completed components. A recipe can omit heating entirely. Additional methods can arrive with suitable equipment and behavior.

**Hands-on work** should be tactile and visually legible. Test mixing or pouring and freeform frosting or finishing first. Show accurate feedback for each individual product. Allow “Repeat on remaining cupcakes” or equivalent with clear quantities and material cost. A player can perfect a design without repeating the same gesture a dozen times.

**Assistance** separates instruction detail, information visibility, interaction complexity, error tolerance, simulation rules, automation rights and delegated work. “Collect one portion” and “Weigh 30 g” can refer to the same requirement. Accessible controls remain useful without hiring help. Future delegation frees the player to perform other work. Avoid tying automatic economic advantages to presentation settings.

## Running the bakery

Play continues until the player leaves. The HUD sign and register require free hands. While a customer is entering or waiting, closing is unavailable. The player serves the customer at the register to complete the sale. Nearby display cases show their contents automatically. Production, shopping, exploration and other activities remain available.

Offer actions only when possible. Dim unaffordable Market packs. Start without a recipe and introduce Recipes once. Show gathering at the pantry only after the player selects a recipe. Stock a whole tray in the chosen display case only if it fits. Each of the three cases holds 12 products. Announce finished baking independently of collection, which needs free hands and somewhere to put the tray.

Recipe selection applies to the next gathering trip. Interact directly with the contents of each station. Allow preparation during baking, unattended trays on free surfaces, and collection after interruptions. Show stock, commitments, all work and actual display quantities. Keep guidance optional.

**Long-term reward of delegation.** Beyond higher output and revenue, employees should give players greater control of their time. Partial coverage could permit short outings. A well-staffed shop could leave room for creative projects, relationships and personal interests under lighter supervision. Staff management, payroll and autonomous operation remain deferred.

## Economy and progression

Begin with one currency balance, separate spending categories and configured selling prices. A simple Market exposes pack quantity, price, stock and resulting supply. Unlocking access and paying for replenishment are different decisions. Support finite and unlimited supplies. Manufacturing can substitute for purchased components where approved.

Give players competing worthwhile uses for profits, including recipe variety, production or display capacity, furnishings and personal expression. Avoid a compulsory single upgrade sequence. Show earnings and purchases clearly. Cash movement and profit are different measures. Future pricing, margin reports and employee budgets can add depth.

**Emergency supplies.** Offer the rainy-day flour in the pantry only when no stock, affordable replenishment, unfinished work or saleable goods can keep the bakery going. Keep it invisible otherwise. The Market sells ordinary supplies.

### First profitable cycle

Start small. Configure basic equipment, one or two currently producible recipes and limited stock sufficient for the intended first batch and its sales. The first ordinary successful cycle must pay for **all three** rewards together, from its own sales.

1. **Sustainability.** Replace consumed ingredients and other necessary consumables through real purchases and be able to repeat the original batch.
2. **Growth.** Buy a previously insufficient ingredient that makes at least one additional recipe genuinely producible with existing stations, capabilities, permissions and supporting stock. No surprise purchase or unrelated achievement. Both routes must then be feasible as alternative next choices. They may share the same supplies.
3. **Aspiration.** Keep a meaningful positive discretionary surplus after both purchases, with a configurable minimum. Where practical, offer something attractive within reach and something more valuable worth saving for.

This is a guarantee of opportunity for each supported introductory route, not a mandatory purchase sequence or a profit promise for every later decision. Players may specialize, save, stock up, improve equipment or choose cosmetics. Keep the separate recovery guarantee even when the first cycle succeeds. Tune ingredients, yields, pack sizes, prices and surplus through playtests. See [working capital](ARCHITECTURE.md#introductory-working-capital).

### Early goals and feedback

Let players see a curated selection of future opportunities before they can afford them, from ingredients and recipe access to production or display capacity, furnishings and personal cosmetics. Include home upgrades only when relevant. Make benefits, price, shortfall, unmet conditions, ownership and current usability easy to distinguish. Keep deliberate discoveries hidden. Avoid artificial scarcity, purchase pressure and a catalog full of distant promises.

Teach through actual costs and choices. Optional feedback can acknowledge sales, show what needs replacing, preview the recipe an affordable ingredient enables and show spending money left or progress toward a chosen goal. Distinguish projections from purchases. No mandatory financial report, upgrade or tutorial. Test whether players see the tradeoff between spending today and saving for their own next goal. Wording, layout and timing remain open.

## Customers, community and home

Initial customers buy displayed goods and make a small variety of specific requests. Use recognizable appearances, preferences and short contextual exchanges. Recurring identity survives a visit or role change. Incidental traffic needs little history. Displaying demand, distinguishing a favorite product and remembering a completed request are useful early experiments.

The immediate surroundings should feel inhabited and attractive. Include an accessible exterior clearly identifying the player's home, potentially through a personalized mailbox. Communicate the early-edition status and future furnishing and personalization direction honestly, without a promised date. Exact copy remains open. An interior is a stretch opportunity. No essential activity depends on entering the home.

Longer term, profits can support household furniture, appliances, possessions, clothing and property improvements. A suitable table can move between home and bakery. A commercial appliance may be restricted to the bakery. A familiar farmer might sell ingredients and later visit as a customer. Let those connections arise through identity and events.

## Seasons and ownership

A permanent ordinary bakery supports the experience year-round. The developer selects an active edition at server initialization. Valentine's Day is a recurring season. Valentine's Day 2027 is an edition. A collection may contain returning classics or commemorative pieces. Preserve individual acquisition history across annual returns.

The environment, clothing, packaging, presentation, featured merchandise and demand may follow the edition. Keep player selections in eligible personal spaces, including deliberately empty spaces. Preserve existing possessions, appearances, recipe rights and the ability to use them off-season. Unlocking a seasonal recipe grants permanent purchasing access to its exclusive mandatory ingredients. Replenishment may cost ordinary currency. Preserve access to any essential exclusive capability too.

## Onboarding and supported devices

Use contextual guidance that responds to a real need, recedes with demonstrated competence and remains available on request. Offer one primary prompt at a time. Clear obsolete hints when the player acts independently. Do not cover a cooking target. A new station may justify guidance for an experienced baker. Future delegated work needs attention only when intervention matters.

Commercial acceptance includes Windows, macOS, phones and tablets. Test small phones throughout. Provide touch-friendly cooking, responsive layouts, readable prompts and alternatives to hover and keyboard shortcuts. Preserve progress across input changes. Design controller navigation from the start. Console availability depends on satisfactory testing. VR is deferred.

## Commercial promise

Enjoyment comes first. Earn the player's willingness to spend. Normal progression, essential capabilities, recovery and attractive personalization remain attainable without Robux. Achievements give meaningful free recognition.

Commercial release requires a working, small selection of permanent premium cosmetic offerings. Explain the price, benefit, restrictions and whether it is already owned. Protect legitimate purchases when the catalog changes. Developer products are deferred.

Achievement-gated premium purchasing is **exploratory** and may be abandoned. Only offer it if every relevant purchase path can safely deliver the advertised benefit. An immediately useful cosmetic with clearly described additional achievement variants is permissible. Never allow a charge that leaves an unqualified buyer without the advertised benefit. See [commerce verification](TEST_PLAN.md#commerce).

## Launch envelope

| Provisional target | Scope discipline |
| --- | --- |
| 6–8 saleable products, 1–2 reusable intermediates, about 10–14 ingredients | Reuse components and teach a visible difference between products. |
| 3–4 production stations, 2 polished activities, 1 display case | Favor a complete, enjoyable route from pantry to display. |
| 2–3 recognizable characters, limited custom orders | Give characters distinctive preferences and reasons to return. |

Required outcomes include meaningful early progression, guided onboarding, economic recovery, persistent production and progression, manual storefront operation, an attractive bakery and surroundings, accessible home exterior, working cosmetics and supported-device acceptance. Cut optional recipes, extra upgrades, decoration variants and character breadth before weakening these outcomes.

**Deferred** work includes extensive exploration, shopping expeditions, full home furnishing, employees and payroll, advanced financial and realism settings, larger seasonal catalogs and expanded community life. Future instructions could keep twelve cupcakes on display or replenish stock within a spending limit. **Exploratory** opportunities include animal companions and helpers, gardening, optional stories and detailed relationships. Preserve useful boundaries without building these systems now.

## Milestone outcomes

The [milestone gates](TEST_PLAN.md#milestone-gates) own dependencies, exclusions and evidence. Versions are checkpoints, not delivery promises.

| Version | Product outcome |
| --- | --- |
| 0.0.0 — Physical Baseline | Clean development copy with provisional world retained. Completed. |
| 0.0.1 — Engineering Foundation | Repeatable development and verification workflow. Next, unstarted at documentation approval. |
| 0.0.2 — Typed Catalog and Configuration | Vary the starting bakery and a seasonal override through definitions. |
| 0.0.3 — Inventory and Headless Production | Prove partial sales, replenishment, expansion, surplus and separate recovery without a world. |
| 0.1.0 — First Playable Bakery | Complete and repeat a physical bake-to-sale loop. Begin player observations here. |
| 0.2.0 — Cooking Experience and Composable Production | Begin with hands-on preparation of buns and sweet buns. Pour, stir, shape and place individual buns. Allow interruption and resumption. Later work covers reusable components and competing jobs. |
| 0.3.0 — Persistence and Business | Leave and return with progress intact. |
| 0.4.0 — Progression and Community | Earn recognition, improve the bakery and meet returning neighbors. |
| 0.5.0 — Commercial Integration | Buy, verify and restore an advertised cosmetic. |
| 0.9.0 — Commercial Readiness Candidate | Decide whether player and commercial evidence support release. |
| 1.0.0 — Commercial Release | Only on explicit approval. |

## Release decision

**January 25, 2027** is the commercial readiness decision. **February 1, 2027** is the development target. Valentine's Day is a potential commercial opportunity. Easter is an alternative. The calendar never guarantees publication.

Use [release evidence](TEST_PLAN.md#commercial-readiness) and ongoing market research to judge enjoyment, commercial appeal, competitive differentiation, artistic coherence, progression, onboarding, stability, persistence, recovery, device usability and working monetization. Compare actual voluntary repeat play with initial seasonal curiosity. Reduce scope or defer if needed. No later feature has a promised delivery date.
