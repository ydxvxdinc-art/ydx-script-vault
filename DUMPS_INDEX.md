# YDX Dump Index & Architecture Reference (`DUMPS_INDEX.md`)

> **Rule**: Every time a new game dump is created or a new root cause / module location is discovered, record its exact file path, module/script name, line numbers, key functions, attributes, and remotes here so we can jump straight to the exact lines without re-scanning full dumps.

---

## 1. Ragdoll Boxing 3D (`PlaceId: 96740842890477` | `GameId: 10770779724`)

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`

| File | Size | Description |
| :--- | :--- | :--- |
| `boxing_modules_dump.txt` | ~1.40 MB (41,025 lines) | Complete dump of all `ReplicatedStorage.Boxing` ModuleScripts (latest). |
| `boxing_emote_prop_audit.txt` | ~616 KB (19,674 lines) | Dump of core `PlayerScripts` & `PlayerScripts.Controllers` (latest). |
| `boxing_os_latest.txt` | ~65 KB (2,074 lines) | Standalone dump of `PlayerScripts.Controllers.OpponentSmoothing`. |
| `boxing_decompiled.txt` | ~1.67 MB (49,245 lines) | Full combined dump including `PS_GloveTrails`, `CTRL_FightFX`, `CTRL_KoEffects`, `CTRL_CameraController`, and all `LocalPlayer` attributes/children. |
| `boxing_extra.txt` | ~50 KB (1,670 lines) | Dump of `ReplicatedStorage.Boxing.NetTag`, `Pose`, and `PlayerScripts.PlayerCards`. |

---

### A. `boxing_modules_dump.txt` ? `ReplicatedStorage.Boxing` Modules Index

| Module Path | Line Range | Key Contents, Functions & Attributes |
| :--- | :--- | :--- |
| `ReplicatedStorage.Boxing.Boxer` | `1 - 6784` | Physics rig controller (`SCALE = 7.7182875`).<br>- `Boxer.seenAt(part)` (`23-25`): overridden by `BoxingClient` to return `OpponentSmoothing.drawn(part.Parent)[part] or part.CFrame`.<br>- `Boxer.seen(part)` (`27-29`): overridden by `BoxingClient` to `OpponentSmoothing.seen`.<br>- `Boxer.dressGlove(part, tone, colors)` (`3793-3804`): colors glove/cuff.<br>- `Boxer.dressTrail(model, trailDef)` (`3808-3985`): builds `TrailA`, `TrailB`, `GloveTrail` (tagged `"GloveTrail"` via `CollectionService`), `TrailSparks`, `TrailSmoke` (via `TrailExtras.dress`), `TrailArc` beams, `AuraSwirl` beams on `LeftGlove` & `RightGlove`.<br>- `Boxer.recolor(model, colors)` (`3987-4006`): colors body parts, gloves, trails, and calls `dressStyle`.<br>- `Boxer:step(dt, input)` (`4875-6780`): animates rig, handles `input.victory`, `input.emote`, `input.intro`, `poseKindOf(model)` (`Player:GetAttribute("Pose")`). |
| `ReplicatedStorage.Boxing.BotBrain` | `6785 - 7549` | AI logic for sparring/story bots. Reads `model:GetAttribute("EndPose")` (`7230`). |
| `ReplicatedStorage.Boxing.Arena` | `7550 - 8524` | Ring crowd & arena visuals. |
| `ReplicatedStorage.Boxing.UIKit` | `8525 - 10062` | UI helper primitives (`UIKit.new`, `UIKit.tween`, `UIKit.button`, `UIKit.sound`). |
| `ReplicatedStorage.Boxing.TouchControls` | `10063 - 10746` | Mobile touch controls. |
| `ReplicatedStorage.Boxing.Sweat` | `10747 - 10946` | Hit sweat particle bursts (`Sweat.burst`). |
| `ReplicatedStorage.Boxing.Looks` | `10947 - 11899` | Player look schema (`skin`, `hair`, `hairColor`, `gloves`, `trunks`, `trail`, `tattoos`, `ko`, `kofx`, `intro`, `entrance`).<br>- `Looks.TRAILS`, `Looks.TITLE_LIST`, `Looks.NAME_COLORS`.<br>- `Looks.clean(tbl)`, `Looks.colors(lookTbl)`. |
| `ReplicatedStorage.Boxing.Settings` | `11900 - 12445` | Client settings (`emoteWheel`, `effects`, `bloom`, `shake`). |
| `ReplicatedStorage.Boxing.ShopItems` | `12446 - 13220` | Gamepass definitions (`PASSES`: `vip`, `stance`, `flame`, `nametag`, `toxic`, `kofx`, `entrances`, `slots3`), daily rewards, rarities. |
| `ReplicatedStorage.Boxing.MenuKit` | `13221 - 14265` | Menu stage/window open & close management. |
| `ReplicatedStorage.Boxing.PackModel` | `14266 - 14557` | 3D pack opening models. |
| `ReplicatedStorage.Boxing.MoneyModel` | `14558 - 14704` | Cash/currency display helpers. |
| `ReplicatedStorage.Boxing.PunchData` | `14705 - 14939` | Punch damage, stamina costs, timing constants. |
| `ReplicatedStorage.Boxing.Net` | `14940 - 15151` | Networking wrapper (`Net.fire(topic, ...)`, `Net.on(topic, fn)`).<br>- Important topics: `"look"` (save customization table), `"emote"` (set active emote string). |
| `ReplicatedStorage.Boxing.Ranks` | `15152 - 15464` | Ranked tiers & season reward definitions (`Ranks.SEASON`). |
| `ReplicatedStorage.Boxing.Styles` | `15465 - 17620` | All unlockable items (`HAIR`, `TATTOOS`, `TATTOOS_WAITING`, `KO_SOUNDS`, `EMOTES`, `KOFX`, `ENTRANCES`, `BY_ID`).<br>- `Styles.dress(model, colors)` (`17508-17562`): destroys old `StyleBit`/`TattooPlate`/tattoo decals, builds hair (`HairBit1`, `HairBack`), applies tattoos, sets `KoSound`, `KoSoundMix`, `KoFx`, increments `StyleRev`. |
| `ReplicatedStorage.Boxing.StreakFlame` | `17621 - 17980` | Streak flame UI effect on nametags. |
| `ReplicatedStorage.Boxing.Poses` | `17981 - 19398` | Emote animations (`u1.EMOTES`) and 3D Emote Props (`u1.PROPS` at `18588-18809`):<br>- `emote_lhead` (`18589-18647`): yellow `"L"` on forehead (`EmotePropStemEdge`, `EmotePropFootEdge`, `EmotePropStem`, `EmotePropFoot`), placed relative to `Head.CFrame`.<br>- `emote_sleep` (`18648-18699`): floating `"Zzz"` letters above `Head.Position`.<br>- `emote_belt` (`18700-18808`): championship belt placed between `LeftGlove`, `RightGlove`, and `Torso1`.<br>- `Poses.addProp(model, id, scale)` (`18811-18829`), `Poses.placeProp(model, prop, t, scale, camPos)` (`18831-18844`), `Poses.dropProp(prop)` (`18846-18850`).<br>- `Poses.install(Boxer)` (`18983-19395`): installs `poseKindOf` (`Player:GetAttribute("Pose")`), `poseFx`, `poseArm`, `poseAir` onto `Boxer`. |
| `ReplicatedStorage.Boxing.EmoteArt` | `19399 - 19974` | Builds 3D viewport preview models for emotes/profile cards (`EmoteArt.model(emoteId, colors, poseTime)` at `19870-19935`). Calls `Poses.addProp` and `Poses.placeProp` directly for viewport clones. |
| `ReplicatedStorage.Boxing.TrailExtras` | `19975 - 20111` | Extra punch trail effects (`petals` particle emitter, `TrailSmoke` core trail).<br>- `TrailExtras.dress(glovePart, trailDef, scale)` (`20036-20085`).<br>- `TrailExtras.step(glovePart, enabled, auraEnabled)` (`20087-20108`). |
| `ReplicatedStorage.Boxing.KoFx` | `20112 - 30995` | All 3D Knockout Effects (`KoFx.start(ctx)`, `KoFx.TIME`). |
| `ReplicatedStorage.Boxing.Regions` | `30996 - 31070` | Server region labels. |
| `ReplicatedStorage.Boxing.Quests` | `31071 - 31425` | Daily/weekly quests. |
| `ReplicatedStorage.Boxing.Build` | `31426 - 32084` | Fighter height/weight/wingspan build system. |
| `ReplicatedStorage.Boxing.Story` | `32085 - 33057` | Story mode chapters & bosses (`Story.FIGHTS`). |
| `ReplicatedStorage.Boxing.Bubble` | `33058 - 33219` | NPC speech bubbles. |
| `ReplicatedStorage.Boxing.Scenes` | `33220 - 35281` | Story cutscene scripts. |
| `ReplicatedStorage.Boxing.Cutscene` | `35282 - 36867` | Story cutscene player. Sets `LocalPlayer:SetAttribute("Replaying", true)` during cutscenes (`36780`). |
| `ReplicatedStorage.Boxing.NetTag` | `36868 - 37168` | Ping & device badge UI. |
| `ReplicatedStorage.Boxing.Afk` | `37169 - 37257` | AFK chamber reward table. |
| `ReplicatedStorage.Boxing.Pose` | `37258 - 37651` | 60Hz binary CFrame buffer encoder/decoder for the 30 body parts (`Pose.NAMES`). Does NOT encode `EmoteProp*` parts! |
| `ReplicatedStorage.Boxing.FightStyles` | `37652 - 39025` | Fighting styles (`FS.LIST`, `FS.BY_ID`). |
| `ReplicatedStorage.Boxing.Entrances` | `39026 - 41025` | Ring entrance effects (`ent_smoke`, `ent_ground`, `ent_sky`, `ent_warp`, `ent_bolt`, `ent_heaven`).<br>- `Entrances.of(model)` (`40499-40525`): decodes `Player:GetAttribute("Look").entrance`.<br>- `Entrances.slotAt(char, elapsed, count)` (`40544-40562`).<br>- `Entrances.hide(model, hidden)` (`40582-40604`): sets `LocalTransparencyModifier = 1` on all `BasePart` descendants while hidden before entrance reveal. |

---

### B. `boxing_emote_prop_audit.txt` & `boxing_decompiled.txt` ? `PlayerScripts` Index

| Script Path | File & Line Range | Key Logic & Bug Root Causes |
| :--- | :--- | :--- |
| `PlayerScripts.BoxingClient` | `boxing_emote_prop_audit.txt: 5 - 1229` | Main client fighter loop (`PreSimulation` at `1006-1177`):<br>- `v219 = EmoteController.step(...)` (`1140`)<br>- `v220 = FightIntro.emote()` (`1141`)<br>- `v221 = v220 or v219` (`1142`)<br>- `EmoteController.tell(u8.model, v221)` (`1143`)<br>- Checks `u8.model:GetAttribute("EndPose")` (`1144`) and passes `v222.emote = Attribute` into `u8:step(p207, v222)`. |
| `PlayerScripts.CharacterMenu` | `boxing_emote_prop_audit.txt: 1230 - 7763` | Customization UI (`Locker`). Reads `LocalPlayer:GetAttribute("Look")`, `"Items"`, `"Trails"`, `"Titles"`, `"Pass_*"`, and calls `Net.fire("look", lookTbl)` and `Boxing.SetTag:FireServer(kind, id)`. |
| `PlayerScripts.ShopMenu` | `boxing_emote_prop_audit.txt: 7764 - 9258` | Shop & Pack UI. |
| `PlayerScripts.PackRip` | `boxing_emote_prop_audit.txt: 9259 - 11614` | Pack opening animation. |
| `PlayerScripts.ProfileMenu` | `boxing_emote_prop_audit.txt: 11615 - 12416` | 3D Profile Card (`PERFIL`). Reads `plr:GetAttribute("Look")`, `"Pose"`, `"NameColor"`, `"Title"`, and renders 3D boxer preview with `EmoteArt.model(poseId, colors)` (`11790`). |
| `PlayerScripts.Controllers.EmoteController` | `boxing_emote_prop_audit.txt: 18795 - 19327` | Emote wheel & 3D prop spawner (`19291-19325`):<br>- `EmoteController.tell(model, emoteId)` (`19271-19289`): sets `model:SetAttribute("Emote", v54)` and fires `Net.fire("emote", emoteId or "")`.<br>- `Heartbeat` loop (`19296-19324`): checks `child:GetAttribute("Emote")` for every `child` in `workspace.Fighters`. If `Poses.PROPS[Attribute]` exists, calls `Poses.addProp(child, Attribute, SCALE)` and `Poses.placeProp(i, v.prop, elapsed, SCALE, camPos)`. |
| `PlayerScripts.Controllers.FightIntro` | `boxing_emote_prop_audit.txt: 19328 - 19674` | Ring intro camera, entrance playback, and intro emote trigger:<br>- `FightIntro.now()` (`19364-19401`): returns `{ model = fighter, slot = idx, t = progress0to1, secs = elapsedInSlot }`.<br>- `FightIntro.emote()` (`19540-19555`): **ONLY returns `u29` (`Look.intro`) when `v35.model == LocalPlayer.Character`!** For opponents/peers, it returns `nil`, expecting the server to replicate `Emote` attribute (which the server blocks if unowned!). |
| `PlayerScripts.Controllers.OpponentSmoothing` | `boxing_os_latest.txt: 1 - 2074` | 60Hz remote fighter interpolation & puppet/body renderer:<br>- `buildPuppet(model)` (`204-397`): clones all `BasePart` children of remote fighters into `workspace.CurrentCamera`, connects `ChildAdded` -> `dirty = true`.<br>- `RenderStepped` (`1365-1872`): sets `i2.LocalTransparencyModifier = 1` on ALL `BasePart` children of remote fighters (`1733-1735`), and when in the ring (`u32[model] ~= nil`), calls `hideCopies(v247, true)` (`1675`).<br>- **Root cause of peer `"L"` prop invisibility**: `Poses.addProp` parents `EmoteProp*` parts directly into `fighterModel`, so `OpponentSmoothing` treats them as body parts of remote fighters and forces `LocalTransparencyModifier = 1` on them! |
| `PlayerScripts.GloveTrails` | `boxing_decompiled.txt: 33600 - 34016` | Punch trail controller (`CollectionService:GetTagged("GloveTrail")`):<br>- `Heartbeat` (`33722-34015`): enables `GloveTrail`, `TrailSparks`, `TrailSmoke` (`TrailExtras.step`), and `TrailArc` ONLY when `(v27.AssemblyLinearVelocity - Pelvis.AssemblyLinearVelocity).Magnitude > (v.Enabled and 18 or 30)` (`33794`).<br>- **Root cause of Replay trails missing**: during `LocalPlayer:GetAttribute("Replaying") == true`, replay fighter parts are `Anchored` and moved by `.CFrame` in slow-motion, so `AssemblyLinearVelocity` is `(0, 0, 0)` (magnitude `0 < 30`) and `GloveTrails` keeps all trails disabled! |
| `PlayerScripts.Controllers.FightFX` | `boxing_decompiled.txt: 46885 - 47864` | Ring focus, lighting, hit sounds, and hiding real fighters in `workspace.Fighters` during `LocalPlayer:GetAttribute("Replaying") == true` (`47683-47697`). |
| `PlayerScripts.Controllers.KoEffects` | `boxing_decompiled.txt: 48678 - 49065` | Listens to `Net.on("kofx", ...)` and steps active `KoFx` on `RenderStepped`. |

---

## 2. Quick Summary Table (See Full Game Sections 9?28 Below)

| Game / Script | Main Dump / Scan Files | Detailed Section & Notes |
| :--- | :--- | :--- |
| **Volleyball Legends** (`volleyball_unlock_all.lua`, `volleyball_hitbox.lua`) | `decompiled_UPDVolleyballLegends.lua`, `vbl_*.txt`, `vl_*.lua`, `decomp_*.lua` | See **Section 10**. Unlocks Balls, Score FX, Titles, Emotes + 3D Props/Sounds, Player Cards, Chat Bubbles, Jerseys, Win Cutscenes + P2P sync & Hitbox/Lead Feet suite. |
| `[ BACKROOMS ] Sidespin \| 8 Ball Pool & Sinuca` (`sidespin_unlock_all.lua`) | `sinuca_full_dump.txt`, `sinuca_guide_dump.txt`, `sinuca_bot_dump.txt` | See **Section 11**. Unlocks 46 Cues, 14 Tables, 10 3D Scenes, Insignias + P2P Sync + Full-Table Aim Guide Lines. |
| **Chess Duels** (`chessduels_unlock_all.lua`, `chess.lua`) | `chess_duels_dump.txt`, `new_game_scan.txt` | See **Section 12**. Unlocks 63 cosmetics, VIP + Depth-5 Analysis, 25 Medals + Chess AI solver (`Chess.Engine`). |
| **`[?]` Huss Valley** (`hussvalley_unlock_all.lua`) | `hussvalley_dump.txt`, `hussvalley_carry_mods.txt`, `knife_game_scan.txt` | See **Section 13**. Unlocks Knives, Special Rigs (Chains/Hoverboard/IceSkates), Kill FX, Emotes + 1:1 P2P Sync. |
| **Prime Dash** (`primedash_unlock_all.lua`) | `primedash_decompiled.txt`, `primedash_probe*.txt` | See **Section 14**. Unlocks 36+ Skins (including Studio/Test), 12 Colors, Punches, Trails, Emotes, 38 Medals, 25 Titles, 27 Banners + P2P Sync. |
| `[KEIS]` Jogo de Macaco (`keis_monkey_infinite_stamina.lua`) | `monkey_stamina_dump.txt` | See **Section 27**. |
| **Pixel Shift** (`pixel_shift_unlock_all.lua`) | `pixelshift_dump.txt` | See **Section 29**. |
| **Parque de Trampolim Ragdoll** (`trampoline_ragdoll_unlock_all.lua`) | `trampoline_ragdoll_dump.txt` | See **Section 30**. |

---

## 3. Towers of Fortune (`PlaceId: 108114331578868` | `GameId: 10773001670`)

### Main Dump Files
- **Original Full Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\capes_spin_game_dump.txt` (141,883 lines)
- **Updated Inventory / Kill FX / Win FX / Skin Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\towers_upd_dump.txt` (62,881 lines)
- **Private Full Script (Unlock All + 7 Custom GIF Capes + Vape V4 ? User Only, Unlisted on Site)**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\towers_unlock_all.lua` and `c:\Users\ydxvxd\.gemini\antigravity\scratch\towers_vape_private.lua` (mirrored to unlisted `script_vault/scripts/towers_vape_private.lua`)
- **Public Website Script (Unlock All + 7 Custom GIF Capes + P2P Sync ONLY ? No Vape V4)**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\towers_unlock_all.lua` (2,253 lines)
- **Sub-places**:
  - `[?] Towers of Fortune | ID: 108114331578868`

### Module Map & Line Numbers in `towers_upd_dump.txt` (and `capes_spin_game_dump.txt`)

| Module Path | `towers_upd_dump.txt` | `capes_spin_game_dump.txt` | Description & Key Functions |
| :--- | :--- | :--- | :--- |
| `ReplicatedStorage.MC.Config` | `2` | `74000?76000` | Master game config: `BLOCK = 3`, `TPS = 20`, `REACH = 3.5`, `BUILD_REACH = 4.5`, `DEATH_EFFECTS` (`103`), `Effects.kill` (14 kill effects at `254`), `Effects.win` (13 win effects at `255`), `ownsEffect(profile, kind, id)` (`281`), `SEASONS` (`716`), `capeVisible` (`781`), `PASSES` (`coins2x`, `fastspin`, `wool` at `818`), `Classes` (`1001`), `CapeRarity` (`1177`), `Capes` (`1207`), `CapeOrder` (37 capes at `1369`), `CapeChests` (`1370`), `LIMITEDS` (`galaxy`, `hacker`, `portal` at `1398`), `Items` (`1800?2283`). |
| `ReplicatedStorage.MC.Physics` | `2640` | `76200` | `attackStrength(ticks, speed)` (`2755`), `knockback(motion, onGround, power, dx, dz)` (`2780`). |
| `ReplicatedStorage.MC.Collision` | `4403` | `78000` | Voxel collision registry: `watch(folder)` (`4520`), `cellSolid(x, y, z)` (`4610`), `fluidAt(x, y, z)`. Watches `workspace.Map` and `workspace.MCLocal`. |
| `ReplicatedStorage.MC.Heads` | `4756` | ? | Hair styles (`Styles`, `Order`), `HairColors`, `EyeColors`, `headDefaults`, `headLook`, `setHead` for the `SKIN` tab. |
| `ReplicatedStorage.MC.Hair3D` | `5129` | ? | 3D procedural hair models (`ORDER`) for the `SKIN` tab. |
| `PlayerScripts.PoFClient` | `15489` | `99307` | Main client controller. Handles `MCRemotes` (`State`, `Profile`, `Boards`, `Chat`, `Fx`, `Action`, `Shop`, `Sync`), `fighters()` (`15837`), `targetCharacter()` (`15860`), `selectSlot(slot)` (`15989`), `attack()` (`16039`), `attackTarget(model)` (`16070`). |
| `PlayerScripts.PoFClient.Settings` | `17284` | `101102` | Client settings (`fov`, `sensitivity`, `musicVolume`, `sfx`, `victoryFx`, `binds`). |
| `PlayerScripts.PoFClient.Camera` | `17411` | `101230` | Custom scriptable camera (`MCCamera` at `RenderPriority.Camera.Value + 1`): `yaw`, `pitch`, `headYaw`, `headPitch`, `faceYaw`, `faceTarget`, `eye`, `look()`, `uiOpen`, `cursorFree`. |
| `PlayerScripts.PoFClient.Movement` | `18285` | `102100` | Custom 20Hz voxel movement controller (`MCMovement` at `RenderPriority.Camera.Value`): `Movement.state()` returns `u5` (`pos`, `onGround`, `fallDistance`, `sprinting`, `sneaking`), `Movement.feet()`, `Movement.freshSprint`, calls `ReplicatedStorage.Shared.Physics.PlayerPhysics.step(u5, input, world)` (`18940`). |
| `PlayerScripts.PoFClient.Chars` | `19308` | `103112` | Character rig tracker & renderer. `setCape(entry, capeId)` builds `MCCape` part welded to `Torso` with 6 `SurfaceGui` faces, `CapeGlow`, animated sprite frames, and `ParticleEmitter` (`CapeFx`). `Chars.swing(char)` plays arm swing animation. |
| `PlayerScripts.PoFClient.Sync` | `21600` | `105406` | Custom 20Hz buffer position/yaw/pitch/sneak replication (`MCRemotes.Sync`). |
| `PlayerScripts.PoFClient.Fx` | `21826` | `105632` | 2D billboard sprite particle engine & 3D projectile visuals. |
| `PlayerScripts.PoFClient.Blocks` | `26195` | `109990` | Voxel block placement & digging: `Blocks.setHeld(id, wool)` (`26350`), `placeable(cell)` (`26421`), `Blocks.placeCell(cell)` (`26881`, fires `MCRemotes.Action:FireServer("place", cell, Movement.feet())` and spawns instant client `Ghost` block in `workspace.MCLocal`), `Blocks.autoBridge` (`27049`). |
| `PlayerScripts.PoFClient.Ui` | `27000` | `110805` | Pixel UI framework (`Ui.modal`, `Ui.screen`, `Ui.button`, `Ui.panel`). |
| `PlayerScripts.PoFClient.Hud` | `29599` | `113133` | In-round hotbar, health hearts, `killFeed` (`30443`), `bigBlock` banners, notifications. |
| `PlayerScripts.PoFClient.LobbyUi` | `32399` | `115933` | Lobby HUD & modals: `setProfile` (`34975`), `openRoll` (`35224`), `fastspin` Skip Spin check (`profile.passes.fastspin == true`), `_inv` shared table (`invoke`, `listeners`, `toastErr` at `37597`), `openInventory` (`37609`), `openCapes` (`37613`), `H.invoke` & `H.profileListeners` (`39988`). |
| `PlayerScripts.PoFClient.Inventory` | `43068` | ? | 9-slot hotbar + armor slot inventory modal (`Inventory.open()`). Uses `MCRemotes.Action:FireServer("swap", slotA, slotB)`, `MCRemotes.Action:FireServer("equipSlot", slot)`, and `MCRemotes.Action:FireServer("dropSlot", slot, true)` ? all 3 work directly without opening the inventory GUI. |
| `PlayerScripts.PoFClient.Shop` | `46701` | `129988` | Full shop modal with 3D showcase (`buildShowcase` at `47984`), Game Passes section (`51737`), Capes carousel & chests (`52070`). |
| `PlayerScripts.PoFClient.Victory` | `52775` | `136061` | Post-round movement Victory Effects (`leaps`, `tide`, `blade`, `sandy`, `drake`, `storm`, `rift`, `comet`, `frost`, `chrono`). Reads `LocalPlayer:GetAttribute("WinFxPick")` or `LobbyUi.profile.winFx` (`56668`). |
| `PlayerScripts.PoFClient.DeathFx` | `57751` | ? | All 14 Kill Effects (`DeathFx.play(id, pos, victimModel)` at `59195`): `redstone`, `confetti`, `xp`, `petals`, `firework`, `tombstone`, `tnt`, `anvil`, `soul`, `frozen`, `lucky`, `lightning`, `ender`, `beacon`. |
| `PlayerScripts.PoFClient.WinFx` | `59398` | ? | Arena-wide Win Effects (`WinFx.play(id, winnerModel, opts)` at `59849`): `nightshift`, `anvilrain`, `clones`. |
| `PlayerScripts.PoFClient.InventoryUi` | `59866` | ? | New 4-tab Inventory modal (`CAPAS`, `KILL FX`, `WIN FX`, `SKIN`). Captures `local invoke = LobbyUi._inv.invoke` at module load (`59887`) and calls `invoke("equipCape", id)`, `invoke("equipFx", { kind = "kill" \| "win", id = id })`, `invoke("buyFx", { kind = ..., id = ... })`, and `invoke("setLook", tbl)`. |
| `PlayerScripts.PoFClient.Preview` | `61711` | ? | Full-screen 3D arena preview for Kill FX and Win FX (`Preview.open(kind, id, name, onBuy)` at `62465`). |

### Key Mechanics & Unlock Architecture
1. **Skip Spin (`fastspin`, Pass ID `2088242692`) & Custom Wool (`wool`)**:
   - Setting `LobbyUi.profile.passes.fastspin = true` and `LobbyUi.profile.passes.wool = true` (plus `LocalPlayer:SetAttribute("WoolPass", true)`) unlocks instant `"SKIP >>"` during class rolls and custom wool color picking.
2. **Unlock All 44 Capes (37 Base + 7 Custom Animated GIF Capes), 14 Kill FX (`14/14 OWNED`), 13 Win FX (`13/13 OWNED`), Skin (`setLook`), & Universal `ViewportFrame` Cape Renderer (`openRoll` / Classes / Shop / Inventory)**:
   - **Why `LobbyUi.openRoll` (`CLASSE ATUAL`) showed a blank dark-gray rectangle for the cape (`35489-35505`)**: `Chars.setCape` (`20102-20265`) creates `MCCape` with 6 `SurfaceGui` children (`Back`, `Front`, `Left`, `Right`, `Top`, `Bottom`), and `LobbyUi.openRoll` simply clones `LocalPlayer.Character` into its `ViewportFrame` (`Character:Clone().Parent = ViewportFrame`). In Roblox, `SurfaceGui` instances DO NOT render inside a `ViewportFrame` (which is why `Chars.mannequin` at `21226-21286` destroys the 6 `SurfaceGui`s and replaces them with 6 cropped `Texture` instances!). Our Section 7B universal `ViewportFrame` cape renderer hooks `PlayerGui` (`DescendantAdded` + `RenderStepped`) to automatically convert any `MCCape` inside a `ViewportFrame` from `SurfaceGui`s to 6 cropped `Texture` instances (setting both `TextureContent` and `Texture` URI string for custom GIF capes) and steps their frame animation at the cape's exact FPS (`10-14 FPS`).
   - **7 Custom Animated GIF Capes**: Packed into two `924x1020` (`capeScale = 6`, `132x102` per 6-face cell) sprite sheets (`script_vault/assets/custom_capes_4.png` and `script_vault/assets/custom_capes_5.png`, cached locally via `getcustomasset` as `ydx_tof_capes_4.png` and `ydx_tof_capes_5.png`) and hooked into `ReplicatedStorage.MC.Assets` (`capeAtlas`, `capeAtlasSize`, `capeOrigin`, `capeFrames`), `Config.Capes`, `Config.CapeOrder`, and `PoFClient.Chars` upvalues (`u83` `CapeFx` particles where `fx.colors` MUST be a Lua array of `Color3` values `{ Color3, Color3 }` and `fx.size` MUST be a `number` like `0.24`, NOT `ColorSequence`/`NumberSequence`, otherwise `Chars.setCape` crashes at `20233`/`20252` before parenting `MCCape` to `p86.model`!; `u84` `CapeGlow` emissive overlay; `u85` `capeFps`):
     1. `starlight_moon` (*"Starlight Moon"*, Mythic, 9 frames @ 10 FPS)
     2. `sakura_moon` (*"Moonlit Sakura"*, Mythic, 14 frames @ 10 FPS)
     3. `pastel_clouds` (*"Pastel Dawn"*, Legendary, 14 frames @ 10 FPS)
     4. `shenron_dragon` (*"Dragon God"*, Limited, 7 frames @ 10 FPS)
     5. `neon_cash` (*"Neon Cash"*, Limited, 15 frames @ 14 FPS)
     6. `nuclear_core` (*"Nuclear Core"*, Mythic, 14 frames @ 14 FPS)
     7. `phantom_grave` (*"Grave Phantom"*, Mythic, 24 frames @ 14 FPS)
   - `Config.ownsEffect(profile, kind, id)` (`281?305`) checks `profile.fxOwned[kind .. ":" .. id]` (and `"death:" .. id` for `"kill"`), falling back to `profile.effects[id] == true` only for `move == true` win effects.
   - Populating `profile.fxOwned["kill:" .. id] = true`, `profile.fxOwned["death:" .. id] = true`, `profile.fxOwned["win:" .. id] = true`, and `profile.effects[id] = true` for all 14 Kill FX and 13 Win FX ? plus hooking `Config.ownsEffect` to return `true` ? unlocks `14/14 OWNED` in `KILL FX` and `13/13 OWNED` in `WIN FX`.
   - Hooking `LobbyUi.invoke`, `LobbyUi.H.invoke`, `LobbyUi._inv.invoke`, AND patching `invoke` upvalues inside `InventoryUi`, `LobbyUi`, and `Shop` intercepts `"equipCape"`, `"equipFx"`, `"buyFx"`, `"setLook"`, `"buyPass"`, and `"pickWool"`, updating `profile.cape`, `profile.killFx`, `profile.winFx`, and `LocalPlayer:SetAttribute("WinFxPick", id)`, firing both `LobbyUi.H.profileListeners` and `LobbyUi._inv.listeners`, and saving persistently to `towers_saved_preset.json`.
   - In-game playback:?? `MCRemotes.Fx.OnClientEvent` for `"death"` + `"killfeed"` (when `killer == LocalPlayer.DisplayName`) triggers `DeathFx.play(selectedKillFx, pos, victimChar)` on every kill, and `"roundEnd"` (when `winner == LocalPlayer.DisplayName`) triggers `WinFx.play(selectedWinFx, LocalPlayer.Character)` for arena win effects (`nightshift`, `anvilrain`, `clones`) while `Victory` reads `LocalPlayer:GetAttribute("WinFxPick")` for the 10 movement win effects.
3. **20Hz Native In-Game P2P Cape Replication (`MCRemotes.Sync` Buffer Steganography)**:
   - Hooks `PoFClient.Sync.send` and `MCRemotes.Sync.OnClientEvent` (`21650?21735`) to encode `pitchMod = 50 + capeCode` (`51..95`, covering all 37 base capes + 7 custom GIF capes) into `pitchI % 100` and checksum `yawMod = (capeCode * 7 + 13) % 50` into `yawI % 50`, replicating equipped capes (including `"random"` rolled capes and custom GIF capes) between all script users in ~100ms.
4. **Official Vape V4 GUI (`AimAssist`, `AutoClicker`, `AutoMace`, `Backtrack`, `KillAura`, `Reach`, `Velocity`, `FakeLag`, `Fly AirWalk`, `NoFall`, `ESP`, `ThirdPerson`, `FastPlace`, `Scaffold`, `AutoOrganize`)**:
   - **Reach (Standalone Toggleable Module in `Combat -> Reach`)**: Overrides `Config.REACH` (`3.5` default -> `3.0m` to `8.0m` custom slider) for native manual Left-Clicks (`PoFClient.targetCharacter()`) and `AutoClicker`, with an optional **`Piercing (Through Walls)`** toggle that skips the `workspace.Map` wall raycast clamp so manual clicks and `AutoClicker` hit through solid blocks.
   - **KillAura (Custom `Reach` `3.0m?8.0m` + `Piercing (Through Walls)`)**: Automatically attacks enemies within custom `Reach` (`3.0m` to `8.0m`) with 20Hz silent rotation, 1.9+ cooldown or Spam CPS timing, and a **`Piercing (Through Walls)`** toggle (enabled by default; when enabled, attacks directly through walls/blocks via `MCRemotes.Action:FireServer("attack", target.model, target.aimUnit, sprintHit)`; when disabled, checks line-of-sight against `workspace.Map`).
   - **AimAssist**: Smoothly interpolates `Camera.yaw` and `Camera.pitch` toward the nearest valid enemy fighter (`Players` + `workspace.Bots`), with `Require Sword/Mace` enabled by default (`isHoldingSwordOrMace()`) so it never pulls the camera while bridging with blocks.
   - **AutoClicker (Left)**: Holds Left-Click (`MouseButton1`) to automatically swing/attack at 1.9+ full weapon charge (`(20 / speed * 0.92 - 0.5) / 20` seconds) or custom `Spam CPS` (`4?25 CPS`), while preserving normal block mining (`Blocks.startDig()`) when looking at a breakable block.
   - **AutoMace (Zero-Desync Server-Authoritative Launch & Slam + Multi-Run Safe)**: Keybind-triggered launch + slam module (`Combat -> AutoMace`).
     1. **Why blocking `TeleportN` (`fn()`) or losing `TeleportN`/`MotionRemote` across re-executions caused desync & broken launches**: On script re-execution, `_YDX_TOF_CLEANUP()` disconnected the previous run's `TeleportN` and `MotionRemote.OnClientEvent` wrapper connections after `c:Disable()` had already disabled the game's original connections, and `if not env._YDX_TOF_HOOKED_MOTION_FN` skipped reconnecting `MotionRemote.OnClientEvent` on the 2nd run ? leaving `MCRemotes.Motion` with 0 active listeners (so knockback, fireballs, and Wind Charge impulses stopped working even when `Velocity` was disabled!).
     2. **Solution**: `MotionRemote.OnClientEvent` and `installAntiRollbackOnCharacter` (`TeleportN`) now unconditionally reconnect their wrapper on every script execution (with direct fallbacks via `MovementMod.state()` / `MovementMod.teleportLocal` even if the original connection was disabled in an earlier run), and `selectHotbarSlot(slot, true)` bypasses the `0.05s` debounce when `AutoMace` switches to `wind_charge` and back to `mace`. `triggerAutoMaceLaunch` fires the real `wind_charge` downward when in hotbar AND enables `climbPhase` / `pendingLaunch` up to `targetPeakY` (`startFeet.Y + hBlocks`), while `TeleportN` always resyncs `v120.pos` and preserves `Camera.yaw` / `Camera.pitch`.
   - **NoFall (Zero-Desync In-Envelope `dy = 0` Ground Pulses + Silent Auto-MLG Clutch with `water_bucket` / `cobweb` / `slime_block` / `wind_charge`)**:
     1. **Why spawning `YDX_AirWalkPlatform` during `NoFall` caused floating ("voando bugado")**: Fractional `1/16`-block platform heights in `workspace.MCLocal` span two integer voxel cells in `Collision.addPart`, so `math.abs((cy + 1) - platTopY) > 0.15` mistook the platform's lower voxel cell for real map ground (`0.375 > 0.15`), trapping the player on mid-air platforms. `updateAirWalkPlatform` now strictly only spawns when `VapeConfig.Fly.enabled == true` (and `not autoMaceState.activeDive`), and `isOnRealMapGround` / `findRealGroundTopYBelow` require `> 1.15` blocks separation from `platTopY`.
     2. **Zero-Desync Fall Protection**: Never sends out-of-envelope `+36` stud spikes; instead sends in-envelope `dy = 0` (`onGround: false -> true` at identical `worldY`) pulses every `1.7` blocks of fall, cushions landing velocity (`vy >= -0.20`) within `1.65` blocks of real ground, and automatically executes `trySilentMlgClutch` when falling `>= 3.05` blocks within `2.25` blocks of the floor using `water_bucket`, `cobweb`, `slime_block`, or `wind_charge` (throwing a `wind_charge` downward `0.35?1.95` blocks before impact sets server `p86 = currentFeetY` and `p87 = 40` ticks of native 0-damage impulse grace).
   - **ESP (`ESP Box`, `ESP Corner`, `ESP Nametags`, `ESP Items [9 Slots]`)**: Renders a 2D ESP overlay (`YDX_TOF_ESP_Overlay`) with full 2D boxes + health bars (`ESP Box`), 8-segment corner brackets (`ESP Corner`), high-visibility scalable nametags (`Nametag Scale` `0.8x?3.0x`, showing Name, HP, Absorption, and Distance `[Xm]` at any range across the map), and a 9-slot enemy hotbar strip (`ESP Items (9 Slots)` + armor square on the left). Fixes blank `Assets.sprite` icons in `gethui()` / `CoreGui` (where `Assets.sprite` only sets `ImageLabel.ImageContent = u2.gui()` and leaves `ImageLabel.Image == ""`) by explicitly assigning `img.Image = "rbxassetid://" .. tostring(Assets.IDS.gui)` plus direct fallback resolution (`Config.WOOL_ICONS`, `Config.Items[id].image`, `Shared.Assets.get`, `Assets.rect`), wool color swatches, and micro tier badges. Populates enemy hotbars via **5 multi-source signals**: (1) Starting Class Kit pre-population from `model:GetAttribute("Class")` / `player:GetAttribute("Class")` -> `Config.Classes[classId].kit`, (2) instant `GetAttributeChangedSignal` hooks on `Held`, `HeldWool`, `Using`, `Armor`, `Class` + `HeldItem` child inspection, (3) live `workspace.Drops` tracking paired with `MCRemotes.Fx` `"pickup"` (`Fx("pickup", dropWorldPos, characterModel)`), (4) `MCRemotes.Fx` `"projSpawn"` (`ownerModel` + `arrow`/`bobber`/`wind_charge`/`ender_pearl`/`fire_charge`/`snowball`/`egg`), and (5) `MCRemotes.Fx` `"ate"`, `"placed"`, and `"totem"` events.
   - **ThirdPerson**: Unlocks Third Person camera view (`Render -> ThirdPerson`) inside rounds (`Camera.mode = 2` Back or `3` Front), patches the `u2.ThirdPersonDistance` upvalue inside `Camera.init` (`2?14` blocks), and supports `Ctrl+Scroll` / `Alt+Scroll` live zoom.
   - **FastPlace**: Removes the 0.20s right-click block/throwable delay (`PoFClient:16513`) by calling `Blocks.update(true)` + `Blocks.tryPlace()` (or firing `"use"` for throwables) at up to `60 CPS` while holding `MouseButton2`.
   - **Scaffold**: Automatically selects a solid block slot in `Hud.state.inv`, syncs `Blocks.setHeld(blockId, Hud.state.wool)`, and places blocks under `Movement.feet()` (including diagonal support neighbors, Keep-Y flat bridging, and jump towering) via `Blocks.placeCell(cell)`.
   - **AutoOrganize (`InvManager`)**: Runs silently in the background (`Inventory -> AutoOrganize`) without opening the inventory UI: automatically equips better chestplates (`diamond_chestplate` > `iron_chestplate` > `chain_chestplate`) via `MCRemotes.Action:FireServer("equipSlot", slot)`, drops worse duplicate swords/pickaxes/armor or custom trash items via `MCRemotes.Action:FireServer("dropSlot", slot, true)`, and swaps items into user-configured hotbar slots (`Sword Slot`, `Mace Slot`, `Apple / Heal Slot`, `Blocks Slot`, `Bow / Ranged Slot`, `Utility / Pearl Slot`, `Pickaxe Slot`) via `MCRemotes.Action:FireServer("swap", slotA, slotB)`.
   - **Vape V4 Focus-Stack Tooltip & Instant Auto-Save**: Focus-aware `addTooltip` stack restores parent `Module` tooltips immediately when leaving child `Bind` buttons or when `Bind` hides, suppresses `Dropdown` tooltips while expanded, and `vape:ScheduleSave()` auto-saves all module/slider/toggle/dropdown/bind/window changes after `0.15s`.


---

## 4. PING A PONG [UPD 1] (`PlaceId: 80454787540545` | `GameId: 10768996872`)

### Main Dump File
- **Path**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\pingapong_dump.txt` (63,846 lines, 80 scripts)
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\pingapong_unlock_all.lua` (mirrored in `script_vault/scripts/pingapong_unlock_all.lua`)
- **Sub-places**:
  - `PING A PONG [UPD 1] | ID: 80454787540545`
  - `AFK Lobby | ID: 101010704658437`
  - `PONG Dev | ID: 108891632460750`
  - `Map | ID: 118630959216600`

### Module & LocalScript Map in `pingapong_dump.txt`

| Script / Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- |
| `ReplicatedStorage.PongLegacy.Config` | `2744` | Master game config: `COSMETICS.cats` (`ballSkin` [30 base], `tableSkin` [26 tables], `batSkin`), `MASTERY_BALLS` (33 Mastery ball skins `M_<BAT>`), `VIP`, `BOOSTS`, `PASS`, `LEVEL_REWARDS`, `PROGRESS.maxSlots = 4`. |
| `ReplicatedStorage.PongLegacy.Abilities` | `4828` | All 33 Bats (`STYLES` / `BATS` from Common to Mythic & Secret: `PONG_GOD`, `MONARCH`, `SUNGOD`, `SPIRIT`, `PORTAL`, `LIGHTNING`, `TIME`, `GALAXY`, `PHOENIX`, `VOID`, `INFINITY`, `CYBER`, `KRAKEN`, etc.), `styleById`, `DEFAULT_STYLE = "WOODEN"`. |
| `ReplicatedStorage.PongLegacy.ShopView` | `11406` | Shop UI component. Reads `LocalPlayer:GetAttribute("VIP") == true or profile.vip == true` (`12341`), `LocalPlayer:GetAttribute("Boost_coins2x") == true`, `LocalPlayer:GetAttribute("Boost_xp2x") == true` (`12530`). |
| `ReplicatedStorage.PongLegacy.Titles` | `15196` | All 98+ Overhead Titles (`LIST`, `byId`, `byName`, including Secret, Mythic, `vip`, and Mastery titles `m_<bat>`). |
| `ReplicatedStorage.PongLegacy.TitleFx` | `16150` | Animated overhead title renderer (`TitleFx.build`, `TitleFx.byName`). |
| `ReplicatedStorage.PongLegacy.SkinView` | `19478` | 3D viewport previews of `PongLegacy.BallModels` and `PongLegacy.TableModels`. |
| `ReplicatedStorage.PongLegacy.Mastery` | `21136` | Bat Mastery definitions (`ENABLED = false` by default at `21140`, `STEPS`, `ballId("M_" .. id)`, `titleId("m_" .. lower(id))`). |
| `PlayerScripts.PongClient` | `21394` | Match gameplay controller & ball renderer (`workspace.PongClientFX.LocalBall`). |
| `PlayerScripts.MenuClient` | `31329` | Main Lobby & Locker UI (`MenuHUD`, `Page_locker`, 4 Bat Slots, Spin/Lucky Spin, `Remotes.GetProfile`, `Remotes.ProfileUpdate`, `Remotes.GachaSpin`, `Remotes.SelectSlot`, Fusion `Value` state `u9` & `u281`). Checks `LocalPlayer:GetAttribute("SkipRevealOwned")` & `LocalPlayer:GetAttribute("SkipRevealOn")` at `33057, 33082`. |
| `PlayerScripts.ExtrasClient` | `40108` | Codes, Target, and Mastery window (`ExtrasHUD.Win_mastery`). Checks `Mastery.ENABLED` and `profile.mastery[batId] = { s = 5, p = 10 }`. |
| `PlayerScripts.ProgressClient` | `48300` | Inventory window (`ProgressHUD.Win_inventory` for `ballSkin`, `tableSkin`, `title`), Season Pass (`Win_pass`), Daily Login, Levels, and Profile. Stores state in `u3` (`u3.profile`, `u3.listeners`, `u3.windows`) and calls `Remotes.Progress:InvokeServer("equip", cat, id)`. |
| `PlayerScripts.TitleTagClient` | `54012` | Watches `Character.Head.PongTag.Title:GetPropertyChangedSignal("Text")` on all characters in `workspace` and builds animated `TitleFx` inside `Head.PongTag.TitleFxHolder`. |
| `PlayerScripts.LoadoutBatViewer` | `54170` | 3D Bat preview in Locker (`LoadoutBatHUD`), driven by `LocalPlayer:GetAttribute("EquippedBat")` and `PongLegacy.BatModels`. |
| `PlayerScripts.MobileLoadout` | `55836` | Mobile 4-slot selector bar in `Page_locker`. |
| `PlayerScripts.SpectatorBalls` | `56394` | Renders balls on other live tables in `workspace.SpectatorBallsFX`. |
| `PlayerScripts.TrainingClient` | `56726` | Training room UI (`TrainingHUD`). Calls `Remotes.Training:InvokeServer("owned")` -> `{ ok = true, bats = { ... } }` and `Remotes.Training:InvokeServer("set", "bat", batId)`. |
| `PlayerScripts.SkinClient` | `57109` | 3D Ball & Table skin applier: watches `LocalPlayer:GetAttribute("Equip_ballSkin")` and `LocalPlayer:GetAttribute("Equip_tableSkin")` and replaces ball meshes from `PongLegacy.BallModels` (in `workspace.PongClientFX` & `workspace.SpectatorBallsFX`) and table meshes from `PongLegacy.TableModels` (in `workspace.Tables` & `workspace.Arena`). |
| `PlayerScripts.SkipRevealClient` | `59238` | Locker `"SKIP REVEAL: ON / OFF"` button. Checks `LocalPlayer:GetAttribute("SkipRevealOwned") == true` and fires `Remotes.SaveSettings:FireServer({ skipReveal = ... })`. |
| `PlayerScripts.BatPickClient` | `62838` | Pre-match Bat Pick screen (`BatPickHUD`) for 2v2 / Mayhem; reads `u1.styles` (`profile.styles`). |

### Key Mechanics & Unlock Architecture
1. **Mastery & All 63 Ball Skins (`30 Base + 33 Mastery`)**:
   - Setting `Mastery.ENABLED = true` and injecting all 33 `Config.MASTERY_BALLS` into `Config.COSMETICS.cats.ballSkin.items` and `byId` makes all 63 Ball Skins visible and equippable in the Inventory (`ProgressClient`), and unhiding `MenuHUD.Page_locker.MasteryBtn` enables the Mastery UI.
2. **Instant 3D Ball, Table, Bat & Overhead Title Rendering**:
   - `SkinClient` automatically swaps all 3D balls and 3D tables in `workspace` whenever `LocalPlayer:SetAttribute("Equip_ballSkin", id)` and `LocalPlayer:SetAttribute("Equip_tableSkin", id)` are updated.
   - `LoadoutBatViewer` automatically swaps the 3D Bat model in the Locker whenever `LocalPlayer:SetAttribute("EquippedBat", batId)` is updated.
   - `TitleTagClient` automatically builds the animated `TitleFx` in `Character.Head.PongTag.TitleFxHolder` whenever `Character.Head.PongTag.Title.Text` is set to `Titles.byId[id].name`.
3. **Skip Bat Reveal Without Gamepass**:
   - Forcing `LocalPlayer:SetAttribute("SkipRevealOwned", true)` and intercepting `Remotes.SaveSettings:FireServer({ skipReveal = ... })` to toggle `LocalPlayer:SetAttribute("SkipRevealOn", bool)` locally unlocks instant spin skipping in `MenuClient` without the Robux gamepass.

---

## 5. `[?STICKERS] Kontra` (`PlaceId: 87204735676240` | `GameId: 10764885410`)

### Main Dump Files
- **Hierarchy Scan**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\current_shooter_scan.txt`
- **Combat, Weapon, Bullet & Simulation Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\kontra_combat_dump.txt` (42,341 lines)
- **GameClient, Entities, Camera & Tattletale Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\kontra_gameclient_dump.txt` (19,184 lines)
- **Character & Weapon Controllers Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\kontra_controllers_dump.txt` (7,133 lines)
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\kontra_silent_aim.lua`

