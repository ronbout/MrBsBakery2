# Mr. B's Magical Bakery — development guide

**Boutron Software · “Work smarter at working harder.”**

Work only in `Mr. B's Bakery - Development`. The Roblox development target is place `120840148950751`, universe `10795935931`. The original prototype and sibling repositories are separate. Check the actual working directory and Git root before editing. A chat can open in the wrong directory.

## Creative direction

**Mr. B's Magical Bakery** is the working title. Keep the existing Roblox experience name, project paths and technical identifiers. Follow the [game plan's creative direction](Architecture/GAME_PLAN.md#creative-direction) when making design choices. Keep hands-on baking, business management and progression central. Weave culinary magic into the familiar neighborhood bakery while preserving the approved kitchen aesthetic and readable interactions. Future possibilities do not authorize new systems or speculative engineering.

## Start every assignment

1. Read this guide and [README](README.md) for the current baseline. Check [change history](CHANGELOG.md), branch, working tree and any narrower instructions. Preserve developer edits. The roadmap describes intent. Only the current assignment authorizes work.
2. Read the relevant sections of all three specifications before changing behavior. For a first assignment, read the product scope, technical boundaries and acceptance gates first.
   - [Game plan](Architecture/GAME_PLAN.md) owns player experience, scope, product decisions and milestone outcomes.
   - [Architecture](Architecture/ARCHITECTURE.md) owns technical contracts, state authority, dependency direction and invariants.
   - [Test plan](Architecture/TEST_PLAN.md) owns evidence, scenarios, milestone dependencies and acceptance.
3. Identify the requested version, exclusions, affected contracts and tests. Separate required behavior, configurable defaults, provisional targets and deferred ideas. Flag a material conflict with the specific clauses and its consequence. Ask Ron for the unresolved decision before changing dependent behavior. Continue independent authorized work. Use judgment on reversible engineering details.

The [baseline inventory](Architecture/BASELINE_INVENTORY.md) records history. Never infer application boundaries or starting equipment from the retained place. Documentation and roadmap entries do not initiate 0.0.1.

## Studio and source safety

- Before a Studio change, verify the connected place, universe, name, mode and intended target. Stop the affected action on mismatch. Separate Edit-mode changes from transient Play tests. Protect unrelated experiences, assets, plugin data and `TestService.LuauLSP_Settings`.
- Establish or change Script Sync only within an explicitly authorized assignment. Check both sides, direction, conflicts and recovery options before the first sync. Stop if unsaved work could be lost. Use the three [source roots](Architecture/ARCHITECTURE.md#source-layout). Keep physical assets, GUI instances and local tools outside them. Inspect what Studio actually created.
- Do not modify developer preferences, global settings, editor extensions, Git configuration or unrelated workspace settings to make a check pass. Discover existing tools first. Obtain authorization for installations, external changes, paid actions, publication, pushing and history rewrites. Never expose credentials or player records.
- No production data in ordinary Studio tests. Use memory by default. Follow [test isolation](Architecture/TEST_PLAN.md#environments-and-isolation) for persistent tests, commerce and development shortcuts.

## Engineering rules

- Use `--!strict`. Use PascalCase for types, modules and record fields, lower camel case for local functions, parameters and variables, and stable lowercase namespaced definition IDs. Prefer descriptive names and readable multiline control flow. Follow an established local convention where applicable.
- Specify public inputs and returns. Trust typed, developer-authored content. Validate untrusted inputs and consequential runtime operations. No unjustified `any`, casts or diagnostic suppressions. Document any necessary exception narrowly with reason and verification.
- Prefer focused modules and explicit dependencies composed by the designated startup scripts. No circular imports, hidden initialization, mutable global registries or gameplay scripts scattered in models and GUI objects.
- Keep the domain independent of engine services and presentation. One authority per fact, one allocation record per claim. Validate before a non-yielding commit. Treat client input as intent. Never let a UI copy, preview model or animation determine a sale, selection or production result.
- Prefer the smallest change that demonstrates the requested outcome. Avoid speculative frameworks and parallel test implementations. Give every confirmed defect, including independent findings, durable regression coverage.
- Discover and record actual tooling and versions. Apply the project's formatter and run strict Luau analysis, linting (Selene where adopted), relevant automated tests and appropriate integration checks. Distinguish formatter, linter, type checker and test runner. No single one substitutes for the others. Do not reformat unrelated files.
- Own developer verification. Write descriptive, individually runnable cases with deterministic, isolated setup, explicit expectations and actionable failures. Test one behavior per case, using related assertions as needed. Keep integration scenarios alongside them.
- Make [independent verification](Architecture/TEST_PLAN.md#atomic-tests-and-independent-review) possible through public contracts. Document how to run one case and the suite. Derive expectations from requirements, separate from implementation logic. Outside review is optional and never replaces developer tests.

## Finish and maintain

- Save all project screenshots in the project root's `Screenshots/` folder.

- Git maintains source history and Roblox Studio maintains experience history. Ron includes the relevant Roblox place version and useful context in Git commit messages. Local `.rbxl` backups are discretionary and reserved for exceptionally significant milestones.

- Check the diff, untracked files and staged state. Keep changes scoped and commits small, coherent and descriptive when authorized. No secrets, machine settings, backups or generated test artifacts. Do not stage or commit without authorization. Never discard unrelated changes.
- Record an approved change in its owning specification first. Update dependent tests and links in the same change. Keep unresolved product choices explicit. Preserve the historical inventory. Update README status and CHANGELOG when supported by evidence. Track software, content, profile, plan and asset revisions independently. A target version is not a completed release.
- Report changes, decisions, commands and environments used, results, failed or unavailable checks, remaining risks and next gate. Identify anything skipped and why. Do not claim compilation, synchronization, testing, publication or approval without evidence.

## Physical Object Organization

- Group the constituent parts of each independently identifiable
  physical object into a meaningfully named Model.
- Organize the Explorer hierarchy around objects a developer would
  reasonably expect to select, move, modify, duplicate or remove
  as a unit.
- Do not scatter components of unrelated objects throughout a
  common parent container.
- Apply these principles to both Studio-built and runtime-generated
  objects.
	
	## Runtime verification and reporting

- Inspect Studio Output after every playtest.
- Report all unexpected runtime errors and warnings, including those outside the immediate assignment.
- Distinguish pre-existing issues from newly introduced issues when possible.
- Never suppress a warning merely to achieve clean output.
- Passing automated tests does not constitute a clean runtime verification.
