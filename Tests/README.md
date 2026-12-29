# Developer verification

## First Playable Bakery

Run `./Tools/Verify.ps1 -Controls` or select a [shop case](ShopCases.luau) with `.cache/luau/luau.exe Tests/Run.luau -a UX-06/reinvest`. Start one Studio player using the standard oven. The physical binding uses the existing BakeOven preview in Play, Register and BakeryCustomer. The seasonal fryer remains headless until a matching installation exists.

Begin with 120 g flour. While the first tray bakes, prepare another. Change recipes and collect the original directly. Park the tray at Finish, load the second and check Stock and Kitchen. Stock the case, open, serve a waiting customer at the register, close, reopen and reinvest. Check a mixed case and retry stocking after a sale.

Desktop Studio covered overlapping work, parking, manual service and sweet buns. The iPhone 7 simulator used on-screen actions with keyboard movement. Observe an uncoached player on hardware before judging discoverability.

## Inventory and Headless Production

From the project root, run either demo, one case or the full checks.

```powershell
.cache/luau/luau.exe Tests/Demo.luau
.cache/luau/luau.exe Tests/Demo.luau -a fryer
.cache/luau/luau.exe Tests/Run.luau -a SIM-01/sale-once
./Tools/Verify.ps1 -Controls
```

[Demo](Demo.luau) and [business cases](BusinessCases.luau) call the server's [Bakery](../ScriptSync/BakeryServer/Bakery.luau) directly. Use one instance per temporary bakery, unique batch and transaction IDs, and absolute simulated seconds. Retry with the same ID. The server owns the clock, recipes and prices.

Both demos sell two goods for 10 coins and spend 5 on flour and 3 on sugar. After two more batches expect four plain and three sweet goods, 60 g flour, 10 g sugar and 2 coins. A separate depleted bakery uses rainy-day flour to fund an ordinary pack.

## Typed Catalog and Configuration

Run `./Tools/Verify.ps1 -Controls` or select one case with `.cache/luau/luau.exe Tests/Run.luau -a CAT-03/fryer-only`. All seven cases passed together and individually. Two injected assertion failures appeared together with exit 1 while later cases still ran.

CAT-03 and CAT-04 cover equipment compatibility, seasonal overrides and one-time grants. In [Content](../ScriptSync/BakeryServer/Content.luau), set `ActiveSeason` to true for the fryer and rings. Restore false for the oven and buns.

## Engineering Foundation

Target 0.0.1 · 2026-12-28 · Windows · PowerShell 7.6.9 · Git 2.47.1.windows.1 · working tree based on `f6fc6c4`.

## Local checks

Run from the Git root. [Verify.ps1](../Tools/Verify.ps1) uses existing Windows VS Code extension binaries and cached Roblox definitions. This machine had Luau LSP 1.71.0, StyLua 2.7.0 (extension 1.7.2) and Selene 0.33.0 (extension 1.5.1). Selene needs its Roblox standard library cache or network access. The approved standalone [Luau 0.751 Windows release](https://github.com/luau-lang/luau/releases/tag/0.751) was extracted to ignored `.cache/luau` after verifying the release ZIP SHA-256 `07381c4c45006cbf4e26082729163ad89a7dea41430430c5dbb1322ab99e1752`. A fresh clone needs these prerequisites separately. Obtain approval before installing missing tools.

```powershell
./Tools/Verify.ps1
./Tools/Verify.ps1 -Controls
.cache/luau/luau.exe Tests/Run.luau
.cache/luau/luau.exe Tests/Run.luau -a ENG-03/client-message
.cache/luau/luau.exe Tests/Run.luau -a ENG-03/server-message
```

The first command checks formatting, lint, Roblox analysis with [FoundationMap.json](../FoundationMap.json), standard Luau analysis and the suite. Maintain the analysis map alongside the [source layout](../Architecture/ARCHITECTURE.md#source-layout). It describes static paths only. Studio owns actual sync. Tests load the same pure Startup module by relative path without Studio services. The two messages are independent expectations. Unknown selectors fail.

- **ENG-02 · S · pass.** Luau LSP offered Oven and Fryer for `Content.Equipment.`. Temporary tests referencing a missing appliance or passing flour as equipment each exited 1. Restored strict analysis passed.
- **ENG-03 · S/H · pass.** StyLua applied and checked Luau syntax. Selene reported zero errors, warnings and parse errors. Strict Luau LSP analysis passed both platforms. The CLI reports disabled file watching and no engine definitions on the standard platform. Neither affects these one-shot checks. A temporary server expectation of “deliberate mismatch” produced exit 1 with the case name and actual “[Bakery] Server bootstrap started”. Both normal cases passed. Controls run outside sync and clean up in finally blocks.

## Studio demonstration

**ENG-01 · S/I · pass.** Studio 0.751.0.7511605 began with empty target locations and no tracked instances. Created identical sources in Edit. Verified Startup as ModuleScript, ServerBootstrap as Script with Server RunContext and ClientBootstrap as LocalScript. Separate Play log histories each showed exactly one expected message. Edit descendant counts before and after Play were Workspace 3904, ServerStorage 336 and Lighting 8. TestService.LuauLSP_Settings remained in place. No preferences or physical assets were edited.

Studio rejected absolute StartSyncAsync paths. Explorer → Script Sync → Sync to… → Save to Folder appended the selected instance name to the chosen parent. Changing selection before completion also redirected a pending operation. Both nested mappings were stopped and identical generated copies removed. Wait for confirmation before changing selection. Ron approved matching disk names. Selecting all three Studio folders together and choosing the repository ScriptSync parent established exactly three roots and three descendants. Absolute file lookups, sources and classes matched. A disk comment reached each script and removal from Studio restored all three original disk SHA-256 hashes. A second Play run after sync gave one expected message per context with no runtime errors in the inspected histories. All mappings and sources were rechecked in Edit.

In Mr. B's Bakery - Development verify Edit mode, place `120840148950751`, universe `10795935931`, recovery options and both sides of each mapping. Stop on unexpected differences. Compare the three folders against the source layout and verify each file's absolute path with InstanceFileSyncService:GetSyncedInstance. Check that each root reports SyncedAsRoot and each script SyncedAsDescendant. During authorized setup use a temporary comment to prove disk-to-Studio propagation and restore from Studio. Inspect both sides again.

Start Play with one client. Expect exactly one “[Bakery] Server bootstrap started” on the server and one “[Bakery] Client bootstrap started” on the client. Stop and recheck Edit mode, source correspondence and retained world counts. Never sync Tests, Tools, GUI, world assets or TestService.