### Module & Script Map Across Kontra Dumps

| Dump File | Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- | :--- |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.WeaponConstructor` | `2` | Dispatches `ProcessCommand(char, weapon, inv, cmd, isReconcile, dt)` to weapon types (`GunWeapon.TickCommand`, `MeleeWeapon.TickCommand`). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.WeaponConstructor.Bullet` | `1043` | Raycast + rounded-box math hitbox solver (`Bullet.new` at `2499`), deterministic spread seed (`Bullet.SpreadSeed` at `1130`, `Bullet.SpreadOffset` at `1205`), penetration (`Penetration.TraceExit`). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.WeaponConstructor.Penetration` | `3134` | Wall penetration raycasting (`TraceExit`, material modifiers). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.WeaponConstructor.Types.GunWeapon` | `3407` | Gun firing pipeline: `ShotAt` (`3720`), `Fire` (`3760`), `TickCommand` (`4284`). Updates `weapon.RandomSeed = (Simulation.CommandCount + 1) % 65536` and calls `Simulation.Camera.BuildShotCFrame(Simulation, shotInfo)`. |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.WeaponConstructor.Types.MeleeWeapon` | `4645` | Knife/melee swing and backstab detection (`TickCommand`). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.Simulation` | `5159` | Character physics & movement simulation (`ProcessCommand`, `ParseCommandInputs` at `5313`). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.Simulation.Camera` | `6270` | `DecodeAngles(yaw16, pitch16)` (`6281`), `GetAimPunch(sim, timeOffset, includeRecoil)` (`6351`), `BuildShotCFrame(sim, shotInfo)` (`6429`). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.CharacterModel` | `10480` | 3D character rig & hitbox part builders (`Head`, `UpperTorso`, `LowerTorso`, limbs). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.DamageCalculation` | `14189` | Headshot/body damage & armor multipliers (`CalculateHit`). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.CommandCodec` | `14339` | Encodes/decodes tick commands (`Yaw` u16, `Pitch` u16, `Attack.Yaw`, `Attack.Pitch`, `Attack.When`, movement steps) for Blink networking. |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.Tick` | `15379` | Fixed-timestep engine (`Tick.OnTick` and `Tick.PostTick` priority queues). |
| `kontra_combat_dump.txt` | `ReplicatedStorage.Shared.Blink.Client` | `16077` | Blink network serializer/deserializer over `BLINK_RELIABLE_REMOTE` and `BLINK_UNRELIABLE_REMOTE`. |
| `kontra_combat_dump.txt` | `ReplicatedStorage.ClientModules.ClientModule` | `36549` | Main client bootstrapper; inside the `ReplicatedStorage.Handler` Actor VM, `debug.getupvalue(CameraInput.GetModule, 2)` holds the `u4` registry of all live initialized singletons. |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.Shared.TattleSeal` | `2` | Seal helper for `Tattletale`. |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.Entities` | `131` | Entity manager (`Entities.GetAllCategoryEntities("Character")`, `Entities.GetEntityFromCharacter`). |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.Entities.Character` | `1632` | Client Character entity wrapper (`Health`, `PredictedDead`, `Culled`, `HiddenApplied`, `Model`, `Simulation`, `Data.Team`). |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.CameraController` | `4426` | Camera manager (`ProcessFrame` at `PostTick Priority 3`, `LiveClear` line-of-sight wall check at `4666`, `GetMapAngles`). |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.CameraController.CameraInput` | `5378` | Raw yaw/pitch radians and `u16` map angles (`GetAngles`, `GetMapAngles`). Checks `if u16 ~= u22 or u17 ~= u23 then u7()` (`Tattletale.Hooked`). |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.PhysicsController` | `6242` | Anti-DEX / anti-tamper trap (`game:FindService("UGCValidationService")` crash trap). |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.Autofire` | `6299` | Built-in mobile autofire raycast helper. |
| `kontra_gameclient_dump.txt` | `ReplicatedStorage.GameClient.Tattletale` | `6842` | Luraph-obfuscated anti-cheat (`CheckCaller`, `Foreign`, `Hooked`, `CommandBuilt`, `CheckCommand`). |
| `kontra_controllers_dump.txt` | `ReplicatedStorage.GameClient.CharacterController` | `2` | Local character lifecycle (`ProcessPhysics` at `OnTick Priority 1, SubPriority 1`; `ProcessWeapon` at `Priority 1, SubPriority 2`; `ProcessPacket` at `Priority 1, SubPriority 999`). |
| `kontra_controllers_dump.txt` | `ReplicatedStorage.GameClient.CharacterController.CharacterInput` | `414` | `NoteFire` (`520`, records subtick `u17 = { When, Yaw, Pitch, RenderTime }`), `TakeAttack` (`545`), `BuildCommand` (`698`, reads `CameraController.GetMapAngles()` and seals via `Tattletale.CommandBuilt(cmd)`). |
| `kontra_controllers_dump.txt` | `ReplicatedStorage.GameClient.CharacterController.CharacterNetworking` | `1128` | `ProcessPacket` (`1211`, validates `Tattletale.CheckCommand(CurrentCommand)`), `FlushPacket` (`PostTick Priority 4`). |
| `kontra_controllers_dump.txt` | `ReplicatedStorage.GameClient.WeaponController` | `2315` | Client weapon state (`GetCurrentWeapon`, `GetKeyState`, `UpdateKeyState`). |
| `kontra_controllers_dump.txt` | `ReplicatedStorage.GameClient.WeaponController.WeaponInput` | `3675` | `GetCommandMap` (`WishFire`, `AltFire`, `Reload`, `Inspect`). |

