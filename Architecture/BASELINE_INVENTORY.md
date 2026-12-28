# Version 0.0.0 — Physical Baseline

Mr. B's Bakery - Development was the sole connected Studio session before and after cleanup. Place `120840148950751`, universe `10795935931`. Both IDs and Edit mode were checked inside Studio before mutation. No tracked Script Sync instances were reported before or after.

## Retained assets

- Workspace retains Terrain, Baseplate, SpawnLocation and SprinkleBakery. Environment includes Architecture and Decor, with FinishDetails, ReleaseArt, Buttercup Patisserie and Neighborhood Bakery. Stations includes Kitchen and ServiceAndSeating. Furniture, counter displays, wall lettering, ingredient labels and product art remain in place.
- InstalledEquipment includes BakeOven and Door. ServerStorage.EquipmentTemplates contains ToppingStation and a separate BakeOven with Door. The installed oven has an EditorPreview attribute. Verify its intended role before placing equipment to avoid duplicates.
- ServerStorage.CustomerTemplates.BakeryCustomer retains the humanoid, animator, rig, constraints, attachments and joint metadata. Moved the animation groups with their weights from the embedded Animate LocalScript to a plain Animations folder under the rig. Walk and run retain LinearVelocity attributes. No animation controller was added.
- Lighting retains Sky, Atmosphere, SunRays, DepthOfField, two bloom effects and two color corrections. No Sound instances were found in the counted roots.
- PreparedDough and BakingTray include invisible parts. Physical signs include SHOP UPGRADES, station instructions and menu items. Kept them as potential art or placement references. No distinct ingredient or finished-product Model library was evident. Validate geometry, duplicate names, pivots and attachment roles before assuming any model contract.

## Removed

| Location | Contents |
| --- | --- |
| ServerScriptService | BakeryStartup Script and 13 modules for progress, equipment, production, customers and visuals |
| ReplicatedStorage.source | 5 modules for configuration, tray clearance, cooking text, ingredients and recipes |
| StarterPlayerScripts | 3 LocalScripts for carry pose, orders and version display, plus the recipe card module |
| StarterGui | VersionInfoGui and its TextLabel |
| BakeryCustomer | Animate LocalScript, PlayEmote BindableFunction and ScaleDampeningPercent setting |
| SprinkleBakery.CustomerRoute | Route model and seven numbered anchored, fully transparent, noncolliding leaf parts from exterior to counter and back |

Removed seven software folders (Equipment, Production, Customers, Visuals, source, Recipes and Interface). No RemoteEvents, UnreliableRemoteEvents, RemoteFunctions or BindableEvents were found. No linked PackageLink was detected.

## Verification

Counts cover Workspace, ServerStorage, ServerScriptService, StarterGui, StarterPlayer, ReplicatedStorage, Lighting, TestService, Players and TextChatService. BaseParts include Terrain and SpawnLocation.

| Class or group | Before | After |
| --- | ---: | ---: |
| Script / LocalScript / ModuleScript | 1 / 4 / 20 | 0 / 0 / 1 |
| BindableFunction / ScreenGui | 1 / 1 | 0 / 0 |
| Folders | 33 | 27 |
| Models / BaseParts | 12 / 3032 | 11 / 3025 |
| MeshParts / SpecialMeshes | 15 / 789 | 15 / 789 |
| Attachments / Animations | 53 / 27 | 53 / 27 |
| SurfaceGuis / TextLabels | 46 / 53 | 46 / 52 |
| SurfaceLights / PointLights | 10 / 15 | 10 / 15 |
| Texture / Decal | 1 / 1 | 1 / 1 |
| Attribute occurrences / tags on descendants | 3 / 0 | 3 / 0 |

The route accounts for the entire model and part decrease. Verified 4,247 retained descendants across Workspace, ServerStorage and Lighting by identity, name, expected parent and BasePart transform during cleanup. A separate full DataModel scan found only CoreGui screens and one ModuleScript, TestService.LuauLSP_Settings. Its name and location suggest tooling. Authorship and contents are unverified, so it was retained. No communication instances remained.

This was a structural Edit-mode audit without reading script source, testing asset loading at runtime or validating external asset permissions. No new gameplay, mappings, publication or place backup. Publication and backup remain with the project owner.