### Key Mechanics & Silent Aim / ESP / NoRecoil / NoSpread Architecture
1. **Actor VM (`ReplicatedStorage.Handler`)**:
   - The entire client framework runs inside the `ReplicatedStorage.Handler` Actor VM. While UI (LinoriaLib + FOV `Drawing` circle + 2D ESP Box/Corner/Wall Chams) runs in the main executor thread, silent aim, NoRecoil, and NoSpread run inside the Actor VM via `run_on_actor(getactors()[1], ...)` and sync settings/enemy data via `ReplicatedStorage` attributes and `workspace.Characters`.
   - **Important**: `Loader` scrambles `ModuleScript` names and sets `v.Parent = nil` after startup (`ClientModule` is one of the 7 modules kept in `ReplicatedStorage`). To access live singletons (`CameraInput`, `CharacterInput`, `CharacterController`, `WeaponController`, `Entities`, `Tick`, `Bullet`, `Camera`, `SmokeCloud`, `GameConfiguration`), find the `GetModule` closure in `getgc(false)` inside the Actor VM (`debug.info(fn, "n") == "GetModule"`) and read its upvalue `2` (`u4` module registry).
2. **Server-Authoritative Command Pipeline (`ClientHitRegistration = false`)**:
   - The server re-simulates every shot from the encoded `Command` (`cmd.Yaw`, `cmd.Pitch`, and `cmd.Attack.Yaw`, `cmd.Attack.Pitch`).
   - `Simulation.Camera.BuildShotCFrame` constructs the shot ray from `eyePos = Simulation.Position + Vector3.new(0, Simulation.CameraOffset + Simulation.Height, 0)` and `CFrame.fromEulerAnglesYXZ(-Pitch + math.rad(punch.X), Yaw + math.rad(punch.Y), math.rad(punch.Z))` where `punch = Simulation.Camera.GetAimPunch(sim, (fraction - 1) * dt, true) * RecoilScale`.
   - Note that `GameConfiguration` uses `.Get(category, key)`, and weapon accuracy methods are `weapon:GetInaccuracy(sim)` and `weapon:GetSpread()`.
3. **Exact Lag-Compensated Hitbox Target & Jumping/Moving NoSpread Solver (`CustomRandomSeed = false`)**:
   - When the server receives `cmd.RenderTime` (`Entities.GetShotView()`), it rewinds the target using `Entities.GetStateAtTime(entity, renderTime)` and poses the character with `CharacterModel.Pose(model, bodyYaw, pos, yaw, pitch - rad(aimPunch), true, entity)`, where `Head` sits at `CFrame.new(0, 0.8, 0)` above `UpperTorso` (`Waist`). Using the target's live `Model.Head.CFrame.Position` (which is posed by `Entities.Step` at that exact `RenderTime`) and solving `eyePos = lerp(sim.TickStartEye, curEyePos, shotFraction)` gives the exact 3D vector the server traces against `SegmentRoundedBox` (`HX, HY, HZ + HeadRounding = 0.5`).
   - `Bullet.SpreadSeed(pitchRad, yawRad, weapon.RandomSeed)` quantizes `math.deg(pitchRad)` and `math.deg(yawRad)` into `0.5?` buckets (`math.floor(deg * 2) * 0.5`).
   - **Performance & Instant Shot Warning**: Calling `Bullet.SpreadSeed` (which runs an 80-round SHA-1 hash in Luau) inside a large nested grid (`37x37 = 1,369` iterations) or inside `CharacterInput.NoteFire` (which runs on the `MouseButton1` input thread!) causes severe input lag and causes `CharacterReconciliation` to re-run `ResimulateCommands` on server state packets!
   - **O(1) Direct Fixed-Point Solver**: Instead of brute-forcing a 2D grid, start at `(baseYaw, basePitch)`, run 3 fixed-point iterations (`candPitch = basePitch + atan(sy)`, `candYaw = baseYaw - atan(sx)/cosP`), and check only the `3x3` (`9` buckets) neighborhood around the converged angle ? **AND only solve on the exact tick where `weapon.Timer + dt >= weapon.FireDelay`** (never in `NoteFire` and never on cooldown ticks between shots). Furthermore, inside `ProxyCameraController.GetMapAngles()`, update `sim.Yaw, sim.Pitch` on the firing tick so `GunWeapon.Fire` -> `Bullet.new` on the client immediately traces the silent-aim headshot and triggers `DamagePrediction.Predict` (instant client headshot sound, blood, and ragdoll with 0ms ping delay!).
4. **Wall (Chams) + ESP Box + ESP Corner + Wallbang (`FogCulled` & `Bullet.ProbeWalls` Handling)**:
   - In `Entities.Character` (`kontra_gameclient_dump.txt: 2150`), when an enemy is behind a wall and server PVS marks `entity.FogCulled == true`, `ApplyCull` moves `PrimaryPart:PivotTo(entity.CFrame + Vector3.new(0, -1000000, 0))` and `Render` skips `CharacterModel.Pose(model, ...)` (`v138 = not v136 and not v137`), while `entity.Position`, `entity.BodyYaw`, `entity.Yaw`, and `entity.Pitch` remain at the enemy's real world coordinates!
   - When `entity.Culled == true`, simply calling `entity.PrimaryPart:PivotTo(entity.CFrame)` is **not** enough for accurate wallbang headshots because `CharacterModel.Pose` was skipped (`v138 == false`), leaving `Waist`/`Neck` joints un-posed. Calling `CharacterModel.Pose(entity.Model, entity.BodyYaw or entity.Yaw or 0, entity.Position, entity.Yaw or 0, (entity.Pitch or 0) - math.rad(entity.AimPunchAngle or 0), true, entity)` and `entity.PrimaryPart:PivotTo(entity.CFrame)` poses the 3D `Head` and `UpperTorso` at the exact server lag-compensated coordinates even when `FogCulled`!
   - **Wallbang Validation (`WallCheck = false`)**: When `WallCheck` is disabled, we can also use `Bullet.ProbeWalls(weapon.Data, eyePos, dir, { dist })` (`kontra_combat_dump.txt: 2965`) or target any enemy inside FOV regardless of walls, prioritizing visible targets first and penetrable wallbang targets (`ProbeWalls` damage `>= 1`) second, or all targets behind walls when `WallCheck` is off!
5. **Anti-Crash & `Tattletale`-Safe Execution**:
   - **Why `Tick.OnTick.Connect` Crashes**: `Tattletale` audits `Tick.OnTick.Functions()` and `Tick.PostTick.Functions()` every frame and crashes the client if any foreign function is registered in `Tick.OnTick` or `Tick.PostTick`.
   - **Solution**: Proxy `CameraController` in `CharacterInput.BuildCommand` (upvalue 3) and `CharacterInput.NoteFire` (upvalue 1), leaving `Tick.OnTick`, `Tick.PostTick`, and `CameraInput` 100% untouched.

---

## 6. Drain the Lake / Feed Grandpa Water (`PlaceId: 134148497865430` | `GameId: 10774938124`)

### Main Dump Files
- **Hierarchy Scan**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\canteen_game_scan.txt` (6,054 lines)
- **Core Modules & PlayerScripts Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\canteen_game_dump.txt` (13,472 lines)
- **Extra Client Scripts Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\canteen_extra_dump.txt` (1,590 lines)
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\drain_lake_unlock_all.lua`

### Module & Script Map in `canteen_game_dump.txt`

| Script / Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- |
| `ReplicatedStorage.Upgrades` | `2` | Upgrade formulas & `BOTTOMLESS_CAP = 1000000` (`192`). When `plr:GetAttribute("Bottomless") == true`, `Upgrades.stat(plr, tool, "capacity")` returns `1000000` (`200-201`). |
| `ReplicatedStorage.ClassConfig` | `315` | 9 Classes (`starter`, `pack_mule`, `beach_runner`, `bucket_brigade`, `firefighter`, `tub_titan`, `grandpas_favorite`, `treasure_hunter`, `lake_lord`), XP attributes `Stat_CXP_<id>`, `Class`, `ClassLevel`. |
| `ReplicatedStorage.ToolVersionsConfig` | `649` | Copper (`+10% Cap, +25% Coins`) & Golden (`+20% Cap, +50% Coins`) 3D Tool Skins. Reads `TV_Owned` (`"Spoon:Copper,Spoon:Golden,..."`) and `TV_<Tool>` (`"Base" \| "Copper" \| "Golden"`). |
| `ReplicatedStorage.ClassOutfits` | `957` | 3D character outfit properties (`Shirt`, `Pants`, `Face`, `BodyColors`, `accessories`) for each of the 9 classes. |
| `ReplicatedStorage.SkillTree` | `1299` | Hex skill tree nodes, branch definitions, and upgrade price calculations (`Remotes.Upgrade:InvokeServer(tab, track)`). |
| `ReplicatedStorage.ShopConfig` | `1731` | Shop cards & Robux perks (`Canteen` product `3728999625`, `hideWhen = "plr:Bottomless"` at `1796-1800`). |
| `ReplicatedStorage.Config.Tools` | `2296` | All 9 Tools: `Spoon`, `Glass`, `Buckets`, `Hose`, `Tub`, `Aquarium`, `Vacuum`, `SuperSoaker` (`displayName = "Hydro Gatling"`), and `Canteen` (`slot = 6, infinite = true, capacity = 1000000` at `2385`). |
| `ReplicatedStorage.Config.ToolViewmodels` | `2398` | First-person viewmodel offsets & animations (`ReplicatedStorage.Viewmodels.<Tool>` and `ReplicatedStorage.Viewmodels.Packs.<Copper\|Golden>.<Tool>`). |
| `ReplicatedStorage.Config.Monetization` | `3302` | Developer Products & Gamepasses (`Canteen` -> `perk = "Bottomless"`, `DoubleCoins`, `FastWalk`). |
| `ReplicatedStorage.Config.ToolWorld` | `3440` | Third-person equipped tool 3D model config (`Canteen` at `3470`). |
| `PlayerScripts.ToolController` | `3727` | Hotbar & tool equip handler (`Remotes.Equip:InvokeServer(toolKey)`). |
| `PlayerScripts.ViewmodelController` | `3937` | First-person 3D tool viewmodel renderer (`ViewmodelAPI:Invoke("setTool", toolKey)`). |
| `PlayerScripts.ScoopController` | `4986` | Lake water scooping (`Remotes.ScoopHold:FireServer(true, aimPoint)`). Checks `Carried < Capacity`. |
| `PlayerScripts.PourController` | `5688` | Pouring water into Grandpa at `workspace.Map.GrandpaArea.PourZone` (`Remotes.PourHold:FireServer(true)`). |
| `PlayerScripts.HoseController` | `6610` | Continuous fill/spray controller for `mode == "hold"` tools (`Hose`, `Vacuum`, `SuperSoaker`) via `Remotes.HoseState:FireServer(state, aimPt)`. |
| `PlayerScripts.ToolWorldClient` | `8857` | Attaches 3D tool models (including `Canteen` and `Copper`/`Golden` packs) to every player's character based on `plr:GetAttribute("Tool")` and `plr:GetAttribute("TV_" .. tool)`. |
| `PlayerScripts.StorageHud` | `9791` | Water storage bar UI. Displays `<Carried> / ?` whenever `Capacity >= 100000` (`9821`). |

### Key Mechanics & Bottomless Canteen / Infinite Water Unlock Architecture
1. **Bottomless Canteen (99 Robux -> Free)**:
   - Setting `LocalPlayer:SetAttribute("Bottomless", true)` and `LocalPlayer:SetAttribute("Capacity", 1000000)` (plus hooking `Upgrades.stat`) unlocks the `?` capacity HUD, hides the Robux shop card, and updates `DL_CanteenDisplay` pedestals (`Workspace.Map.Shop.CanteenDisplay`).
   - Creating a `Canteen` `Tool` instance in `LocalPlayer.Backpack` (`ToolKey = "Canteen"`, `TextureId = "rbxassetid://119526565823471"`) and adding `"Canteen"` to `OwnedTools` lets the player equip the 3D `Canteen` in First Person (`Viewmodel_Canteen`) and Third Person (`ToolWorld_Canteen`).
2. **True Server-Side Infinite Water Engine (Instant `Remotes.Scoop` + Camera-Locked Micro-Pour `Remotes.Pour`)**:
   - Even though `ScoopController` and `PourController` use slow hold events (`ScoopHold` and `PourHold`), the legacy `RemoteFunction` endpoints `Remotes.Scoop:InvokeServer(waterPt)` and `Remotes.Pour:InvokeServer()` are active on the server and execute **instantly in a single tick** (`Carried = full -> 0` in 1 call).
   - When the player holds `Canteen` (or any unlocked tool not yet owned on the server), the script proxies server equipment through the player's highest-capacity server-owned scoop tool (`Tub`/`Buckets`/`Glass`/`Spoon`) while keeping `LocalPlayer:GetAttribute("Tool")` locked to the chosen client tool.
   - Whenever server `Carried` reaches `>= 70%` of the server tool's real capacity while scooping at the lake, `performSilentMicroPour()` locks `CurrentCamera.CFrame`, micro-pivots `HumanoidRootPart.CFrame` to `PourZone` for `0.11s`, invokes `Remotes.Pour:InvokeServer()` to dump 100% of the water into Grandpa for real server Coins (`CoinsCents`), and restores `HumanoidRootPart.CFrame` ? giving true endless water capacity at the lake.

---

## 7. Punch The Mountain (`PTM`) (`PlaceId: 114314226204573` | `GameId: 10773740898`)

### Main Dump Files
- **Full Game Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\ptm_full_dump.txt` (69,553 lines)
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\roblox\scripts\ptm_script.lua` (also mirrored to `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\ptm_script.lua`)

### Module & Script Map in `ptm_full_dump.txt`

| Script / Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- |
| `ReplicatedStorage.PTM.Config` | `1298 - 5678` | Master game config: `Config.BOOST = { multiplier = 2, duration = 30, max = 120 }` (`1471`), `Config.power(lvl)` (`1743`, `1.5 ^ lvl`), `Config.radius(lvl)` (`1754`), `Config.reach(lvl)` (`1765`), `Config.intervalFor(player, lvl)` (`1776`), `Config.PlatformMods = { Mobile = { bag = 2, power = 1.25 } }` (`2332`), `Config.mod(player, kind)` (`2342`), `Config.bagCapacityFor(player, lvl)` (`2809`, returns `Config.INFINITE_BAG` when `PassInfiniteStorage == true`), `Config.Classes` (`2950+`), `Config.activeSlot(player)`. |
| `PlayerScripts.PTMClient` (`MiningClient` / `PunchClient`) | `5700 - 18500` | Main client punch & prediction engine (`PredictPunch`), `Remotes.PunchOut:FireServer(true)` (equips fists), `Remotes.Punch:FireServer(targetPart, hitPosition)`. |
| `PlayerScripts.ClassesClient` | `22400 - 23100` | Class rolling UI (`RollClass:InvokeServer(slot)`). Checks `LocalPlayer:GetAttribute("PassSkipReroll") == true` (`22734-22765`) to skip the 5.0s spin reel down to 0.3s, or `Remotes.RollClass:InvokeServer(slot)` can be invoked directly with 0.0s delay. |
| `PlayerScripts.SpiritEggUI` | `49118 - 51550` | Spirit Egg hatching UI & 3D `ViewportFrame` animation (`playHatch` at `50136`, `hatch` at `51367`). Reads `PassFastHatch`, `Config.FAST_HATCH`, `PassTripleHatch`, `TripleOff`, and calls `Remotes.Spirits:InvokeServer("Hatch", "Triple")`. |

### Key Mechanics & 10x Power / Infinite Storage / Instant Spin / Fast & Triple Hatch Architecture
1. **Server-Side `"Mobile"` Platform Multiplier (`+25%` Real Server Power & `2x` Real Server Bag Capacity)**:
   - Firing `ReplicatedStorage.PTM.Remotes.Platform:FireServer("Mobile")` sets `LocalPlayer:GetAttribute("Platform") = "Mobile"` on the server, permanently applying `Config.PlatformMods.Mobile = { bag = 2, power = 1.25 }`.
2. **Server-Side Auto-Chest Breaker (`2x` Real Server Power Boost for up to `120s`)**:
   - Breaking `"Chest"` parts inside `workspace.Mountain` activates `BoostUntil` (`+30s` per chest, stackable up to `120s`), multiplying real server punch power by `2x`.
3. **10x Power / Reach Hook + Auto-Punch Aura + Auto-Upgrade Power**:
   - Hooking `Config.power`, `Config.radius`, and `Config.reach` boosts client block prediction (`10x`) and punch reach (`45+` studs), while the Auto-Punch Aura fires `Remotes.Punch:FireServer(target, target.Position)` at the server's exact `Config.intervalFor` cooldown prioritizing `Chest`, `Core`, `Diamond` (`B8`/`C8`), `Gem` (`B5`/`C5`), `Obsidian` (`B7`/`C7`), and `Gold Ore` (`B4`/`C4`).
   - Automatically invokes `Remotes.BuyUpgrade:InvokeServer(upg)` for `"Power"`, `"Speed"`, `"Area"`, `"Bag"`, `"Crush"`, and `"Magnet"` as soon as cash is claimed so server `PowerLvl` (`1.5 ^ lvl`) snowballs exponentially.
4. **True Server-Side Infinite Storage (Global Drop Magnet + Micro-TP Auto-Crush + Auto-Cash Claim)**:
   - Sets `PassInfiniteStorage = true`, `PassInfiniteMagnet = true`, `PassAutoSell = true`, `PassSkipReroll = true`, `PassMaxUpgrade = true`, `PassAutoUpgrade = true` and hooks `Config.bagCapacityFor` to `Config.INFINITE_BAG` (`1e300`).
   - Every `0.25s`, teleports all `workspace.Drops` parts (`Owner == LocalPlayer.UserId` or unowned) to `HumanoidRootPart.CFrame` and triggers `firetouchinterest`.
   - Whenever server `Bag >= 65%` of real server capacity (or after `4.5s` with `Bag > 0`), micro-teleports to `CollectionService:GetTagged("SellPrompt")[1]` (`Crusher`) for `0.09s`, calls `fireproximityprompt`, and returns to `savedCf`. Whenever `CashReady > 0`, micro-teleports to `CollectionService:GetTagged("CashPrompt")[1]` (`CashMachine`), triggers `fireproximityprompt`, and returns to `savedCf`.
5. **Fast Hatch (`25x` Speed) & True Triple Hatch (`3x` Eggs)**:
   - Sets `PassFastHatch = true`, `PassTripleHatch = true`, `TripleOff = false` on `LocalPlayer` and sets `Config.FAST_HATCH = 25` (`SpiritEggUI` at `ptm_full_dump.txt: 49575-50163` divides all `playHatch` waits and tween durations by `Config.FAST_HATCH`, making the 4.5s egg hatch animation complete in `<0.15s`).
   - Hooks `ReplicatedStorage.PTM.Remotes.Spirits:InvokeServer("Hatch", "Triple")` via `__namecall` (`ptm_full_dump.txt: 51376`): when the server only returns 1 hatched spirit (because the player doesn't own the Robux pass on the server), the hook automatically performs 2 additional `Spirits:InvokeServer("Hatch")` calls spaced by the server's `0.52s` hatch cooldown and merges all 3 hatched spirits into `res.list`, so `SpiritEggUI` spawns both `SideEgg` viewports (`50299-50349`) and reveals all 3 real server-hatched spirits simultaneously. Also supports silent remote 3x hatching from anywhere on the mountain.



---

## 8. RIVALS (`PlaceId: 17625359962` / `117398147513099` | `GameId: 6035872082`)

### Main Dump Files
- **Core Modules, Controllers & ClientReplicatedClasses Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\rivals_core_dump.txt` (176,902 lines)
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\roblox\scripts\rivals_unlock_all.lua` (also mirrored to `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\rivals_unlock_all.lua`)

### Module & Script Map in `rivals_core_dump.txt`

| Script / Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- |
| `ReplicatedStorage.Modules.CosmeticLibrary` | `2 - 120` | Master cosmetic catalog (`CosmeticLibrary.Cosmetics`) & ownership functions (`OwnsCosmeticNormally`, `OwnsCosmeticUniversally`, `OwnsCosmeticForWeapon`, `OwnsCosmetic`, `OwnsCosmeticForSomething`). |
| `ReplicatedStorage.Modules.ItemLibrary` | `9856 - 9950` | Weapon & ViewModel catalog (`ItemLibrary.Items`, `ItemLibrary.ViewModels`). **Contains an anti-cheat metatable trap on `ItemLibrary.Items` (`9892-9924`)** that checks `getfenv(i)` for `hookfunction` and runs `while true do end`. Strip immediately via `setmetatable(ItemLibrary.Items, nil)`. |
| `ReplicatedStorage.Modules.PlayerDataUtility` | `17885 - 18120` | Weapon & cosmetic data structure helpers (`CosmeticInventory`, `WeaponInventory`, `EquippedEmotes`, `FavoritedCosmetics`). |
| `PlayerScripts.Controllers.PlayerDataController` | `19173 - 19400` | Client player data singleton (`PlayerDataController.CurrentData.Data` & `CurrentData:Replicate(key)`). |
| `PlayerScripts.Controllers.WrapController` | `27186 - 27450` | 3D surface wrap applicator (`WrapController:ApplyWrap(model, wrapTable, ...)`), including animated `WrapGroupObject` textures and `Inverted` wraps. |
| `PlayerScripts.Controllers.EmoteController` | `27919 - 28073` | Emote wheel & equip/use controller (`EquipEmote`, `UseEmoteByName`). |
| `PlayerScripts.Modules.UserInterface.Equipment` | `73238 - 78430` | Native Equipment & Customization UI (`FloatingModel` at `74905`, `FinisherPlayer` at `74441`, `EmotePlayer` at `74587`, `Customize.Cosmetics` at `77976`, `Customize.Options` at `78396`). |
| `PlayerScripts.Modules.ClientReplicatedClasses.ClientEntity` | `81678 - 82050` | Base entity class (`_PlayFinisher` at `81998`). |
| `PlayerScripts.Modules.ClientReplicatedClasses.ClientHumanoidEntity` | `82484 - 82666` | Humanoid entity class (`PlayEmote` at `82558`, `StopEmote`). |
| `PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter.FighterInterface` | `103619 - 104100` | Local fighter HUD & elimination handler (`EliminationEffect` at `103716`, `EquippedDisplay` at `105708`). |
| `PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter.ClientItem.ClientViewModel` | `118552 - 119654` | First-person & third-person weapon `ClientViewModel` constructor (`ClientViewModel.new` at `118587`, `_Setup`, `_UpdateWrap`, `Charm` attachment). |
| `PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter.ClientItem.ItemInterface.Scope` | `120750 - 120810` | Custom skin scope overlays (`Pixel Sniper`, `Keyper`, `Pixel Crossbow`). |
| `PlayerScripts.Modules.ItemTypes.Gun` | `125206 - 126122` | Gun client logic (`_ProjectileEffect` at `125745` checks `Projectiles:FindFirstChild(ViewModel.Name)` and applies `WrapController:ApplyWrap`). |
| `PlayerScripts.Modules.ViewModels.*` | `145376 - 176902` | Weapon/Skin-specific `ClientViewModel` subclasses (`BaseBow`, `Bow`, `Key Bow`, `Raven Bow`, `Compound Bow`, `Assault Rifle`, `AKEY-47`, etc.). |

### Key Mechanics & Native Unlock All Architecture
1. **Anti-Cheat Metatable Neutralization (`ItemLibrary.Items`)**:
   - `setmetatable(ItemLibrary.Items, nil)` and `setmetatable(ItemLibrary.ViewModels, nil)` must run immediately before indexing `ItemLibrary.Items` from an executor thread.
2. **100% Native Equipment UI & Emote Wheel Integration**:
   - Overrides `CosmeticLibrary.OwnsCosmeticNormally`, `OwnsCosmeticUniversally`, `OwnsCosmeticForWeapon`, `OwnsCosmetic`, and `OwnsCosmeticForSomething`, populates `PlayerDataController.CurrentData.Data.CosmeticInventory` with all `564` cosmetics (`205` Skins, `154` Wraps, `69` Charms, `47` Finishers, `89` Emotes), and populates `WeaponInventory` with all weapons from `ItemLibrary.Items`.
   - Intercepts `Remotes.Data.EquipCosmetic`, `FavoriteCosmetic`, `EquipEmote`, and `UseEmoteByName` via `__namecall` (plus `EmoteController.EquipEmote` / `UseEmoteByName`) to update `PlayerDataController.CurrentData.Data`, call `CurrentData:Replicate(...)`, persist selections to `rivals_saved_preset.json`, and hot-swap live equipped weapons in-hand.
3. **Live In-Game `ClientViewModel` & Subclass Redirection**:
   - Hooks `ClientViewModel.new` and all weapon-specific `PlayerScripts.Modules.ViewModels` constructors so when `LocalPlayer`'s weapon spawns with a custom Skin (e.g., `Key Bow` on `Bow`, or `AKEY-47` on `Assault Rifle`), it redirects to the Skin's dedicated `ViewModels` subclass (or base `ClientViewModel`), injects `Name = skinName`, `Wrap = wrapTbl`, and `Charm = charmTbl` into the serialized `p3` / `v6.Data` table, and automatically updates 3D models, animations, sounds, HUD icons, custom scopes, projectiles, wraps, and charms.

---

## 9. `[??]` Basketball Duels (`PlaceId: 134954408729617` | `GameId: 10773229738`)

### Active Scripts & Config Files
- **Full Script (Auto Green + Pro Bot + Unlock All + Rage Mode)**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\basketball_duels_unlock_auto_green.lua` (~2,830 lines; mirrored to `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\basketball_duels_unlock_auto_green.lua`).
- **UI-Only Reference Template**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\basketball_duels_gui_only.lua` (714 lines).
- **Persistent Preset**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\ydx_bball_preset.json`.

### Core Modules & Controllers (Inspected Live via Potassium MCP)
| Module / Controller Path | Key Functions, Signals & Attributes |
| :--- | :--- |
| `ReplicatedStorage.Iso.Profile` | `Profile.data`, `Profile.call(method, ...)` (`"hasInstantSpin"`, `"openAll"`, `"openPack"`, `"equipCosmetic"`), `Profile.changed:Fire(...)`. |
| `ReplicatedStorage.Iso.Cosmetics` | `Cosmetics.BY_ID`, `Cosmetics.BY_KIND` (`ball`, `scorefx`, `anim` ? 61 Balls, 44 ScoreFX, 18 Anim Packs), `Cosmetics.EQUIP_ATTR`, `Cosmetics.POOL_ATTR`, `Cosmetics.DEFAULT`, `Cosmetics.RANDOM`, `Cosmetics.PACKS`, `Cosmetics.resolve(plr, kind, round)`. |
| `ReplicatedStorage.Packages.Core` (`C_Data`) | `Core.GetController("C_Data") -> C_Data:GetReplica().Data` (`cosmetics.owned`, `cosmetics.equipped`, `passes.openAll`, `passes.instantSpin`, `Gamepasses.OpenAll`, `Gamepasses.InstantSpin`). |
| `ReplicatedStorage.Iso.Sim` & `Config` | `Sim.predictOwn(simState, own, inp, dt, ball)`, `Sim.holder(s)`, `Sim.manOf(s, me)`, `Sim.handPos(p)` (ball-hand coords for `stealOdds`), `Sim.greenWindow`, `Sim.freeRun`, `Config.HOOP`, `Config.play` (`contestFt = 8.6`, `range = 36`, `reach`, `oop`), `Court.isThree`, `Court.distHoop`. |
| `ReplicatedStorage.Iso.FX` & `Input` | `FX.court(simState)`, `FX.meter(pState, simState, isLocal)`, `FX.flash(ev)`, `Input.poll()`, `Input.touchUp("Shoot")`. |
| `PlayerGui.IsoLocker` | `Rolling` attribute + `Root.Skip` button (`Auto-Skip Spin Reel` via `firesignal`). |

### Key Mechanics & Architecture Notes
1. **Cosmetics & Passes Unlock + Rejoin Persistence**:
   - `syncReplicaData` patches both `C_Data:GetReplica().Data` and `Profile.data` (backing up original server tables in `BACKUP`), intercepts `Profile.call` (`hasInstantSpin`, `openAll`, `equipCosmetic`) and `Cosmetics.resolve` (local player only, supporting `@random` and `@default`), calls `checkInstant` in `getgc(false)` via `debug.info(fn, "n")`, and guards `EQUIP_ATTR` / `AnimPool` / `InMatch` / `MatchId` + `ydx_bball_preset.json` so equipped cosmetics auto-apply after rejoin.
2. **Precision Auto Green & Smart Auto Play Bot**:
   - **Important `C_IsoClient` Bug Fix**: The game calls `FX.meter(v805, simState, true)` with `isLocal = true` even when opponents/teammates gather shots; `FX.meter` hook strictly validates `pState.idx == authIdx` (`LiveOwn.idx` from `Sim.predictOwn`) so enemy shots never hijack `MyIdx` or freeze bot movement, and `FX.flash` ignores enemy flashes.
   - Bot uses `Sim.handPos(targetOpp)` + `0.16s` steal lunge, `blockAt` jump timing with airborne horizontal velocity braking (prevents sideways jump flyaways), shot-first `Sim.greenWindow` tolerances, `BotMem.holdFor` pass discipline, and chained `cross` (`b = 1/2/3`) / `hesi` -> `drive` bagwork.
3. **Rage Mode & Auto Green Timing (decompiled dumps in workspace)**:
   - **Dump Files**: `bb_Sim.txt` (197 KB), `bb_Config.txt`, `bb_C_IsoClient.txt` (278 KB), `bb_Bot.txt` (54 KB), `bb_Input.txt`, `bb_Court.txt`, `bb_FX.txt`, `bb_Abilities.txt`. Grade logs: `grades_log.txt`, `grades2_log.txt`..`grades5_log.txt`, `poll_log.txt`, `bots_live.txt`, `bot_cls.txt`.
   - `Sim.lua` `blockQuality` (`6053`): reads `me.mods.blocks/block/defense/chase/reach/assist`, `Config.play.bRad/bFull/dReach/blockMax/blockLate/handBlockLead`, `jumpT/jumpDur/blockLead`, `z`. `bestBlock` (`6157`) iterates opposing team. `gather2.jumped` + `g.t >= ground + jd/2 - handBlockLead` gate at `6566`.
   - `Sim.lua` `greenWindow` (`3468`), grade at `3675-3700`: `v576 = held / fill`, `FE = Config.FE = 0.8`, `v586 = (abs(v576-FE) - v577) * fill` -> `"LATE +6MS"`. `Config.play.contestFt` inflates contest against our OWN shot and shrinks greenWindow; Rage must NOT override `contestFt`/`reach`.
   - `C_IsoClient.lua:2773-2805`: `Input.poll()` result is sent, then `holdEnd.held` is rewritten from `FX.shown.t` (only if `<0.1s` old), else `gather.t`; then `u123:input(u81)` (the Bot) replaces input. `Input.lua:111` `shootUp` stamps `held = os.clock() - u5` (wall-clock ~6ms late).
   - `Bot.lua:526`: emits `{ t = "holdEnd", held = gather.t }`; `Bot.new` at `44` uses `setmetatable({}, Bot)`, so **`input` lives on the class `Bot.input`, not the instance** (getgc scan for instance `input` returns 0). Patch `Bot.input` directly. `RELEASE_COMP = 0.004` calibrated from live grades (LATE 6ms at 0 -> EARLY 17ms at 0.014).
   - Rage Mode: `applyRageMods` sets `mods.blocks/block/defense/chase/reach/assist=1`, `speed=2`, `stagger/ankle=0`, clears `stumble/ankleT/fall/buff.ankle`; `Config.play` overrides `bRad=22/bFull=18/dReach=40/blockMax=1/speed=4.2/accel=48/dHang=1.4/dJump=12/ankleTime=0`, all backed up & restored. Anti-fake waits for `gather.jumped` + `g.t >= ground + jd*0.45`, rejects `fake > 0` / `move.v == "hesi"`, with `RAGE.fakeUntil` lockout. Anti-ankle clears `stumble/fall/move/pend` before the early-return and counter-slides.

---

## 10. Volleyball Legends (`PlaceId: 73956553001240`)

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- **Combined Game Dump**: `decompiled_UPDVolleyballLegends.lua` (376,967 lines, ~11.19 MB) & Studio place `place 73956553001240 UPD Volleyball Legends.rbxl`.
- **Audits & Scans**: `vbl_infra_scan.txt` (~96 KB), `vbl_p2p_audit.txt` (~159 KB), `vbl_jersey_serve.txt` (~456 KB), `vbl_titles_mon.txt` (~129 KB), `vbl_nametag_jersey.txt` (~70 KB), `vbl_dump1..4.txt`, `vbl_wheel_debug.txt`.
- **Extracted Modules**: `vl_*.lua` (`vl_LeaderboardController.lua`, `vl_ScoreboardController.lua`, `vl_TeamSelectionController.lua`, `vl_PartyController.lua`, `vl_UI_Game_*.lua`, `vl_UI_PlayerInspect*.lua`, etc.) and `decomp_*.lua` (`decomp_BALL_BallController.lua`, `decomp_GC_ReplicatedFirst_Controllers_GameController_*.lua`, `decomp_RF_ReplicatedFirst_Controllers_*.lua` ? `StyleController`, `AbilityController`, `AnimationController`, `EmoteController`, `InventoryController`, `EffectController`, `PlayerCardController`, `ChatBubbleController`, etc.).
- **Active Scripts**:
  - `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\volleyball_unlock_all.lua` (~5,100 lines) + `volleyball_saved_preset.json`.
  - `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\volleyball_hitbox.lua` (4,920 lines) + `ydx_vbl_hitbox_config.json`.
  - `c:\Users\ydxvxd\.gemini\antigravity\scratch\volleyball_skip_spin.lua` (`33,935 B`).

### Key Mechanics & Architecture Notes
1. **Cosmetics Unlock All (213+ Balls, 185+ Score FX, 654+ Titles, 93+ Emotes, 123+ Cards, Chat Bubbles, Jerseys, Win Screens)**:
   - Hooks Knit (`Packages`) controllers (`InventoryController`, `BallController`, `EffectController`, `EmoteController`, `PlayerCardController`, `ChatBubbleController`, `JerseyController`, `GhostBall`) and reactive state.
   - `resolveActiveBallSkin` applies `LocalPlayer`'s custom ball skin only on local serve/ownership (`Game.ServingPlayer` / closest to spawn) to preserve P2P accuracy.
   - Client Emote Prop & Sound runner replays multi-phase unowned emotes (`StartAsset` `Action3`, `Main` `Action2`, `WalkAsset` `Action3`) + P2P sync.
   - `Gameplay_ForcedStyle`, `Gameplay_Style`, `Game_Style` attribute handling for Jerseys (`JerseyBack`/`JerseyFront` deduplication), `normalizeWheelSlots` (slots `1..8`), and Profile Inspect showcase overrides.
2. **Hitbox & Gameplay Suite (`volleyball_hitbox.lua`)**:
   - Expands ball query sphere while locking character move probe to center (`SphereDiameter`, `TrueSphereMode`, `BypassCanInteract`), plus Lead Feet air-slam, Jump-Snap ShiftLock, Spike Power (force-only), Inf TSH (force-only), `Modifier_BallSizeMultiplier`, `Special_Charge`, and `Special_SamuraiSheathed`. VFX only on `GameService.PointScore`; `IsOutOfBounds == true` never triggers VFX.
3. **Update Notifier & Toast UI**:
   - `volleyball_unlock_all.lua:4982` `LOCAL_VERSION` hardcoded; `CHECK_URL` = raw `version.json`, reads `data.scripts["volleyball-unlock"]`. Keep in sync with `script_vault/version.json` or a false "ATUALIZACAO DISPONIVEL" toast appears even via loader.
   - Toast rebuilt (commit `85d2fbf`): 384x84 card, `UICorner 12` + `ClipsDescendants=true` + `UIStroke`, signal dot, `Oswald` headline, `Gotham` subtitle, cyan version badge, `x` dismiss, 12s countdown bar. Verified live via `showUpdateToast` (`toast_check.txt`).

---

## 11. `[ BACKROOMS ] Sidespin | 8 Ball Pool & Sinuca` (`PlaceId: 99800377290157` | `GameId: 10771094670`)

### Main Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- **Full Game Dump**: `sinuca_full_dump.txt` (84,221 lines, ~2.62 MB)
- **Aim & Physics Guide Dump**: `sinuca_guide_dump.txt` (3,433 lines)
- **AI / Bot Dump**: `sinuca_bot_dump.txt` (3,333 lines)
- **Cue Animation Probe**: `sinuca_taco_animado.txt` (`8,193 B`)
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\sidespin_unlock_all.lua` (3,601 lines) + `sidespin_saved_preset.json`.

### Module Map
| Module / Script | File & Line Number | Key Mechanics |
| :--- | :--- | :--- |
| `Catalog`, `CueSkins`, `TableSkins`, `SceneSkins`, `Insignias` | `sinuca_full_dump.txt: 43, 1141, 2177, 2724, 3431` | Master catalogs for 46 Cues (Tacos), 14 Tables (Mesas), 10 3D Scenes, and Insignias/Badges. |
| `Progression`, `ProgressClient`, `CollectionUI`, `EfeitosUI` | `sinuca_full_dump.txt: 3843, 4219, 4658, 6522` | Inventory ownership/equip state & locker UI. |
| `Interface`, `MainMenu`, `TacadaCliente`, `Tacos`, `CueView`, `CueViewer` | `sinuca_full_dump.txt: 6744, 13205, 45725, 48251, 48869, 50697` | Menu, live shot execution, and 3D Cue rendering/previews. |
| `TableBuilder`, `TableMorph`, `SceneRuntime`, `Insignia`, `FunMode`, `FunClient`, `SinucaClient` | `sinuca_full_dump.txt: 51396, 57915, 60840, 63676, 64304, 66044, 75214` | Table/scene 3D morphing, fun modes, and match client. |
| `Config`, `ShotGuide`, `ShotMath`, `BallPhysics`, `AimAssist` | `sinuca_guide_dump.txt: 1, 445, 1285, 1680, 3125` | Table bounds, drag power (`DragPixelsForMaxPower = 220`), ball physics, and aim guide math. |
| `BotBrain`, `BotSkill`, `BallRules`, `MatchRules` | `sinuca_bot_dump.txt: 1, 1883, 2125, 2257` | Shot legality, ruleset (`KitchenOnly`, `BallInHand`, `OpeningRequired`), and AI logic. |

### Key Mechanics
- **Remotes & Attributes**: `ReplicatedStorage.Sinuca.Remotes` (`CueAction` RemoteEvent, `LobbyRequest` RemoteFunction, `LobbyChanged` RemoteEvent); attributes `EquippedCue`, `EquippedScene`, `BallInHand`, `KitchenOnly`, `OpeningRequired`, `AllStopped`, `MatchPhase`.
- Unlocks 46 Cues, 14 Tables, 10 3D Scenes, and Insignias with live 3D rendering, P2P sync, and full-table bounded trajectory lines (direct, glued/cluster carom fan, 2-ball combo, 1-rail bank & kick shots).

---

## 12. Chess Duels & Chess AI (`PlaceId: 89083628291452` | `GameId: 10773277140`)

### Dump Files & Active Scripts
- **Dumps in Potassium Workspace**: `chess_duels_dump.txt` (16,966 lines, `0.51 MB`), `new_game_scan.txt`.
- **Unlock All Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\chessduels_unlock_all.lua` (1,258 lines) + `chessduels_preset.json`.
- **Chess AI Engine Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\chess.lua` (1,524 lines ? Alpha-Beta + PVS + Zobrist TT + Null Move + LMR + Quiescence + Puzzle solver via `ReplicatedStorage.Chess.Engine` and `ChessRemotes.Action`).

### Module Map in `chess_duels_dump.txt`
| Module Path | Line Number | Description |
| :--- | :--- | :--- |
| `PlayerScripts.ChessClient` | `2` | Main client bootstrapper & view wiring. |
| `ChessClient.Collection`, `BoardView`, `GameView`, `HomeView` | `1482, 2135, 3967, 7184` | Shop/Inventory miniBoards, live board view, match replay (`apply`, `openPast`), home profile/leaderboard (`refreshProfile`, `setLeaderboard`). |
| `ChessClient.PlayerBar`, `ProfileCard`, `VipOffer`, `RewardPage` | `10945, 11976, 13288, 13741` | Captured piece icons (`setCaptured`), profile inspect card (`show`, `receive`), VIP offer & achievements. |
| `ChessClient.PieceFx`, `CaptureFx`, `BoardFx`, `Celebrate` | `14099, 14208, 14850, 15291` | Piece trails, capture FX, board effects, and win celebration FX. |
| `ReplicatedStorage.Chess.Cosmetics`, `Progression`, `Theme`, `Settings` | `15579, 16061, 16486, 16799` | Master catalogs (25 Boards, 9 Piece Sets, 5 Highlights, 7 Trails, 9 Captures, 8 Frames), VIP status, and 25 Medals. |

### Key Mechanics
- Hooks `Collection.miniBoard` thumbnail loops (`size == 96`) to eliminate hidden card Heartbeat lag, hooks `Collection.card` for native Equip & preset saving (`chessduels_preset.json`), proxies `ctx.Action:FireServer("equip", ...)` locally, and applies saved Trail/Capture/Frame/VIP/PieceSet across `HomeView`, `GameView`, `PlayerBar`, and `ProfileCard`.

---

## 13. `[?]` Huss Valley (`PlaceId: 107535308163741` | `GameId: 10764627709`)

### Main Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- **Core Weapons/Emotes/UI Dump**: `hussvalley_dump.txt` (17,747 lines, `0.49 MB`)
- **Special Rigs & Animations Dump**: `hussvalley_carry_mods.txt` (8,466 lines, `0.26 MB`)
- **Additional Scans & Probes**: `knife_game_scan.txt`, `hussvalley_dump2..10.txt`, `hussvalley_special_models.txt`, `hussvalley_modlist.txt`.
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\hussvalley_unlock_all.lua` (2,077 lines) + `hussvalley_saved_preset.json`.

### Module Map (`hussvalley_dump.txt` & `hussvalley_carry_mods.txt`)
| Module Path | Line Number | Description |
| :--- | :--- | :--- |
| `ReplicatedStorage.ChickenOrHero.Weapons.*` (`SkinCatalog`, `FantasySkinCatalog`, `ComedySkinCatalog`, `DaggerConfig`, `WeaponEffects`, `KnifeVFXSetup`, `KnifeDisplayRig`, `KnifeVisibility`, `DualWield`) | `hussvalley_dump.txt: 2 - 3001` | All knives, fantasy/comedy skins, dual-wield config, VFX setup & visibility rules. |
| `ReplicatedStorage.ChickenOrHero.Emotes.*` (`EmoteCatalog`, `EmotePlayback`, `EmoteSync`, `EmotePieces`, `EmoteVFX`) | `hussvalley_dump.txt: 3262 - 6652` | All emotes, looped/synced prop playback & VFX. |
| `ReplicatedStorage.ChickenOrHero.Presentation.*` & `ReplicatedStorage.HVUI.*` (`LocalLooks`, `EmoteWheelView`, `HVUI.State`, `MyKnives`, `MyEmotes`, `EmoteWheel`, `ArmoryShell`) | `hussvalley_dump.txt: 6994 - 11358` | Armory UI state, MyKnives/MyEmotes grids, and Emote Wheel. |
| `PlayerScripts.*` (`DaggerVisualClient`, `WeaponVFXClient`, `ArmoryClient`, `EmoteClient`, `EmoteVFXClient`, `UltimateEmoteButton`) | `hussvalley_dump.txt: 13138 - 17584` | Client armory & live 3D weapon/emote controllers. |
| `ClientBotKnife`, `CharacterClone`, `KnifeClipPreview`, `DaggerAnimation` | `hussvalley_carry_mods.txt: 1, 481, 906, 1145` | Bot knives, clone rigs, chains/hoverboard/ice skates special rigs. |

### Key Mechanics
- Patches `SkinCatalog`, `EmoteCatalog`, `HVUI_State`, intercepts `ArmoryEvent`/`EmoteEvent` via `__namecall` & `OnClientEvent`, enforces `EquippedKnife`, `DaggerEquipped`, `DaggerSkin`, `EmoteId`, `EmoteProp`, special carry rigs (chains/balls/hoverboard/ice skates), Mythic Kill FX & custom audio hits, with 1:1 P2P sync (`ydx_hv1_<JobId>`).

---

## 14. Prime Dash

### Main Dump Files & Active Script
- **Core Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\primedash_decompiled.txt` (26,403 lines, `0.79 MB`), plus `primedash_probe2.txt` (~672 KB), `primedash_probe3..4.txt`, `primedash_server_probe.txt`.
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\primedash_unlock_all.lua` (2,593 lines) + `primedash_saved_preset.json`.

### Module Map in `primedash_decompiled.txt`
| Module / Script Path | Line Number | Description |
| :--- | :--- | :--- |
| `ReplicatedStorage.ShopCatalog`, `SkinShopConfig`, `SkinRarity`, `TrailCatalog`, `PunchCatalog`, `EmoteCatalog`, `ProfileCatalog` | `2 - 798` | Shop crates, skins, rarities, trails, punches, emotes & profile medals/titles/banners. |
| `ReplicatedStorage.PunchSkinFx`, `SummerFX`, `TerrorFX`, `StumbleNameTagStyle`, `ShopPanel` | `2541 - 4292` | Hit/punch effects, nametag styles & shop panel controller. |
| `ReplicatedStorage.StumbleOriginal056Factory.*` (`CharacterCatalog`, `CharacterAppearance`, `OriginalMainMenu`, `OriginalPunch`, `OriginalDance`, `NetworkPresentation`) | `11759 - 16157` | Character skins (including Studio/Test skins), 12 skin colors, punches (`Water` 3D FX), dances & trail presentation. |
| `PlayerScripts.*` (`StumbleSkinsClient`, `Stumble056Client`, `PunchHitFxClient`, `ProfileClient`) | `16570 - 23779` | Client loadout enforcement, UI upvalue tables (`ProfileClient` `u74.me`), and FX handlers. |

### Key Mechanics
- Registers hidden Studio/Test skins into `CharacterCatalog`, patches `StumbleSkinsClient` upvalues & `ProfileClient` (`u74.me`), hooks `StumbleSkins` & `Profile.Request` RemoteFunctions via `__namecall`, and enforces `SG*` attributes (`SGOwnedSkins`, `SGCharacterVisual`, `SGCharacterColor`, `SGPunch`, `SGTrail`, `SGEmote`, `SGTag`, `SGBundlesOwned`) across lobby, profile & matches with floating `[K]` switcher & P2P sync.

---

## 15. Turbo Soccer / Blox League & Rocket League Sideswipe (`Wolvot`) (`PlaceIds: 101880234193261, 122784052290072, 134237737907091` | `GameId: 10767012496`)

### Dumps & Scripts
- **3D Car Soccer Dumps**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\turbosoccer_check.txt` (16,110 lines, `PlaceId: 101880234193261`): `MatchView` (`L6`), `MatchSession` (`L1868`), `CarModel` (`L5102`), `Loadout` (`L8890`), `Art` (`L9730`), `ReplicatedStorage.Shared.Items` (`L10001`).
- **2D Sideswipe (CSD) Dumps**: `roblox/dumps/sideswipe_dump.txt` (13,821 lines: `Car` `L1`, `Ball` `L2191`, `Arena` `L3920`, `World` `L4693`, `Match` `L6892`, `Hitbox` `L7339`, `Prediction` `L7639`, `Bot` `L8240`, `InputController` `L8636`, `RollInput` `L10176`, `SideswipeClient` `L10418`) and `roblox/dumps/sideswipe_trials.txt` (2,370 lines).
- **Active Scripts**:
  - `script_vault/scripts/wolvot_free.lua` (7,920 lines): Autonomous 3D Blox League / Turbo Soccer bot (`FastStates`, `Prediction`, `SimFolder.Const`, `FastPaths`, Anti-AFK, Post-Match Auto-Match).
  - `script_vault/scripts/wolvot_skin_changer.lua` (3,899 lines) + `wolvot_saved_preset.json` / `wolvot_garage_loadout.json`: Native Garage, Finishes & Inventory Unlocker (`Items.ofKind`, `MatchSession` `u49.looks`, `Garage.live`, `Progress.call` repair).
  - `script_vault/scripts/wolvot_2d.lua` (3,251 lines): Autonomous 2D Sideswipe bot + visual Skin Changer (`ReplicatedStorage.Sideswipe.Data`: `Antennas`, `Boosts`, `Shop`, `Toppers`, `Trails`, `Wheels`, `Wraps`, Goal Explosions) via `setSeat` + `setLocal` O(1) hot-swap.

---

## 16. Blade Ball (`PlaceId: 13772394625` | `GameId: 4777817887`)

### Main Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- `bladeball_dump1.txt` (11,524 lines) ? `ReplicatedStorage` module tree (`RequireProxy`, `ServerInfo`).
- `bladeball_dump2.txt` (33,583 lines) ? `Replion` `'Data'` keys & inventory dump.
- `bladeball_clientreplion.txt` (233 lines) ? `ClientReplion` metatable/API (`_insert`, `_clear`, `BeforeDestroy`).
- `bladeball_bac_inspect.txt` (17,879 lines) ? `ReplicatedFirst` controllers, `BaseUIS`, `OnFrame`, character abilities.
- `bladeball_bac_scripts2.txt` (358,435 lines, ~11.54 MB) ? `AntiFlingController`, `SpinWheelClient`, `Shared.*`, `Observers.*`.
- `bladeball_animate.txt` (`29,783 B`).
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\bladeball_unlock_all.lua` (1,469 lines).

### Key Mechanics
- Waits `workspace:GetAttribute("ClientModulesLoaded") == true`, resolves controllers via `LocalPlayer.PlayerScripts.ClientLoader.ControllerRunners.<Name>.Target`.
- Patches `Replion` `'Data'` & Shop/Emotes to unhide and unlock all Swords, Finishers, Sword Accessories, Animation Styles, Explosions, Emotes & Booths.
- Intercepts Equip & Emote remotes via `__namecall`, enforces `CurrentlyEquippedSword`, `ShowSwordAccessory`, `AnimationStyle`, `CurrentEmote` + 3D sword/finisher/explosion hooks + real-time 1:1 P2P sync via `ntfy.sh`.

---

## 17. `[AGENTS!]` Fearless Contract (`PlaceId: 126053292546368` | `GameId: 10768266283`)

### Active Script & Preset
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\fearless_contract_unlock_all.lua` (4,614 lines). The GUI is the v2 visual shell (640x420 window, sidebar, 3 tabs: Geral / Visual / Atalhos, toasts, responsive UIScale, keybind rebind), wrapped in `InitGuiV2()` to keep top-level locals under the compiler limit.
- **Persistent State**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\ydx_fearless_contract_unlock.json`.
- **Extra Dumps**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\fearless_extra_dump.txt` (kill/finisher/weapon/UI modules) and `fearless_cws.txt` (`Shared.Logic.ClientWeaponState`).

### Module Map in `fearless_extra_dump.txt` / `fearless_cws.txt`
| Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- |
| `ReplicatedStorage.Shared.Logic.ClientWeaponState` | `fearless_cws.txt: 158, 199, 243` | `canFire(state, now, phase, ammo)` (`158`), `wantsShot(fireMode, holding, pressed)` (`199`), `predictShot` (`243`): `v55 = 1 / fireRate`, `nextFireAt = max(nextFireAt + v55, now + v55 * 0.9)`, decrements magazine. |
| `PlayerScripts.Client.Controllers.Weapon` | `fearless_extra_dump.txt: 4985` | Weapon runtime: `fire()` (`6042`, sends `Remotes.Fire` at `6094`), `step()` (`6819`), `wantsShot` call (`7016`), `ClientWeaponState.canFire` call (`7029`), melee `Remotes.Melee` (`6497`). |
| `ReplicatedStorage.Shared.Logic.AutoFire` | `fearless_extra_dump.txt: 409` | Native auto-fire rules (`TIERS`, `rule`, `valid`, `step`). |
| `PlayerScripts.Client.Controllers.AutoFire` | `fearless_extra_dump.txt: 4625` | Native auto-fire controller; reads `ClientWeaponState.canFire` (`4963`). |
| `PlayerScripts.Client.Controllers.KillCelebration` | `fearless_extra_dump.txt: 7654` | `KillCelebration` OnClientEvent (`7691`): validates `weaponId`, `skinId`, `killCount`, `soundAssetId`, `bannerAssetId`; plays `Audio.killAsset` and presents the banner. |
| `PlayerScripts.Client.Controllers.FinisherFx` | `fearless_extra_dump.txt: 7731` | Kill finisher engine; listens to `KillFeed` OnClientEvent (`9228`), resolves `SkinModels.forWeapon(weaponId, skinId, killerSide, skinChroma)` (`9246-9257`) and plays the skin finisher (black hole, chain pit, wolf bite, trophy, etc.). |
| `ReplicatedStorage.Shared.Config.SkinsData` | `fearless_extra_dump.txt: 3845` | Returns `{ all, byId, byWeapon, standardByWeapon }`; each skin has `killBannerAssetId`, `killBannerPath`, `hasCustomBanner`, `hasCustomSFX`, `killSounds[]`. |
| `ReplicatedStorage.Shared.Logic.KillPresentation` / `KillBannerAnim` / `FinisherHold` | `fearless_extra_dump.txt: 1, 20, 311` | Banner presentation state, banner animation sampler, finisher hold/closing math. |
| `PlayerScripts.Client.Controllers.FinisherPoseClient` | `fearless_extra_dump.txt: 9402` | Manual finisher pose camera; fires `Remotes.FinisherPose` (`9511`, `9532`). |
| `PlayerScripts.TacticalUI.KillBanner` | `fearless_extra_dump.txt: 10727` | Kill banner UI rendering. |

### Key Mechanics & Attributes
- Unlocks and equips **21 Weapons'** skins + color variants, **14 Gun Buddies** (including Radiant & Riot Buddy, 99 equip limit), **10 Agents** + **Agent Mastery Lvl 30** (all 6 stages, poses, lore BGs, Lv4 borders, trackers), **46+ Player Cards + Level 500 Border**, **38 Sprays** (including Admin HSR Sprays + mid-round cast), and **42+ Titles** (VCT Madrid Winner, Champion 2021).
- Enforces live first-person viewmodels, animations, SFX, kill banners, and finishers via safe table unfreeze, thread identity wrappers, and attributes (`Agent`, `EquippedWeaponId`, `EquippedSkinId`, `EquippedBuddyId`, `PlayerCardId`, `FinisherPoseAt`, `Side`, `HitboxRig`).
- **Skin Kill FX / Finisher**: `_G.YDX_FC_REMOTE_TRANSFORMERS.KillCelebration` and `.KillFeed` rewrite the payload's `skinId` (plus `bannerAssetId` and a random `killSounds[]` entry) only when the killer is `LocalPlayer.UserId`; `FinisherFx` then resolves the locally equipped skin model instead of the server default. The connection wrapper was extended to forward extra event args (`userId`) to transformers.
- **Rapid Fire**: `Shared.Logic.ClientWeaponState` is unfrozen and `wantsShot` forced true while holding (all fire modes become auto), `canFire` overridden with a `45 ms` local gate while magazine/reload allow, and `predictShot` records the last shot time. True originals are kept in `_G.YDX_FC_PERF_ORIG` and restored by `_G.YDX_FC_UNLOCK_CLEANUP`.
- **Aimbot & Triggerbot**: `Aimbot` lerps `workspace.CurrentCamera.CFrame` toward the FOV target on a `RenderStep` bound at `Camera + 60` (`AimbotSmoothing` 0.02-0.6); `TriggerBot` gates `wantsShot` on a crosshair raycast (`TriggerRange` 20-500 studs) against `GetEnemyModels()`. Both are exposed as toggles on the COMBAT page plus a generic `MakeSlider` (FOV radius, aimbot smoothness).
- **Silent Aim hardening**: target points are now velocity-led by `Player:GetNetworkPing() / 2` (`LeadPosition`, clamped 15-250 ms, 80 studs/s cap), and multi-pellet / alt-fire weapons prefer the upper-torso point before the head so shotgun spread still lands. Direction is still solved from the exact `payload.origin` with `SolveNoSpreadRecoilDir`.
- **Aimbot accuracy**: `GetBestSilentAimTarget(origin, preferBody, forceWall, noLead)` - the aimbot calls it with `forceWall = true` (never pulls through cover, regardless of the WallCheck toggle) and `noLead = true` (crosshair sits exactly on the target). `CollectTargetPoints` now overrides the hitbox head center with the real `Head` part position, so the crosshair lands on the visible head.
- **Minimap Enemy ESP**: `PlayerScripts.TacticalUI.Minimap` renders 440x440 dots inside `TacticalUI.Frame.Canvas...2.1`; enemy dots are gated by `inSight` in `updateRadar`. The script keeps its own dot pool, resolves the 440x440 container once, converts each enemy `HumanoidRootPart` position with `Shared.Config.Maps.toMinimap(Maps.current().minimap, x, z)`, and draws red 7px dots every 0.1s on Heartbeat (through walls, independent of the game radar).
- **Chams wall integrity**: hidden enemies now use outline-only chams (`FillTransparency = 1`, red outline `0.05`); visible enemies keep the green fill (`0.78`). The wall in front of a hidden enemy stays visually intact instead of looking erased by the body glow.
- **Silent Aim accuracy pass**: silent aim now uses the Hitbox.boxes centers (the server hitbox), while only the aimbot uses the real `Head` part (`CollectTargetPoints(..., realHead)`). Velocity lead was removed (the server rewinds to `shotTime`, so leading overshoots), and `SolveNoSpreadRecoilDir` is forced for silent aim even with No-Recoil off, with 5 fixed-point iterations instead of 3.
- **Minimap ESP layering**: dots live in a dedicated `YDX_MiniEspLayer` Frame (`ZIndex = 1000`, dots `1001`) inside the 440x440 minimap container, above the map image and the game's markers.
- **Stretched resolution**: every ESP entry holder is resized to `workspace.CurrentCamera.ViewportSize` each frame instead of relying on the ScreenGui's inherited size, keeping boxes aligned under non-native aspect ratios. The FOV ring is also hidden while the menu is open.

---

## 18. `FRAMEBREAK [NEW UPDATE]` (`PlaceId: 98647300128103` | `GameId: 10769902948`)

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- **Hierarchy & Attributes Scan**: `current_unlock_game_scan.txt` (`49,235 B` ? `ArenaId`, `BPState`).
- **Cosmetics & Controllers Dump**: `framebreak_cosmetics_dump.txt` (46,414 lines, `1.45 MB`).

### Module Map in `framebreak_cosmetics_dump.txt`
| Module / Controller Path | Line Number | Description |
| :--- | :--- | :--- |
| `ReplicatedStorage.Shared.Cosmetics`, `GunWraps`, `Contrails`, `HeroStyles`, `HeroDresser`, `LockerFilter`, `CosmeticFx`, `HeldItemModel`, `ReferenceSkin`, `SkinMotion`, `BattlePassConfig`, `BattlePassManifest` | `2 - 10528` | Master cosmetic tables, gun wraps, contrails, hero styles, held item models, and battle pass manifest. |
| `PlayerScripts.ClientMain`, `OwnerBodyBootstrap`, `ReferenceSkinAnimator`, `PickaxeMotionFx` | `11770 - 13084` | Client bootstrapper, reference skin & pickaxe motion FX. |
| `PlayerScripts.Controllers.*` (`LobbyScreens`, `LobbyController`, `LobbyLook`, `LobbyAvatarDisplay`, `LockerStage`, `LockerPresentation`, `LockerPreview`, `HeldItemLooks`, `HeldItemFx`, `GunWrapFx`, `SkinMotionFx`, `CosmeticFxGuard`, `HeroEditor`, `CustomSkinController`, `BattlePassScreen`, `EmoteController`, `OwnerBodyClient`) | `13306 - 41853+` | Locker presentation, preview thumbnails, held-item & gun-wrap FX, `CustomSkinController`, `BattlePassScreen`, and `EmoteController`. |

---

## 19. Murder Duels / Flick Shot 360 (`PlaceId: 120851538706364` | `GameId: 9561553764`)

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- `murder_duels_decompile.txt` (14,416 lines) ? `ReplicatedStorage.Extensions.TargetSelector`, match/weapon extensions.
- `murder_duels_catalog_probe.txt` (14,392 lines) ? `Remotes.ItemIndex:InvokeServer("Catalog")` (251+ items, crates, finishers).
- `murder_duels_event_controllers.txt` (14,333 lines) ? `ReapersListController` (`L1`), `HalloweenWheelController` (`L967`), `ShopController` (`L5583`), `FourthOfJulyController` (`L12432`), `Fl8meyController` (`L13477`).
- `murder_duels_icons_emotes_probe.txt` (8,059 lines) ? Player/Character attributes & icons.
- `murder_duels_emotewheel.txt` (1,193 lines), `murder_duels_cam.txt`, `murder_duels_char_scripts.txt`, `murder_duels_unlock_probe.txt`.
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\flick_shot.lua` (2,131 lines) + `ydx_murder_duels_state.json`.

### Key Mechanics
- **Unlock All**: Reads live catalogs from `Remotes.ItemIndex:InvokeServer("Catalog")`, `SeasonPassCatalog.Projection`, `PackCatalog`, `CaseFillerPools`, and `HalloweenWheelState`; unlocks all Knives, Revolvers, Finishers, Emotes (`EmoteCatalog`/`EmoteClient`), and Abilities (`AbilityCatalog`), enforcing `KnifeSkin`, `KnifeFinisher`, `RevolverFinisher`, `KnifeIcon`, `KnifeRarity`, and `OwnedEmotes` in-match.
- **Flick Shot 360**: Humanized smooth ease-out flick (`FlickTimeMs`, `ReturnTimeMs`) bridging `ThirdPerson.PublishEye`, `SmokeOcclusion`, `Destructibles`, `MatchSide`, `Decoy`, `PredictedHealth`, `Reflecting`, and `InputMap.tap("Attack")`.

---

## 20. BMX LIFE (`PlaceId: 74239662143166`)

### Main Dump & Active Script
- **Full Shared Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\bmx_life_dump.txt` (88,122 lines, ~2.51 MB).
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\bmx_life_unlock_all.lua` (949 lines).

### Module Map in `bmx_life_dump.txt`
| Module Path | Line Number | Description |
| :--- | :--- | :--- |
| `ReplicatedStorage.Shared.BikeConfig`, `BikeRig`, `Ragdoll`, `Economy`, `BikeCatalog` | `2556, 3654, 3741, 3859, 4921` | Master catalog (`BikeCatalog.list`, `.get`, `.config`, `.multiplierCap`), BMX / MTB / E-Bike / Scooter / Skateboard stats. |
| `Shared.GrindRails`, `Decals`, `BikePaint`, `Monetization`, `Wraps`, `Underglow`, `GroundTricks` | `8753, 9088, 9102, 12392, 13988, 27135, 28952` | Paint, decals, wraps, underglow, passes & trick scoring. |

### Key Mechanics
- Remotes: `ShopRemotes.Equip`, `BikeRemotes.RequestBike`; client state: `PlayerScripts.Client.BikeState`, `BikePreviews`, `workspace.Bikes`.
- Unlocks Shop/Depot UI vehicles, Passes & Wraps (`Passes`, `OwnedBikes`, `EquippedBike`, `BikeId`, `Mounted`) and morphs live 3D vehicle models + applies real vehicle physics/stats.

---

## 21. Kart Racing (`PlaceId: 80562843988763` | `GameId: 10775131515`)

### Dumps & Active Script
- **Combined Decompile**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\roblox\dumps\kart_decompiled.txt` (39,281 lines):
  - `ReplicatedStorage`: `Karts_Config` (`754`), `Race_Config` (`1721`), `Race_Tracks` (`4472`), `Race_Turns` (`6733`), `Race_Lines` (`6933`), `Race_LineData` (`7863`), `Race_Keybinds` (`27832`), `Race_HotLap` (`28937`).
  - `PlayerScripts`: `KartClient` (`29208`), `KartDrive` (`29375`), `KartHUD` (`31235`), `KartCamera` (`33170`), `RaceClient` (`33881`), `RaceState` (`35484`), `GhostCar` (`36655`), `GhostRival` (`37296`), `NosClient` (`38167`).
- **Individual Dumps in Potassium Workspace**: `kart_RS_*.lua` (`kart_RS_LineData.lua`, `kart_RS_Sim.lua`, `kart_RS_BlackMarket.lua`, `kart_RS_CosGear.lua`, `kart_RS_Pass.lua`, etc.) and `kart_PS_*.lua` (`kart_PS_KartDrive.lua`, `kart_PS_KartVisuals.lua`, `kart_PS_Customize.lua`, etc.).
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\kart_autodrive.lua` (1,833 lines) + `ydx_kart_autodrive_config.json`.

### Key Mechanics
- Uses `Race.Lines` + `Race.LineData` + `Lines.profile` backward-integrated braking + Pure-Pursuit lookahead + opponent overtaking + auto NOS; hooks `KartDrive.sim.stats` & `Karts.Sim` for Grip/Speed/Accel/Brake multipliers, 81C optimal tyre warmth (`tempGrip` + `warmSteer`), zero off-road drag, and zero kerb penalty.

---

## 22. UGC Car Dealership / Assetto Game (`PlaceId: 96127053354886` | `GameId: 9648966375`)

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
- `car_game_dump.txt` (1,103,637 lines, ~57.21 MB) ? full ReplicatedStorage / PlayerGui / PlayerScripts tree (`ProfileStore`, `conch_standalone`).
- `car_game_scripts.txt` (519,170 lines, ~21.56 MB) ? `PlayerScripts.Main`, `LiveryClient`, `PartClient`, UI scripts.
- `car_game_core.txt` (13,965 lines, `0.37 MB`):
  - `PlayerScripts.Main` (`L2`), `DealershipController` (`L55`), `GarageMenuController` (`L1534`), `AdminController` (`L1722`), `ConchController` (`L1747`), `VehicleInfoClient` (`L2027`), `DealershipData` (`L2671`), `DealershipCatalog` (`L3013`), `DealershipConfirm` (`L4966`), `DealershipPreview` (`L5126`), `GarageCore` (`L6325`), `GarageCarLoader` (`L7486`), `GarageUI` (`L8025`), `GarageAvailability` (`L8848`), `VehicleSource` (`L9332`), `VehicleCapabilities` (`L9496`), `AdminGamePanel` (`L9582`).
- `car_game_scan.txt`, `car_game_spawn.txt`, `car_game_tree.txt`.

---

## 23. Luta de Asas (Air Combat)

### Main Dump & Active Script
- **Full Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\luta_asas_dump.txt` (56,717 lines, `1.70 MB`):
  - `ReplicatedStorage.__AvRend` (`L302`), `Moduli.AvioniPodaci` (`L2396`), `Svet` (`L4830`), `Statusi` (`L4924`), `Balans` (`L5163`), `Oruzje` (`L5334`), `Progres` (`L6944`), `LetModel` (`L7409`), `Prodavnica` (`L7866`), `Kamuflaze` (`L8561`), `Crates` (`L8896`), `NivoiAviona` (`L9228`).
  - `PlayerScripts.Klijent` (`L9720`), `UI` (`L12556`), `Kamera` (`L13826`), `Efekti` (`L14116`), `Paljba` (`L15207`), `HUD` (`L17222`), `Kontrole` (`L20215`), `Elise` (`L20689`), `Meni` (`L31628`).
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\luta_asas_unlock_all.lua` (1,514 lines).

### Key Mechanics
- Unlocks all 44 aircraft in the Hangar UI (`StudioSve`, `Avioni` attributes), caches 3D plane models via `Dogadjaji.Pregled`, morphs/spawns any plane with its real flight physics, propellers (`Elise`), camo (`KamoIzbor`), and weapons by intercepting `Dogadjaji.Leti`, `AvionSpreman`, `Ispali`, and `Pogodak`, plus NoOverheat, InfiniteAmmo, and AimAssist.

---

## 24. Roll a Username (`PlaceId: 92988546226876` | `GameId: 10777301850`)

### Active Script
- `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\roll_username_4x.lua` (1,473 lines).

### Modules, Attributes & Mechanics
- **Modules**: `ReplicatedStorage.Nameroll` (`Remotes`, `AutoSell`, `Config`, `Events`, `Trading`, `InventoryCache`), `PlayerScripts.GeneratorPad`, `PlayerScripts.InventoryController`.
- **Attributes**: `ArcadeLuck`, `BestRollOdds`, `EquippedJSON`, `InventoryCapacity`, `InventoryMax`, `Luck`, `MultiRoll`.
- Uses pure Luau upvalue proxying (avoiding `__namecall`/`newcclosure` yield issues) for 4x Multi-Roll, Instant/Ultra-Fast Roll (`RollSpeed` / `Rwait` / `RevealName` hooks), Auto Arcade Luck boost, Auto Market, and Visual Luck multiplier.

---

## 25. Find The Country (`PlaceId: 100321734959591` | `GameId: 10770370806`)

### Dumps & Scripts
- **Catalogues & Shared Modules**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\country_catalogue.txt` (186 lines), `country_entries.txt` (186 lines), `decompiled_MatchClient.lua` (6,475 lines), `decompiled_IndexWindow.lua`, and `decompiled_Shared_*.lua` (`ShopItems`, `ChairSkins`, `PinSkins`, `Trail`, `WinEmotes`, `MapProjection`, `MapView`, `Remotes`), plus `roblox/scripts/countries_db_snippet.lua`.
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\country_highlight.lua` (1,115 lines).

### Key Mechanics
- Uses `ReplicatedStorage.Shared.MapProjection`, `MapView`, and `Remotes` with full ISO-3 country database (`id`, `iso`, `cont`, `lon`/`lat`, capital & borders) to highlight target countries and auto-pin instantly.

---

## 26. Subway Surfing (`PlaceId: 110677803091411` | `GameId: 8799094487`)

### Dump Files & Active Script
- **Dumps**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\subway_surfing_dump.txt` (8,994 lines: `CameraScript` `L1`, `ControlScript` `L171`, `ChunkSystem` `L273`, `Client` `L1620`, `AccessoriesHandler` `L3086`, `CharacterScript` `L4982`, HUD scripts `L6556+`) and `livesplit_game_scan.txt`.
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\subway_livesplit.lua` (1,080 lines) + `subway_livesplit_data.json`.

### Key Mechanics
- Hooks `ReplicatedStorage.Modules.SharedData` signals (`IntroEnd`, `IsPlaying`, `MissionEvent` for `"Coin"`, `PowerUpChanged` for `"fly"`/`"hoverboard"`, `PauseEvent`, `RunCleanUp`) to run a No-Coin LiveSplit speedrun timer with automatic PB delta persistence.

---

## 27. `[KEIS]` Jogo de Macaco sem Titulo (`PlaceId: 78203199643918`)

### Dump & Active Script
- **Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\monkey_stamina_dump.txt` (12,991 lines): `MovementClass` (`L1`), `HudClass` (`L2148`), `HudV2Class` (`L3549`), `MobileControlsClass` (`L8474`), `SpeedFeelClass` (`L8869`), `MovementDictionary` (`L9408`), `UIDictionary` (`L9605`), `LiveSwitchDictionary` (`L11327`), `HudV2Dictionary` (`L12430`), `MobileControlsDictionary` (`L12957`).
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\keis_monkey_infinite_stamina.lua` (241 lines).

### Key Mechanics
- Stealth Infinite Stamina (`STEALTH` & `FULL` modes) that scans `getconnections(RunService.Heartbeat)` + `debug.getupvalues` to locate the closure referencing `ReplicatedStorage.Source.ReplicatedDictionaries.MovementDictionary` and manages its stamina & exhausted upvalues without mutating `MovementDictionary` or spawning extra Heartbeat loops.

---

## 28. DOORS

### Active Script
- `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\doors_blackking.lua` (3,360 lines ? external DarkDoorsKing loader using room/player attributes `CurrentRoom`, `Stunned`, `Oxygen`, `SpeedBoost`, `SpeedBoostBehind`, `SpeedBoostExtra`, `GoldValue`, `CanJump`).

---

## 29. Pixel Shift (`PlaceId: 79372087989772` | `GameId: 10771301383`)

### Dump Files & Active Script
- **Full Shared + PlayerScripts Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\pixelshift_dump.txt` (221 scripts, ~3.25 MB).
- **Active Script**: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\pixel_shift_unlock_all.lua` (canonical; local copy at `c:\Users\ydxvxd\.gemini\antigravity\scratch\roblox\scripts\pixel_shift_unlock_all.lua`, executor mirror at `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\pixel_shift_unlock_all.lua`).
- **Persistent Preset**: `pixelshift_preset.json` (executor workspace).

### Module & Script Map in `pixelshift_dump.txt`
| Script / Module Path | Line Number | Description & Key Mechanics |
| :--- | :--- | :--- |
| `ReplicatedStorage.Shared.Config.CosmeticsConfig` | `630` | Full cosmetic catalog: 29 categories (`paint`, `secondary`, `livery`, `wheel`, `rim`, `tyre`, `caliper`, `height`, `camber`, `fender`, `splitter`, `skirts`, `diffuser`, `spoiler`, `exhaust`, `hood`, `roof`, `mirror`, `tow`, `tint`, `lights`, `lampTint`, `glow`, `smoke`, `flame`, `chute`, `number`, `stickers`), with crew `unlock` keys (`D`..`X`), `octane` prices and `at` release dates. |
| `ReplicatedStorage.Shared.Config.StoreConfig` | `2009` | Octane/cash packs, Game Passes (`cash2x` 2037087880, `garagePlus` 2037015922, `vip` 2089701650), spin packs, starter pack. |
| `ReplicatedStorage.Shared.Data.Schema` | `12794` | Profile template: `wallet.cash/octane`, `garage.slots/cars/selectedUid`, `collection`, `passes`, `wheel`, `settings`. `VERSION = 6`. |
| `ReplicatedStorage.Shared.Data.DataPath` | `12511` | `get/set/overlaps` path helpers used by `DataController` patches. |
| `ReplicatedStorage.Shared.Net.Remotes` | `13267` | Remote registry & arg validation: `Garage.ApplyStyle` (`13648`), `Garage.Unlock` (`13649`), `Garage.BuySlot` (`13657`), `Garage.BuyCar` (`13358`), `Garage.SelectCar` (`13350`), `Wheel.Spin` (`13692`), `Data.Patch` (`13317`). |
| `ReplicatedStorage.Shared.Rules.Appearance` | `6240` | Cosmetic ownership/render rules: `exclusive` (`6383`), `octane` (`6392`), `unlockKey` (`6403`), `locked` (`6410`), `price` (`6541`), `options` (`6583`), `owns` (`6829`), `quote` (`6834`), `apply` (`6875`), `normalize` (`6899`), `plan` (`6988`). `CATEGORIES` = 29 entries. |
| `ReplicatedStorage.Shared.Definitions.CarRegistry` | `3007` | 15 base cars (`all()`), 2 secrets (`secrets()`), rockets (`rockets()`), `get(id)`. |
| `PlayerScripts.Client.Controllers.DataController` | `78300` | Live profile snapshot (`u3`) fed by `Data.Patch`; `get(path)`, `observe(path, fn)`, `waitUntilReady()`. |
| `PlayerScripts.Client.Net.ClientNet` | `81187` | `request(topic, ...)` (RemoteFunction + yield), `fire`, `onServerEvent`. |
| `PlayerScripts.Client.Controllers.WheelController` | `81010` | Wheel UI, VIP chat tag, `Wheel.Spin` wrapper. |
| `PlayerScripts.Client.UI.Screens.Garage` | `91511` | Garage/dealership UI: `readOwned` (`92337`), style quote/apply (`95007-95115`), `Garage.Unlock` button (`94938`), `Garage.SelectCar` (`95374`), `Garage.BuyCar` (`95438`), `Garage.BuySlot` (`95501`). |
| `PlayerScripts.Client.UI.Screens.Race` | `102783` | Race HUD and car render; `buildCar`/`Appearance.plan` (`103058`), selected car look read (`105640`), local race spec `BuildResolver.resolve(v595, { upgrades = v594.upgrades, tune = v594.tune })` (`106028`), `Race.Finish` send (`106392`), `serverResult` (`106415`), `showResults` (`106832`), `u884 = RunService:IsStudio()` (`107700`), `autopilot` (`107779`). |
| `ReplicatedStorage.Shared.Race.Outcome` | `75746` | `Outcome.playerWins(player, rival)` (`75752`) and `Outcome.reward/payout` (`75763-75791`). |
| `ReplicatedStorage.Shared.Race.LiveRace` | `75794` | Local player+bot drag simulation (`newWithDriver` `75810`, `advance` `75918`, `time` `75962`, `encodedLog` `75971`). |
| `ReplicatedStorage.Shared.Sim.Drivers` | `11696` | `Drivers.replay(inputs)` (`11704`) and `Drivers.plan(botPlan)` (`11717`). |
| `ReplicatedStorage.Shared.Sim.IdealRun` | `11800` | `IdealRun.compute(spec)` (`12006`) returns `et402`, `trap402Mph`, `launchRpm`, `launchWindow`, `nitrousStart402`. |

### Key Mechanics & Unlock Architecture
1. **Data model**: `garage.cars[uid] = { defId, records, style = { look = {...}, owned = { "cat:id" = true } }, upgrades, tune, acquiredAt, finish }`; `garage.slots` and `garage.selectedUid` drive the dealership; `collection`/`passes` are separate profile tables.
2. **Cosmetic unlock**: `Appearance.owns` returns true when `price == 0` or `style.owned["cat:id"]`; `Appearance.locked` gates exclusive/octane items through `owned[unlockKey]`. The script fills `owned` with every option from `Appearance.options(def, cat)` (258 for `kazane_tsubame`), mirrors `paint:`/`secondary:`/`liveryColor:` keys, adds exclusive `unlockKey` entries, then hooks `owns/locked/price` to always pass while enabled.
3. **Equip & performance interception**: `ClientNet.request` wraps `Garage.ApplyStyle` (fixing raw `lookTable` payloads from `Screens.Garage` into `car.style.look` while keeping `owned`), `Garage.SaveTune` (local `tune` override + save when `FAKE[uid]` or `CFG.maxparts`), `Garage.BuyUpgrade` / `Garage.RemoveWheelieBar` (supports switching `Turbo`/`Super` induction paths locally), `Garage.Unlock`, `Garage.BuyCar`/`Garage.BuySlot` (`c9001+`, `9999` slots), and `Garage.SelectCar`/`Garage.SellCar` for fake cars.
4. **Persistence & watchdog**: `pixelshift_preset.json` stores `selectedUid`, `selectedDefId`, `cars`/`byDef` (`style.look`), `tunes`/`tunesByDef`, and `inductionByDef`, auto-saving on every Style/Tune/Car switch and restoring the exact car selection, looks, and tunes on rejoin. A `0.5s` Heartbeat re-applies unlocks/max parts after server `Data.Patch`; ON/OFF restores real server `upgrades`/`tune`/`style`/`slots` from `SERVER_UP`/`SERVER_TUNE`/`BACKUP`. GUI is parented to `PlayerGui` instead of `gethui()` (`CoreGui.RobloxGui`) to avoid `lacking capability Plugin` errors.
5. **Server truth isolation & `NOT CONFIRMED - NO PAY` root cause**: Real cars capture authentic `SERVER_UP` / `SERVER_TUNE` in `getgenv()` before Stage 4 max upgrades (`applyMaxUpgrades`) are applied to the client snapshot (unlocking all `PARTS` as `MAXED` and all `TUNE` tabs). `Race.Finish(id, encodedLog)` validates inputs against the server's real car + real upgrades and rejects early finishes with `code = "LOCKED"` until `preSeconds + realET` elapses.
6. **Shadow Replay + Wall-Clock Gate (`RACE WIN` & `MAX PARTS`)**: On `Race.Start*`, `buildShadowReplay` always reads `SERVER_UP[realUid]` + `SERVER_TUNE[realUid]` (never client Stage 4) to simulate `IdealRun.compute(realSpec)` + `Drivers.plan` (`reaction = 0.02`) on the real server car, storing `shadowEnc` + `unlockAt = os.clock() + preSeconds + realEt + 0.35`, and activates the Studio autopilot (`setupvalue(fn, 1, true)` + `DevAutopilot = "perfect"`). On `Race.Finish`, when using a fake car (`c9001+`), `CFG.racewin`, or `CFG.maxparts`, it waits until `unlockAt`, submits `shadowEnc`, and retries `"LOCKED"` up to 24x0.5s (`ok=true, code=OK`).

---

## 30. Parque de Trampolim Ragdoll (`PlaceId: 122988472435721` | `GameId: 10778228406`)

### Dump Files & Active Script
- **Dump**: `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\trampoline_ragdoll_dump.txt` (60,334 lines: 35 `ReplicatedStorage.TrampolinePOC` modules, 1 `ReplicatedFirst`, 36 `PlayerScripts` scripts).
- **Active Script**: [trampoline_ragdoll_unlock_all.lua](file:///c:/Users/ydxvxd/.gemini/antigravity/scratch/roblox/scripts/trampoline_ragdoll_unlock_all.lua) (executor mirror at `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\trampoline_ragdoll_unlock_all.lua`).
- **Persistent Preset**: `trampoline_ragdoll_preset.json` (executor workspace).

### Module & Script Map in `trampoline_ragdoll_dump.txt`
| Script / Module Path | Line Range | Key Contents, Functions & Attributes |
| :--- | :--- | :--- |
| `ReplicatedStorage.TrampolinePOC.Bike` | `906 - 1883` | `Bike.SKINS` (`1472-1567`, 9 bike skins including `GOLD`, `HOLOGRAPHIC`, `GALAXY` robux), `Bike.paint`, `Bike.build`, `Bike.attach`, `Bike.placeLocal`. |
| `ReplicatedStorage.TrampolinePOC.Clothing` | `2630 - 6357` | All cosmetic tables & encoder: `FIELDS` (`6042`), `LOOK` (`5735-6041`, `skin`/`hair`/`eyes`/`shirt`/`pattern`/`stripe`/`pants`/`socks`/`height`/`buff`/`body`/`style`), `EXCLUSIVE` (`4737`), `ROBUX_ONLY` (`4742`, ChromeFit), `CASE` (`4752`), `price` (`4990`), `isHidden` (`5055`), `encode` (`6061`), `decode` (`6072`), `apply` (`5227`), `applyBody` (`6262`). |
| `ReplicatedStorage.TrampolinePOC.CrateConfig` | `8309 - 8607` | Crate outfits (`FITS`, `EXTRAS`, `PRIZES` incl. `SKELETON BODY` `body:3`). |
| `ReplicatedStorage.TrampolinePOC.Damage` | `9760 - 10700` | Blood color renderer (`bloodOf` at `9780` reading `BloodColor`: `purple`, `gold`, `rainbow`, `slime`). |
| `ReplicatedStorage.TrampolinePOC.ShopConfig` | `24821 - 24967` | Pass definitions (`VIP`, `JumpHigher`, `DoublePoints`, `CrateLuck`, `GoldenFit`, `StarterPack`, `BIKE`, `CHROME_FIT`), `trails` (`fire`, `rainbow`, `smoke`), `bloods` (`gold`, `rainbow`, `slime`). |
| `ReplicatedStorage.TrampolinePOC.TrickBook` | `27664 - 27859` | `TrickBook.LIST` (53 tricks total, 31 active / 22 `REMOVED`), `TrickBook.rewardFor`. |
| `ReplicatedStorage.TrampolinePOC.VipTag` | `28657 - 28789` | `VipTag.kindFor(p)` (`28700`) checking `OwnVIP == true` for Billboard tag & `[VIP]` chat prefix. |
| `PlayerScripts.BikeClient` | `30618 - 32414` | BMX riding physics (`OwnBike` / `BikeUnlocked` check at `30638`, `31527`, `BikeSkin` painting at `31317`, `32143`). |
| `PlayerScripts.LookClient` | `38557 - 42305` | Locker UI (`u6` cache populated from `LocalPlayer:GetAttribute("Owned")` at `38610` and `40824`), `autoSave` (`38778`), `onlyOwned` (`41089`), `isHidden` visibility filter (`40455`, shows `EXCLUSIVE`/`CRATE_ONLY` when owned), `u46` bike skin selector (`38830`), fires `TrampolineNet.SetLook` and `TrampolineNet.BikeSkin`. |
| `PlayerScripts.ShopClient` | `45908 - 46061` | Defines `ShopTrail` (`u2` gradients: `fire`, `rainbow`, `smoke`) and opponent VIP nametags (`applyVipName`). |
| `PlayerScripts.ShopMenu` & `ShopFeatured` | `46062 - 48685` | Reads pass attributes (`OwnChromeFit`, `OwnBike`, `OwnStarterPack`, `OwnGoldenFit`, `OwnDoublePoints`, `OwnCrateLuck`, `OwnJumpHigher`, `OwnVIP`, `BikeUnlocked`, `PassesOff`). |
| `PlayerScripts.TrampolineClient` | `50716 - 56236` | Physics & local hero renderer (`_G.TrampolineHero`): `wearOutfit` (`50917`) on `Look` attribute change, `OwnJumpHigher` (`1.35x`-`1.581x` bounce multipliers at `52017`, `54423`, `55062`, `55200`, `55255`). |
| `PlayerScripts.TrickBookClient` & `TrickClient` | `56237 - 60173` | Reads `Tricks` CSV attribute for unlocked tricks, plus `OwnDoublePoints` / `OwnVIP` point display multipliers (`59607-59616`). |

### Key Mechanics & Unlock Architecture
1. **Attribute-Driven Inventory (`Owned` & Pass Flags)**: Setting `LocalPlayer:SetAttribute("Owned", ...)` with all 129 paid/exclusive/robux/crate Clothing keys + `bike:2..9` automatically triggers `LookClient`'s `GetAttributeChangedSignal("Owned")` listener to refill `u6` and unhide `EXCLUSIVE` items (`Skeleton` `body:3`, `StarterPack`, `ChromeFit`, `Crate` outfits), while setting `OwnVIP`, `OwnBike`, `BikeUnlocked`, `OwnJumpHigher`, `OwnDoublePoints`, `OwnCrateLuck`, `OwnGoldenFit`, `OwnStarterPack`, `OwnChromeFit`, `OwnDoubleJump`, and `Tricks` unlocks the BMX bike (`BikeClient`), real 2X jump boost (`TrampolineClient`), VIP nametag/chat prefix (`VipClient`), Shop UI passes, and all 31 active tricks.
2. **`__namecall` Guard Against Server Look/Skin Rejections**: Firing `TrampolineNet.SetLook:FireServer` with server-locked items causes the server to revert `LocalPlayer:GetAttribute("Look")`. A dispatchable `__namecall` hook (`__TRAMP_HOOK_V2`) intercepts `SetLook:FireServer` and `BikeSkin:InvokeServer` when unowned items are selected, applies the outfit locally via `Look` attribute + `Clothing.applyBody` / `Clothing.apply`, persists to `trampoline_ragdoll_preset.json`, and drops unowned server requests while passing through genuinely-owned looks.
3. **Trails, Blood Color, Jump Power (`1x..15x`) & Persistence**: `BloodColor` (`purple`, `gold`, `rainbow`, `slime`) activates directly in `Damage`, and `ensureHeroTrail` spawns `ShopTrail` (`fire`, `rainbow`, `smoke`) directly onto `workspace.TrampolineHero` alongside `Trail` attribute sync; `initJumpBridge` pairs `OwnJumpHigher` (`2X JUMP` gamepass) with `PreSimulation` upvalues (`u152.jhBoosted`/`jhF`, `u243.capV`, `_G.HeroPushed` `u67` ceiling ref) to scale jumps smoothly from `1x` to `15x` (default `3x`) without bounce compounding. `trampoline_ragdoll_preset.json` restores `jumpPower`, `Look`, `BikeSkin`, `Trail`, and `BloodColor` automatically across rejoins and toggles cleanly back to `ORIG` on `OFF`.

---

## 31. Destroy Planets for Powers! (`PlaceId: 77455314188256` | `GameId: 10778768941`)

### Subplaces (via `subplaces_dumper.lua` / `AssetService:GetGamePlacesAsync()`)
- `Destroy Planets for Powers! | ID: 77455314188256` (universe has only this place; recorded in `script_vault/subplaces_dpf.txt`).
- Dumper script: `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\subplaces_dumper.lua` (100% ASCII, copies list to clipboard + console).
- Universe IDs: Volleyball Legends `6931042565`, Basketball Duels `10773229738`, Destroy Planets for Powers! `10778768941`.

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
| File | Size | Description |
| :--- | :--- | :--- |
| `cfg_WeaponConfig.txt` | ~150 KB | Full weapon style catalog: `Rarities`, `Styles`, `AbilityById`, `ById`, `Rollable(p15)` (`3254`, checks `RollEnabled`/`Limited`/`EvolvesFrom`), `CopyWanted` (`3266`). |
| `cfg_WeaponMenu.txt`, `cfg_EquipConfig.txt` | ~10 KB | `EquipConfig.Stones` (`Power`/Heavy, `Blaze`/Magnet, `Echo`/Lucky), `Gear_*` rarity slots (`Helmet`, `Gauntlet`, `Engine`, `Power`), `Stone(p8)` (`78`), `HasMagnet(p14)` (`115`). |
| `cfg_ShopConfig.txt`, `dpf_ShopConfig.txt` | ~38 KB | `Unlock` (Robux `Unlock9`..`Unlock999`, `ProductId`), `Boosts`, `Packs`, `Passes`, `Weapons`, `Starters`, `ById` rebuilt at `1679-1700`. |
| `cfg_RollConfig.txt` | ~5 KB | `Tiers` (Rare..Divine), `Levels[].Averages`, `PityFactor = 1.5`, `RollSeconds = 3`. |
| `cfg_TrainConfig.txt`, `cfg_PlanetSkin.txt`, `cfg_CandyShopConfig.txt` | ~40 KB | Training bars/punch lunge, planet skin/terrain config, candy shop. |
| `dump_WeaponClient.txt` | ~778 KB | `u92` weapon local cooldown table; `cooldownOf` (`917`); fire gate `os_clock_ret < (u92[...] or 0)` (`1521`); `ReadyAttribute` gate (`1460`); `u224` fire function (`1408`); `WeaponUse:FireServer(id, planet, aim, rightVector)`. |
| `dump_FistClient.txt` | ~301 KB | `u205` fist cooldown table; gate `os_clock_ret < (u205[p249] or 0)` (`1764`); `FistBusy` attribute check (`1770-1772`). |
| `dump_TrainClient.txt`, `dump_ShopClient.txt`, `dump_UpgradeClient.txt`, `dump_StyleSkillClient.txt`, `dump_RollClient.txt`, `dump_RebirthClient.txt`, `dump_AchievementClient.txt` | ~2.6 MB | TrainRep/Boost, ShopAction (`Buy`/`BuyWeapon`/`Gift`), UpgradeAction, TraitAction/WeaponAction, RollState/RollResult/RollFx/WeaponObtained, RebirthAction, AchievementClaim. |
| `dump_RideHook.txt` | 521 B | `RideHook` shared table: `Drive`, `Strike`, `Flying`, `Twist`, `Bodies`, `OnCloud`, `Stance`. |
| Diagnostic logs | - | `verify_cd.txt`, `verify_cd2.txt`, `verify_gojo.txt`, `verify_latest.txt`, `attrs_cd.txt`, `attrs_full.txt`, `gates.txt`, `shift.txt`, `remotes_cls.txt`, `ridehook_state.txt`, `rage_check.txt`, `grades*.txt` (basketball). |

### Key Mechanics & Root Causes
1. **No Cooldown (`u92` / `u205`)**: Private upvalue tables holding `os.clock() + cooldown`, located via `getgc(true)` + `getupvalue(f, i)` (this executor's `getupvalue` returns **only the value**, not `name, value`). Filter tables where all values are numbers, keys match `WeaponConfig.AbilityById` / `FistSkillConfig.ById`, `hits >= 2`, `total <= 40`; clear to `0` every `0.1s`. `CooldownShifted` handler only **adds** cooldown (`v96 <= 0` ignored) - zeroing it does nothing.
2. **Silent Ability Gates**: `GojoRushUntil > workspace:GetServerTimeNow()` blocks every Gojo skill (`dump_WeaponClient.txt:1492`); `SukunaBusy`, `CannonReadyAt`, `TurretReadyAt`, `SukunaOpenReady`, `SukunaDomainReady`, `GojoDomainReady` cleared every tick (server rewrites them). Character attrs `FistBusy`, `FistAt`, `WeaponBusy`, `DashReadyAt` also zeroed.
3. **Remote Map** (`ReplicatedStorage.Remotes`): 57 remotes incl. `RebirthAction`, `ShopAction`, `UpgradeAction`, `RollAction`, `TraitAction`, `WeaponAction`, `QuestAction`, `RewardAction`, `AchievementClaim`, `CandyShopAction`, `BuyBar`, `TitleAction`, `TrainStart/Stop/Rep`, `TrainBoostOffer/Claim`, `SetPower`, `AddShards`, `GiveOre`, `AdminAction`, `InfiniteAction`, `TurretFire`, `CannonFire`, `ShipUpgrade`, `ShipTravel`, `Punch`, `DashPunch`, `FistSkill`, `WeaponUse`, `WeaponFx`, `PlanetObliterated`, `ShardDrop`. `WeaponUse`/`FistSkill` are `RemoteEvent`; `ShopAction`/`UpgradeAction`/`RebirthAction`/`RollAction` are `RemoteFunction`.
4. **Robux Safety**: `ShopConfig.Unlock` entries carry `Robux` + `ProductId`; `isRobuxItem` filters `Robux > 0`, `ProductId ~= 0`, `PassId ~= 0`, id `:find("Unlock")`. Never call `ShopAction("Buy", ...)` on them.
5. **Unlock All Cosmetics**: Ownership is `WeaponLevel_<Id>` / `Copies_<Id>` attributes (set to `1` for non-`Limited`, non-Robux styles and `Rollable` + evolutions); gear/stones via `Gear_Helmet/Gauntlet/Engine/Power = 8`, `Stone = "Blaze"`, `Stones = '["Power","Blaze","Echo"]'`.

### Active Script
- `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\vbl_suite.lua` (UI rebuilt 3x; final "Orbital Console", commit `fd68c39`, `version.json` key `dpf-suite`).
- Native GUI: dock (6 module tiles `TR/2X/CD/UN/RL/CL`) + contextual detail panel + real switch + 3 telemetry cards + layered radar. Config `ydx_dpf_suite_config.json`. `GENV.__YDX_DPF_CLEANUP`.
- UI fixes: `UIS = UserInputService` was missing; minimize collapses main from 372px to 62px keeping top edge; header top corners rounded only (`UICorner` on head + `headFoot` patch).

---

## 32. Jack (`PlaceId: 85583247889077`)

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
| File | Size | Description |
| :--- | :--- | :--- |
| `spd_config.txt` | 54 KB | `JackConfig`: `BaseWalk = 16`, `WalkCurve = 5`, `WalkScale = 50`, `MaxWalk = 160`, `WalkSpeed(p2)` (`40`), `JackWalk` (`44`), `TreadStep = 0.5`, `TreadGains`, `TreadCosts`, `Areas`, `SafeX = -571`. |
| `spd_worldclient.txt` / `jc_JackWorldClient.txt` | 39 KB | `request` (`66`, `Action.InvokeServer`), `currentGain` (`396`), `startRunning` (`407`), `RunService:BindToRenderStep("JackTreadmill", ...)` (`781`) with **`Character.CFrame = u44` (`786`)** and `Step:FireServer()` (`791`); `OnTreadmill` listener (`809`). |
| `jc_JackEventsClient.txt` | 32 KB | `snapTo(p66)` (`736`, calls `Character:PivotTo(p66)` at `771` after zeroing velocities), `Event.OnClientEvent:Connect` (`776`, `"Teleport"` + `typeof(u70)=="CFrame"` -> `snapTo` twice, 0.15s apart). |
| `jc_*.txt` (18 files) | ~700 KB | Full decompilation of all `PlayerScripts.Jack*Client` (`JackPanels`, `JackBackpack`, `JackFusionClient`, `JackXmasClient`, `JackSecretRoulette`, `JackOwnerPanel`, `JackConsole`, etc.). |
| Diagnostic logs | - | `spd_probe.txt`, `spd_remotes.txt` (`Action=RemoteFunction`, `Event=RemoteEvent`, `Step`/`Beat=UnreliableRemoteEvent`, `Admin=RemoteFunction`), `spd_evt_log.txt`, `spd_tp_args.txt`, `ac_trace.txt`, `ac_unbind.txt`, `ac_ctx.txt`, `spd_final2.txt`, `final_v2.txt`, `final_v3.txt`. |

### Key Mechanics & Root Causes
1. **Two real rollback sources (live-instrumented)**:
   - `JackTreadmill` render step (`JackWorldClient:786`) forces `Character.CFrame = u44` (treadmill position) every frame - confirmed by `UnbindFromRenderStep("JackTreadmill")` causing a snap from `-593` to `TreadPos=-675.69, -117.06` (`ac_unbind.txt`).
   - Server `Event("Teleport", CFrame, "anticheat", true)` -> `JackEventsClient.snapTo` (`spd_tp_args.txt` shows `"anticheat"` at **3rd** argument).
   - `PenCF`, `PenPos`, `TreadPos` are player attributes used as data only; no `BodyPosition`/`AlignPosition` on character.
2. **Safe Bypass (`jack_speed_bypass.lua`)**: `RunService:UnbindFromRenderStep("JackTreadmill")` every heartbeat while enabled + `getconnections(Event.OnClientEvent)` to disconnect only the `JackEventsClient` connection and reinstall a filtered copy. **NEVER hook `setreadonly`/`__namecall` on `game` or `RunService`** - that crashed the executor (`attempt to modify a readonly table`). GUI: toggle `SPEED ON / <WalkSpeed>`, +/-20, `ANTICHEAT BLOCKED / LEGIT` counters, config `ydx_jack_speed.json` (floored at 100). `version.json` key `jack-speed`.

---

## 33. UI Skills, Toast & Version Workflow (Cross-Game)

### Skills Used
- `roblox-ui-skills-root`, `roblox-frontend-design`, `roblox-improve-ui`, `roblox-better-ui` (installed under `C:\Users\ydxvxd\Downloads\ui-skills\roblox-ui-skills` and `C:\Users\ydxvxd\.agents\skills\`).
- Rules applied: concentric radius (`outer = inner + padding + border`), `ClipsDescendants` on rounded cards, hairline strokes + layered surfaces, 3 type tiers (`Oswald` display/numerals, `Gotham` labels), persistent state with a second cue (position + color), short feedback tweens, `AnchorPoint` centering, no `ALL CAPS` decorative eyebrow spam, no giant flat buttons.

### Version & Deploy Flow
- `script_vault/version.json` maps `id -> "YYYY.MM.DD<letter>"`; append updated entries at the **end** of `scripts` on every script change.
- Loader: `https://ydxvxdinc-art.github.io/ydx-script-vault/loader.lua` (`BASE_URL` in `loader.lua`), `SCRIPTS_BY_ID` + `PLACE_TO_SCRIPT`.
- GitHub Pages deploy via Actions; check `https://github.com/ydxvxdinc-art/ydx-script-vault/actions/runs` for `STATUS=completed` + `CONCLUSION=success`, or fetch served file with `?cb=<random>` and confirm the new string. `pages.dev` updates before `github.io` (loader domain).
- `volleyball_unlock_all.lua` `LOCAL_VERSION` must match `version.json["volleyball-unlock"]` to avoid false update toast.

---

## 34. Fluxo PVP (`Universe/GameId: 8856451375` | RootPlace `99001115434148`)

### Subplaces (via `subplaces_dumper.lua` / `AssetService:GetGamePlacesAsync()`)
- `Fluxo Tutorial | 72538232960759`
- `Fluxo PVP [ Treino ] | 73696150902554`
- `Fluxo PVP [DUEL] | 83590755974448`
- `Fluxo PVP | 99001115434148` (root)
- `Desce e Quebra | 111845576534378`
- `PLACE FLUXO TESTE | 131485468217850`
- `Fluxo PVP [FFA] | 133451168835128`
- Note: `GoldToLegend` is the player's nickname, NOT the game name. Creator: `Krush Studio`.
- Saved: `script_vault/subplaces_fluxo.txt`. Loader maps by `GAME_TO_SCRIPT[8856451375] = "fluxo-unlock"`.

### Dump Files in `C:\Users\ydxvxd\AppData\Local\Potassium\workspace\`
| File | Size | Description |
| :--- | :--- | :--- |
| `inv_scan.txt` | 32 KB | 780 lines: full remote/module/LocalScript scan of `ReplicatedStorage` + `PlayerScripts`. |
| `inv_Rojo_Ui_InventoryScreenClient.txt` | 58 KB | `u31` category catalog (`Fuzil`/`Pistola`/`Efeitos` -> `GunData`/`EffectsData`, `value` = `RifleSkin`/`PistolSkin`/`EffectsKill`), `u42` purchases table, `sortedWeaponIds` (`346`), `rebuildWeaponCards` (`675`), `SyncShopInventory.OnClientEvent` (`708`), `GetPurchases:InvokeServer` (`714-724`), `EquipBtn.Activated` (`760`, `EquipSkin:FireServer(u37,u38)`), `EquipSkinResponse.OnClientEvent` (`819`). |
| `inv_Rojo_Ui_ArmasShopClient.txt` | 35 KB | `BuyButton.MouseButton1Click` (`877`): `EquipSkin:FireServer(u7,u8)` if owned else `BuyTool:FireServer(u7,u8)`; `BuyToolResponse.OnClientEvent` (`910`) and `EquipSkinResponse.OnClientEvent` (`953`). |
| `inv_Rojo_Ui_AdminSetSkinClient.txt` | 17 KB | `AdminSkinManager:InvokeServer("GiveSkin", nameOrId, category, itemId)` (`310`), `"GetPlayerSkins"` (`425`). Requires admin (returned `false`). |
| `inv_Rojo_Other_CheatPanelClient.txt` | 45 KB | Admin cheat panel (speed/fly/noclip/ESP/aimbot), NOT an anti-cheat. |
| `inv_ZexisShared_Catalogs_GunData.txt`, `inv_ZexisShared_Catalogs_EffectsData.txt` | 26 KB / ~3 KB | Catalogs: `Fuzil` (29), `Pistola` (44), `Efeitos` (11) = 84 items. Entries have `Rarity`, `Name`, `ToolName`, `Price`, `CoinsPrice`, `Gamepass`, `GamepassID`, `Onsale`, `Booster`, `ArmaAdmin`, `ArmaInfluencer`, `Evento`. |
| `inv_Modulos_Inventory.txt`, `inv_Modulos_WeaponConfiguration.txt`, `inv_Modulos_ItemRarity.txt`, `inv_Modulos_CrateRollService.txt` | ~21 KB | Hotbar UI, `WeaponConfiguration.Resolve` (maps Tool to `ZexisShared.Configuration` by `GunType`), rarity, crate roll. |
| `inv_zexis_client.txt` | 31 lines | `Zexis.Client` starts Knit: `ZexisShared.Modules.Controllers` (gun system controllers; apply the held weapon visual). |
| Diagnostic logs | ? | `inv_attrs.txt`, `inv_purchases*.txt`, `inv_conns.txt`, `inv_cards*.txt`, `inv_buyable.txt`, `inv_buy1/2.txt`, `inv_eq1.txt`, `inv_admin.txt`, `inv_rep.txt`, `inv_listeners.txt`, `gtl_*.txt`. |

### Key Mechanics & Anti-Cheat Notes
1. **Server-side validation (confirmed live)**:
   - `EquipSkin:FireServer("Pistola", "GlockGreenPortal")` -> `EquipSkinResponse(false, "Pistola", "GlockGreenPortal", "not_owned")`.
   - `BuyTool:FireServer("Efeitos", "WorldCupFX")` -> `BuyToolResponse(false, "Efeitos", "WorldCupFX", "not_enough_money")`.
   - `AdminSkinManager:InvokeServer("GiveSkin", ...)` -> `false` (not admin).
   - `ExploitBan` (`RS.Remotes.ExploitBan`), `TiroRejeitado`, `AnalyticsKickCount` exist; no local `ExploitBan` handler.
2. **Ownership model**: `GetPurchases:InvokeServer()` / `SyncShopInventory.OnClientEvent` deliver `u42 = { Fuzil = {id=true}, Pistola = {id=true}, Efeitos = {id=true} }`. `sortedWeaponIds` renders only ids in `u42[cat]`, so feeding that local table unlocks all 84 cards with **zero remotes**.
3. **Equip fix**: `PistolSkin`/`RifleSkin`/`EffectsKill` are `StringValue` on `LocalPlayer`, **NOT reverted by the server**; `.Changed` is wired to `InventoryScreenClient` + `AmmunationClient`. Wrapping `EquipSkinResponse.OnClientEvent` to convert `not_owned` into setting the matching `StringValue` + calling original handlers with `true` makes the in-game Equip button work locally.
4. **FPS**: feeding all 4 `SyncShopInventory` listeners on a 2s timer rebuilt 85 cards + 3D shop viewports continuously and tanked FPS. Final script feeds only `InventoryScreenClient` once on load and on `PopupClosing == false` (no timer).
5. **Held weapon visual**: `PistolSkin` alone only updates UI. `applyWeaponVisual` clones the model from `ZexisShared.GunModels.Glock` / `.Fuzil` by `ToolName` and swaps parts onto the real Tool (`skinSwapTool`, keeps Handle/Muzzle/Chamber/welds intact).
6. **Shot sound (custom per skin)**: server (`CombatController.PlaySound`) clones `player.Character[weaponName].Handle[soundName]` (Fire/Empty/Reload) and plays it. The real Tool Handle's sounds are built from `Configuration[realToolName].Sounds`; GunModels templates have no Sound children. `syncToolSounds` copies `Configuration[skinToolName].Sounds` (`Id`, `Volume`, etc.) onto the real Tool's existing `Handle.Fire/Empty/Reload` Sound instances (sets `YDX_AppliedSound`), so the custom shot sound plays even though the Tool name stays `Glock`/`Fuzil`. Verified live: `GlockAngelWings` Fire `rbxassetid://126900555856459` vol 0.9, `AKAngel` Fire `rbxassetid://122432372060929` vol 0.75.
7. **Kill effects (Ghost/Crystal + FXOld)**: server only sets the death visual when its own `EffectsKill` value is synced; locally it never sees our `EffectsKill`, so nothing plays on kill. `Rojo.Other.CrystalKillEffects` (LocalScript) watches every player character and `Dummy`-tagged model: when `Humanoid:GetAttribute("Dead") == true` and `GhostKillEffect`/`CrystalKillEffect` is true, it calls `CrystalKillEffect.Play(character, FXOld.Ghost/Crystal)`. Other effects (`Confetes`, `Booster`, `Stud`, `PixelHeart`, `Labubu`, `SixSeven`, `WorldCupFX`, `Donut`, plus Developer/Angel/Demon in `FXOld`) are plain `ParticleEmitter` children in `FXOld.<name>` (with `EmitCount` attribute), emitted at the victim. `installKillEffectFix` hooks `ShowKillInfo` (own kills: `VictimUserId`, `VictimName`) and `UpdateFeed` (`killer, victim, ...`): Ghost/Crystal set the humanoid attribute; others spawn a temp holder part at the victim and emit cloned emitters. Dummy test confirmed `GhostKillEffect=true` + `Dead=true` creates the real `GhostKillEffect` model via the native watcher.

8. **Head hit pipeline**: `ZexisClient.Fire()` -> `Caster.Cast(muzzle, config, {character}, spread, true)` -> `Mouse:Get` + `GetResult` local raycast -> FastCast `u3:Fire(..., process=true, uid)` -> `OnRayHit` -> `CombatController.SendRequest("56d2123a3d", victimCharacter, hitPart, UID, hitPos)`; the `Fire` request carries `{Origin, Direction(endpoint), UID}` per bullet. Server feedback: `HitMarkerEvento` (`"White"`/`"Red"` handled by `Workspace.<me>.Rojo.Hitmarker`), `DamageIndicator`, `TiroRejeitado` (toast `"Shot not registered by the server."`). `PierceRules.ShouldPierce` stops on any alive Humanoid ancestor, so any part parented under a live target's character receives `OnRayHit`.
9. **Head structure (live, all 6 FFA players)**: `Head` is a `Part` (`Size=1.9, 0.95, 0.95`, `Transparency=0`, `CanQuery=true`) with `Mesh[SpecialMesh]` (`MeshType=Head`, `Scale=1.25, 1.25, 1.25`), `face[Decal]`, `OriginalSize[Vector3Value]`, `Neck[Motor6D]`, welds/attachments. SpecialMesh rendering ignores `BasePart.Size`, so resizing the Head Part expands raycast/query volume with no visible change.
10. **Executor compatibility (fluxo-unlock, 2026.12.23f)**: friend's executor ("Vyperia UNC" report, 123/132 = 93.2%) fails `debug.getproto`/`debug.getprotos`, `firetouchinterest`, `getnamecallmethod`/`setnamecallmethod` and `Regex.new`; none of those are used by `loader.lua` or `fluxo_pvp_unlock_all.lua`. The likely break was connection-object assumptions: the loader gets all 4 `SyncShopInventory` listeners and the unlock script filtered by `c.Script.Name == "InventoryScreenClient"` (and `c.Script:IsDescendantOf(LP.PlayerScripts)` for `EquipSkinResponse`). On executors whose `getconnections` entries do not expose `.Script` (not covered by the UNC basic getconnections check), `applyOnce` fed 0 listeners and `installEquipFix` captured 0 handlers, so cards stayed locked and equip stayed `not_owned`. Fix: `connFunction`/`connScript`/`connSource` (pcall + `debug.info` source match on `InventoryScreenClient`), fallback to feeding all listeners once and remembering working senders, then `firesignal(ev.OnClientEvent, fake)`; `installEquipFix` takes every existing handler when `.Script` is absent. Live on Potassium PID 30220: `armed`, GUI `UNLOCKED 84 ITEMS`, 2 `EquipSkinResponse` handlers re-wrapped from chunk, 4 `SyncShopInventory` listeners intact.

### Head Hitbox Expander (`scripts/fluxo_hitbox.lua`, id `fluxo-hitbox`)
- **Technique**: every non-local player's real `Head.Size` is set locally to `baseSize * scale` (1.0x-3.0x, default 2.0x). The Head instance/name stay authentic so `HeadshotMultiplier` (`Fuzil`: `Damage=20`, `HeadshotMultiplier=30`) and server part validation still see the real Head. `SpecialMesh` keeps the rendered head at normal size.
- **Server-consistent normalization**: wraps the shared table functions `ZexisShared.Modules.Caster.Cast` and `CombatController.SendRequest` (via `Knit.GetController("CombatController")`; no metatable/namecall hooks, nothing on `game`/`RunService`). When a local shot hits the expanded shell outside `baseSize/2`, the returned `Fire` endpoint is snapped into the original Head box and the following `56d2123a3d` hit position is rewritten to the same point (`hitPart` stays the real Head), matching normal server-side head geometry. Original functions are restored on cleanup.
- **Reapply/cleanup**: tracks `PlayerAdded/PlayerRemoving`, `CharacterAdded`, character `ChildAdded/ChildRemoved` for `Head`, and each Head's `Size` changed (external resize adopted as new base then re-expanded). No per-frame loops. Cleanup `__YDX_FLUXO_HITBOX_CLEANUP` restores all `Head.Size`, destroys boxes/GUI and unwraps the two table functions. Debug global `__YDX_FLUXO_HITBOX`.
- **Silent aim (2026.12.23c)**: `SilentAim` toggle + `SilentAimFOV` 10-180 (step 5, default 90), full cone angle: half-angle each side, so 180 = whole front hemisphere; presets 10/45/90/180. Inside the `Caster.Cast` wrapper, when `CFG.SilentAim` and the controller wrapper is active, `findSilentTarget(origin, range)` picks the alive enemy head closest to the camera crosshair whose angle to camera LookVector is `<= FOV/2`, within weapon `Range`, with a clear raycast from the muzzle (excludes local + target character; walls/bodies block). The shot endpoint returned to `ZexisClient.Fire` is redirected to `Head.Position` (camera/mouse untouched, local FastCast/tracer stays on the original aim). The `CombatController.SendRequest` wrapper intercepts the following `Fire` request, immediately sends `56d2123a3d(victimChar, Head, uid, Head.Position)` through the original `SendRequest` right after `Fire` on the same signal remote (server receives Fire first), and drops any later duplicate `56d2123a3d` from the original FastCast ray for that uid (`silentHandled`). Server `Fire` endpoint and hit position are identical (inside the real Head box, headshot multiplier applies). A cyan `SilentAimFovRing` circle around screen center (ScreenGui child, ZIndex 1) mirrors the FOV cone using `tan(FOV/2)/tan(cam.FieldOfView/2) * viewportY/2`, updating on FOV, camera FOV/ViewportSize/CurrentCamera changes.
- **GUI**: `YDX_Fluxo_Hitbox` ScreenGui (CoreGui/`gethui`, `IgnoreGuiInset`), 320x404 draggable panel with collapse pill, master ON/OFF switch, `Escala da cabeca` slider (1.0x-3.0x, 0.1 steps) + `-`/`+` buttons + presets `1.5x/2.0x/2.5x/3.0x`, `Silent Aim` card (switch + FOV slider 10-180 + value label + presets `10/45/90/180`), optional cyan `SelectionBox` outline (`Mostrar caixa`), `Reset 2.0x`, live expanded-target counter. Keys: `H` toggles hitbox, `F` toggles Silent Aim, `RightShift` hides/shows panel. Config `ydx_fluxo_hitbox_config.json` (`Enabled, Scale, ShowBoxes, SilentAim, SilentAimFOV, Collapsed, PanelX, PanelY`).
- **Loader/site**: `SCRIPTS_BY_ID["fluxo-hitbox"] = "scripts/fluxo_hitbox.lua"`; load with `getgenv().YDX_SCRIPT = "fluxo-hitbox"` before the loader or by the site card raw loadstring. Default Fluxo loader mapping remains `fluxo-unlock`.
- **Dumps**: `fluxo_weapons_dump.txt` (`Mouse` 184-330, `Caster` 3011-3578, `PierceRules` 4699-4731), `gtl_zexis_client_json.txt` (`Fire` 722-819, `SendReceiveData` 1538-1679), `gtl_ctrl_CombatController.txt`, `gtl_head_probe.txt`, `gtl_hitmarker_decomp.txt`, `hit_probe1/2.txt`, `hit_state_now/2.txt`, `gtl_hit_log.txt`.
- **Validation**: `luau-compile --only-parse` OK, ASCII 0. Live on Potassium PID 30220 (place root `99001115434148` then FFA `133451168835128`): load OK (`HB_LOAD4 ok=true`), `armed enabled=true scale=2.0x targets=3 assist=true`, `__YDX_FLUXO_HITBOX` + cleanup registered, config `ydx_fluxo_hitbox_config.json` written, GUI `YDX_Fluxo_Hitbox/Main` 320x304 positioned inside viewport (1920x1080), `ShotAssist.installed=true` with `caster`/`controller` wrapped. Toggle test: scale 2.0 -> 2.5 -> 2.0 scales Heads (`3.80` -> `4.75` -> `3.80`), boxes on/off creates/removes 2 `SelectionBox`es, disabling restores `Head.Size=1.90` and re-enabling re-expands; cleanup killed 22 chunk connections, restored 4 Heads, destroyed visuals. Fixed load errors: slider `track` local shadowed the `track()` helper (renamed helper to `keepConn`), and `UserInputService:GetViewportSize()` does not exist (replaced by `workspace.CurrentCamera.ViewportSize`). Live FFA shots with hitbox active registered hits/headshots (`HitMarkerEvento Red`, `DamageIndicator 500 ... true`, `UpdateFeed ... Headshot`, `ShowKillInfo KillType=Headshot`); user confirmed hits register normally in-game. Silent aim live on PID 30220 (FFA `133451168835128`, 2026-12-23 02:47, Glock, scale 3.0x, FOV set 180 for test): `HB_LOAD5 ok=true`, `armed ... silent=false fov=90`; GUI 320x404 with `Silent Aim` card, `FOV` value, ring sizes `FOV 10 -> 135px`, `90 -> 1542px`, `180 -> 3840px` (viewport 1920x1080, camFov 70), config saved `{"Enabled":true,"ShowBoxes":false,"SilentAim":true,"Scale":3,"SilentAimFOV":90,"Collapsed":false}`. Live test `hb_sa_live_test.lua`: target `DG_Davidson` at camAng 11.1, dist 38.8; `caster.Cast` returned `ep == target Head.Position` (`redirected=true`), `FIRE_SENT`; 40ms later `DamageIndicator 500 ... true`, `HitMarkerEvento Red`, `UpdateFeed GoldToLegend ; DG_Davidson ; Glock ; Headshot`, `ShowKillInfo KillType=Headshot`, victim `dead=true`, zero `TiroRejeitado`.

11. **Clothes unlock all + persistent outfit (fluxo-unlock, 2026.12.23h)**: The server rejects unowned equips and requires the customize menu open (`CustomizacaoEquipar:FireServer` returned `false | equipar | nil | menu_fechado`; `LocalPlayer:GetAttribute("CustomizacaoAberta")` must be true), so unlocking is local. `CustomizacaoCatalogo` has 545 items with no duplicate IDs (Shirt 129, Pant 73, Mask 26, Hat 48, Hair 135, Glasses 32, Face 48, Belt 13, Backpack 41); required categories are Shirt/Pant/Face (defaults `ShirtsFlx2`, `PantsFlx1`, `FacesU1`), optional Hat/Hair/Glasses/Mask/Belt/Backpack; tones are `escuro`, `medio`, `moreno` (default), `claro`; `GetCustomizacaoData` returns `{visual={skinTone, atual,...}, inventario={...}}`. Unlock: set `Constants.Customizacao2.TodosItensLivres=true` and `MostrarApenasPossuidos=false` (makes `CustomizacaoCatalogo.PossuiItem` true and the UI show every card unlocked), feed all 545 items through `SyncCustomizacaoInventario.OnClientEvent` (listeners `CustomizarBoneco2`, `CratesAndCollections`, `CustomOutfitClient`), hook card `Button.Activated` in `CustomizarBoneco2.Items.ScrollingFrame` (frames `0_<id>` owned / `<id>` unowned) and tone buttons in `CorDaPele.Content` (LayoutOrder 1-4 = escuro/medio/moreno/claro), save `Visual` + `SkinTone` to `ydx_fluxo_config.json`, and emit a local `CustomizacaoResponse` so the game UI highlights the picked card. Server `equipar` responses are intentionally NOT adopted (delayed/rejected replies would overwrite an unowned local pick); only `vestir_slot`/`resetar`/`tom_de_pele` are synced. Apply: self-contained mirror of `CustomizacaoAplicador` (`applyItemLocal`/`applyOutfitLocal`/`applyToneLocal`) that destroys `Shirt Graphic` and all `Accessory` then re-applies every item from `CustomizacaoAssets` (or legacy `AvatarCreator.Storage`), using `Humanoid:AddAccessory` + manual `AccessoryWeld` fallback, face Decal texture, and BodyColors + `l`-attributed part recolor; it needs no `Modulos.CustomizacaoCatalogo` so it still works in match/FFA subplaces. A 0.35s `RenderStepped` poll compares `CustomizacaoItemId` attributes, accessory set, face texture and BodyColors and re-applies after any server overwrite/respawn; `CharacterAdded` applies at +0.25s/+0.85s. Config also stores `UnlockClothes`; GUI `YDX_Fluxo_Unlock` (320x190) adds the `UNLOCK ROUPAS` toggle (OFF restores the server outfit via `GetCustomizacaoData` and re-locks the catalog). Live on PID 30220: unowned ShirtU97 + H41 + UCoolTacticalShades + BackM51 + FacesU31 + tone claro applied with welds (`w=true`), config saved, simulated server-default overwrite re-applied on poll, original restored; toggle OFF restored the server outfit (`ShirtF49`) and catalog lock, ON re-applied config outfit; accessory instance stayed identical across polls (no reapply loop); zero console errors. **Active UI follow-up (2026.12.23h)**: the screen the player actually sees is `Fluxo_Gui.Center.Custom_Outfit` (`Rojo.Ui.CustomOutfitClient`), not the legacy hidden `CustomizarBoneco2`; its cards live under `Canvas.Selection.ListItems` as GuiButton clones with `Name = itemId` and attribute `CustomOutfitItem=true`, and its own `Activated` handler calls `CustomizacaoEquipar:FireServer(cat, id)` which the server rejects for unowned items (`CustomizacaoResponse(false, ...)` ignored by the UI) — so real clicks did nothing. Tone buttons live under `Canvas.Skintone.ScrollingFrame` named `escuro/medio/moreno/claro`. Script now also hooks `ListItems.ChildAdded` (re-attaching on every `renderItems()` rebuild) and the new tone buttons through the shared `pickClothItem`/`applyTonePick` handlers, and the 0.35s poll re-hooks `Fluxo_Gui` when the ScreenGui is recreated on respawn. Parse OK (`2026.12.23h`, 69,691 bytes, ASCII 0); live re-test pending client returning to Fluxo PVP (client PID 30220 switched to place `99800377290157` right after the report).
12. **Weapon preview orientation fix (fluxo-unlock, 2026.12.23g)**: All 29 Glock/Revolver templates in `RS.ZexisShared.GunModels.Glock` store `HandleClone` rotated about (-70..-76, ±180, 0..10) so the template's world-space barrel points down `(0,-0.94,0.34)`, whereas every Fuzil template is canonical (barrel `-Z`, up `+Y`, rot 0). Builders that rebase onto `HandleClone` (server tools, `skinSwapTool`, `swapLobbyFlexModel`, `Humanoid:AddAccessory`-style welds) are unaffected because relative transforms are identical, but `ArmasShopClient.setupStaticModelInTemplate`, the sidebar preview and `InventoryScreenClient.prepareDisplayModel` clone template `Model` parts verbatim with world CFrames, so the 29 pistol/revolver cards and previews rendered pointing down (`fx_shop_probe2`: `CARD_BAD ... long=Y`; Fuzil cards `long=Z`). Fix: `canonicalizeGunTemplates` saves a transparent-part signature per rotated tool (`GUNFIX.templateSigs`) and applies the rigid rotation `delta = CFrame.new(pos) * R * CFrame.new(-pos)` with `R = rotOnly:Inverse()` to every BasePart of the template Tool and Model; `fixShopGunPreviews` then rotates the already-built shop `StaticModel` cards (matched by card name + `previewNeedsFix`) and sidebar preview model (`matchPreviewModelTool`) by the same `R` around the bbox center; retried up to 10x0.8s while cards exist. Cleanup (`__YDX_FLUXO_CLEANUP`) restores every original model/template CFrame. Live on PID 30220: templates rotated=0 canonical=77, shop StaticModels good=72 / badY=1 (only `GlockLiver`, whose visible asset is a single roughly-square MeshPart 1.33x1.38x0.56, not a downward gun), Glock template BoltPart rel `(-0.01,0.43,-0.52)` preserved, and `LobbyFlexModel`/`LobbyFlexRifleModel` still apply `RevolverHalloween2025`/`Fuzil67` with intact children.

### Active Scripts
- `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\fluxo_pvp_unlock_all.lua` (`version.json` key `fluxo-unlock = 2026.12.23h`; config `ydx_fluxo_config.json`).
- `c:\Users\ydxvxd\.gemini\antigravity\scratch\script_vault\scripts\fluxo_hitbox.lua` (`version.json` key `fluxo-hitbox = 2026.12.23c`; config `ydx_fluxo_hitbox_config.json`).
