# BRAINROT LABORATORY TYCOON
## Master game design and implementation specification — Alpha 1.0

**Working title:** Brainrot Laboratory Tycoon  
**Platform:** Roblox  
**Genre:** Classic dropper-and-conveyor tycoon  
**Audience:** Children, casual players, and players who enjoy visual progression  
**Design priority:** Extremely easy to understand, satisfying to upgrade, polished to look at, simple to build and maintain  
**Development environment:** Claude Code, Roblox Studio MCP, ForgeGUI MCP  
**Owner:** The human CEO / Creative Director

> This specification is the source of truth for the first alpha. The numbers, layout and character names are proposed design choices and may be tuned with owner approval after playtesting. Do not add features merely because they are common in other tycoons. Build the smallest complete version first.

## 1. Game pitch

You inherit an abandoned little laboratory and turn it into the most ridiculous brainrot research empire in the world. Your machines automatically produce glowing research capsules containing energy from original absurd creatures. The capsules move along a conveyor into a cash collector. Collect the money, step onto purchase pads, and watch the laboratory grow from an empty platform into a colorful, animated research facility.

Every few upgrades reveals a new original creature in a transparent observation chamber: a walking toaster, a watermelon crocodile, or a refrigerator shark. The laboratory changes visibly as you progress. Players can visit other laboratories and show off the facilities they have built.

The player never needs to make a recipe, manage ingredients, operate several menus, handle an inventory, or perform a complicated factory task. The production line works automatically. The core experience is the familiar pleasure of walking over an upgrade button and seeing a new structure or machine appear immediately.

**One-sentence player instruction:** Claim a lab, start your first machine, collect cash, and buy upgrades to discover more ridiculous creatures!

**Design guardrail:** The premise and characters must be original. Do not reproduce existing Roblox experiences, viral copyrighted character designs, branded assets, music, levels, or proprietary UI. Broad surreal humor, toy-like shapes and the tycoon genre are acceptable inspirations.

## 2. Alpha scope and non-goals

### Build in Alpha 1.0

- One complete, polished laboratory floor per player, built from a reusable plot template.
- Six player plots in a shared outdoor campus; server capacity of six players for the initial release, subject to playtesting.
- Claiming a free plot, owning it, and leaving it safely.
- Six production-machine upgrades (all use three species and six machine variants).
- One conveyor route and one collector per plot.
- Two production-value upgrade levels.
- Three original creature models and three animated display chambers.
- Fifteen purchases total, including the free first machine.
- One currency: Cash. A pending balance is uncollected Cash, not a second currency.
- Fixed-position physical purchase pads with clear prices and unlock prerequisites.
- A compact HUD, short guided onboarding, plot owner sign, responsive mobile UI and audio/visual feedback.
- Persistent cash, pending cash and purchased upgrades. No offline income.
- Server-authoritative economy, ownership and purchases, with multiplayer isolation.
- A complete alpha: the new user can reach a clear end-of-floor completion state.

### Do not build in Alpha 1.0

Trading, collectible inventories, loot boxes, RNG-based purchases, purchasing Robux items, rebirths, combat, stealing, crafting, ingredient management, NPC customer orders, free-form construction, multiple currencies, research skill trees, daily streaks, pets following players, elevators to other floors, large open worlds, clans, paid boosts, or new worlds. Do not implement hidden or unfinished versions of these systems. Future compatibility only means clean, stable IDs and modular data where sensible.

## 3. Player controls and first session

Use standard Roblox movement, camera and jump. The only required additional interaction is walking onto a purchase or cash-collection pad. Do not replace the standard character controls.

1. Player joins and appears in the central campus near visible unclaimed laboratories.
2. The HUD shows `Claim an available lab` and a nearby free plot is highlighted. Walk to its entrance claim pad.
3. Claiming succeeds on the server; one plot is assigned, its entrance sign displays the player's Roblox display name using platform-provided values, and its first free pad becomes visible.
4. The player walks onto `Start Production — FREE`. This unlocks the first Toastobot machine and the conveyor begins moving.
5. The first capsule appears quickly; after its processing interval a floating `+$4` effect and collector indicator communicate the income. The earned cash is added to the pending balance, not granted directly to the client.
6. The HUD instructs `Collect your cash`. Player walks to their collector pad. Pending Cash is transferred instantly to the spendable balance. The transfer cannot be repeated for the same money.
7. The next visible purchase pad shows `Toastobot Mk. II — $30`. The player can continue collecting cash and purchase it.
8. The next upgrades visibly populate the plot. The tutorial ends after the second machine is purchased; no modal interrupts play.
9. At 15/15 upgrades the lab shows a completion celebration, a polished `Laboratory Complete!` sign and the total completion time for that session if measured accurately. The player can keep earning and visit other plots, but no unapproved next-floor functionality is unlocked.

**Onboarding targets:** first understandable action within five seconds; first machine within 15 seconds of reaching a plot; first income within three seconds after starting a machine; first paid machine achievable after roughly 15 seconds of first-machine production. These are gameplay targets, not claims of tested behavior. The tutorial can be skipped, and its prompts must never block purchase pads or movement. Returning players with saved progress should not be forced through it again.

## 4. Production, money and purchase rules

### Money flow

- Wallet Cash: integer, spendable now. New player starts with $0.
- Pending Cash: integer, accumulated automatically from unlocked machines while the player owns an active plot in the server. The collector pad transfers the full amount to the wallet.
- Production starts only after the free first dropper is purchased. There is no offline income or simulated income during time spent without a claimed plot.
- The money system is server-authoritative. Visual capsules, collider contacts, particle effects, GUI labels, and client tweens never decide or award cash.
- A server scheduler processes unlocked machines against elapsed monotonic time. Use deterministic intervals and stable machine IDs. Each active machine produces its configured base value per completed cycle. No independent uncontrolled infinite loop per machine or physics-driven currency generation.
- Each base value below is divisible by four, so both approved multipliers yield integral amounts. Multipliers apply once to the base value. Mk. II of the value amplifier replaces 1.25x with 1.50x, not 1.25 x 1.50.
- The server can credit production when a cycle completes, even if the local visual capsule has not yet reached the collector. Use a short synchronized presentation delay as needed; never let cosmetics become a second source of payouts. Do not save or replicate individual moving capsules.
- Use a sensible integer safety limit (suggested $1,000,000,000 per balance), validate all arithmetic, and log suspicious requests. Do not implement a physical cash capacity mechanic.
- Cash collection is debounced per owner. Transfer exactly `pending` to wallet, set pending to zero, then notify the client. If pending is zero, show a harmless `No cash ready` state; do not award a bonus.
- Cash and pending cash are saved; there is no revenue for time when the plot was inactive.

### Purchases

All purchase definitions live in a single data/configuration module. Each definition contains a stable ID, display name, cost, prerequisites, model/anchor ID, effect type, and deterministic order. Purchases may be presented visually on physical pads, but the server validates all conditions:

1. player has a loaded, active profile and owns this plot;
2. target plot and upgrade IDs exist;
3. upgrade is not already purchased;
4. required prerequisite IDs have been purchased;
5. character is physically close to the correct active pad (validate against server-observed position; use a reasonable tolerance, such as 7 studs from pad center);
6. wallet has sufficient Cash;
7. no in-flight duplicate/request race may purchase it twice.

Deduct money and mark the upgrade purchased atomically within the server's own profile state. Apply the upgrade once and replicate the new balance/visual state. An insufficient-funds attempt must not change balances. Show a brief warm-red feedback state and the amount still needed, without opening a blocking dialog. Keep purchased pads hidden/disabled permanently for that plot owner. Reconstruct purchased models from saved IDs on claim.

### Exact proposed upgrade table (15 purchases)

Machine values are per 2-second cycle. Machine II for a species has different mechanical trim and output glow but uses the same original creature model; do not create six separate species.

| ID | Purchase label | Price | Prerequisite IDs | Effect |
|---|---|---:|---|---|
| P01 | Start Production — Toastobot Mk. I | 0 | Own plot | D1 active; $4/cycle (base $2/sec), first conveyor segment active |
| P02 | Toastobot Mk. II | 30 | P01 | D2 active; $8/cycle (base $4/sec) |
| P03 | Melongator Mk. I | 150 | P02 | D3 active; $12/cycle (base $6/sec) |
| P04 | Melongator Mk. II | 650 | P03 | D4 active; $20/cycle (base $10/sec) |
| P05 | Fridgeshark Mk. I | 2,000 | P04 | D5 active; $32/cycle (base $16/sec) |
| P06 | Fridgeshark Mk. II | 6,500 | P05 | D6 active; $56/cycle (base $28/sec) |
| P07 | Value Amplifier I | 350 | P03 | All machine base payouts multiplied by 1.25 |
| P08 | Value Amplifier II | 16,000 | P06, P07 | Replaces multiplier with 1.50; visibly upgrades amplifier |
| P09 | Laboratory Entrance Sign | 20 | P01 | Decorative facade and original lab sign |
| P10 | Toastobot Observation Chamber | 70 | P02 | Reveal animated Toastobot and its specimen card |
| P11 | Reinforced Lab Walls | 200 | P02, P09 | Partial perimeter walls, two windows, entrance opening |
| P12 | Melongator Observation Chamber | 350 | P03 | Reveal animated Melongator and its specimen card |
| P13 | Research Lighting and Pipes | 900 | P04, P11 | Trim, overhead lighting, cable ducts and pipes |
| P14 | Fridgeshark Observation Chamber | 1,500 | P05 | Reveal animated Fridgeshark and its specimen card |
| P15 | Director's Research Desk | 2,400 | P06, P09, P10, P11, P12, P13, P14 | Desk, instrumentation and completion focal point |

The six machines have a combined base output of $66/sec; with amplifier II, final nominal income is $99/sec. Verify actual income over observed elapsed time. Completion = all 15 purchases, regardless of the order in which optional decoration branches were purchased. P15 is a decorative capstone and does not grant completion by itself. No decoration affects money except the explicitly listed amplifiers.

**Balance target:** First paid upgrade feels immediate; each next income upgrade is more valuable, and all alpha purchases should be testable in roughly one short session (initial target about 8–12 minutes for attentive play, not guaranteed). Rebalance based on measured completion time and user feedback. If production becomes boring, adjust rates/prices before adding new systems. Future floors can extend progression after a fun alpha is proven. Do not design unnecessary waiting or forced grind.

## 5. Map and layout

### Campus layout

Build a single clean outdoor research campus in daylight. A central pedestrian promenade connects six independent plots. Place three plots on each side (2 x 3 arrangement) facing the central walk. Plot spacing of about 8 studs and a circulation path around 26 studs wide are recommended starting points. Orient mirrored plot templates with model transforms; do not create independent copies of all scripts. Use a small landscaped spawn plaza in the center, trees, low planters, paving, directional signs and a distant skyline. Campus decoration is subordinate to individual laboratories. No roads with moving traffic, NPCs, vehicles or open-world exploration.

The campus exterior must present the labs clearly on join. A free plot shows an obvious `CLAIM LAB` marker. Occupied plots show the owner's sign. Visitors may view purchased structures and display chambers, but may not claim, buy on, collect from, or otherwise modify another player's plot. Character collision between players should not impede normal movement; configure safe behavior using an appropriate tested Roblox approach. Use invisible boundaries only where necessary and avoid trapping players inside walls or models.

### Single plot blueprint

Recommended footprint: 78 studs wide (local X from -39 to +39) and 64 studs deep (local Z from -32 to +32). The plot local origin is centered on the floor, and +Z is the entrance/front. Use local coordinates for template anchors, not absolute world coordinates. Heights below are approximate design targets; adjust for avatar collision, camera and art quality, and record changes.

```
BACK (-Z)
+-------------------------------------------------------------------+
| P01   D1 --> |    |      MAIN AISLE      | P10  CH1               |
| P02   D2 --> |    |                      |                         |
| P03   D3 --> |    |                      | P12  CH2               |
| P04   D4 --> |    |   WALKWAY            |                         |
| P05   D5 --> |    |                      | P14  CH3               |
| P06   D6 --> |    v      P07   P08       | P15  Desk / decor      |
|             COLLECTOR   CASH PAD         |                         |
|                  OWNER SIGN / ENTRANCE / CLAIM                    |
+-------------------------------------------------------------------+
FRONT (+Z)
Note: decorative purchase pads P09, P11 and P13 are omitted from this
schematic for readability; use all local-coordinate anchors below.
```

Anchor specification (X/Z in studs relative to plot center):

| Object | Position / arrangement |
|---|---|
| Main conveyor | center x=-8, from z=-24 to z=+24, 4 studs wide, about 1 stud high; segmented visual geometry, single logical route |
| D1–D6 machines | center x=-19; z=-22,-14,-6,+2,+10,+18 respectively; each machine approx. 7 x 6 studs footprint, 6–8 studs tall |
| Dropper pads P01–P06 | x=-30, aligned to corresponding machine z; keep clear walking access |
| Collector | x=-8, z=+25; visible intake chute, no player standing on conveyor required |
| Cash collection pad | x=-1, z=+27, large bright pad, about 5 x 5 studs |
| Amplifier I/II pads | x=+6 and +13, z=+22, spaced so the avatar cannot trigger both accidentally |
| Three chamber anchors | x=+23, z=-18,-5,+8; chamber bases about 8 x 8 studs, 8–10 studs high |
| Chamber purchase pads P10,P12,P14 | x=+14, z=-18,-5,+8; adjacent to corresponding chamber |
| Entrance (clear passage) | x=0,z=+32; at least 10 studs wide |
| Claim pad, only when unowned | x=0,z=+30; removed/disabled immediately after claim |
| P09 entry-sign pad | x=+20,z=+28 |
| P11 wall pad | x=+31,z=-26 |
| P13 lighting/pipes pad | x=+31,z=+19 |
| P15 director-desk pad | x=+22,z=+19; desk anchor near x=+27,z=+25, do not overlap collector or entrance |
| Main aisle | clear 8–12 stud walking corridor between belt and right-side displays; never spawn a pad/model that blocks entrance or collector |

This is a schematic layout, not sacred geometry. Test walking and camera angles in Studio. If anchors overlap, resolve the layout and document the updated anchors before replicating the plot. Purchase pads appear only when their prerequisites are satisfied. Do not display all fifteen pads at once on a new plot.

Template cutover: empty plot includes the floor slab, claim/owner marker, collector, initial inactive conveyor frame, and fixed pads/anchors. Machines, chamber models, facade, walls and interior decoration appear only when their corresponding purchase is completed. Make wall/window pieces low or open enough for third-person camera visibility. Do not reset or rebuild the entire plot when buying one item.

## 6. Visual design system

**Art direction:** A bright, futuristic, toy-like research laboratory. Not horror, not gore, not photorealistic. Use exaggerated silhouettes, rounded industrial shapes, soft light with a few strong glowing accents, satisfying mechanical movements, and expressive original character faces. The laboratory should look like a premium polished casual Roblox game, not a collection of default rectangular bricks. Ensure elements remain readable on low-resolution mobile screens.

### Palette

| Use | Color |
|---|---|
| Deep structural navy | #1A2942 |
| Main wall/metal white | #E8F1FF |
| Cool metal blue | #5289BC |
| Bright cyan energy | #41E6F1 |
| Warm yellow/amber | #FFD35B |
| Slime green | #72E68D |
| Purple research light | #AA78F5 |
| Coral accent | #FF8579 |
| Near-black text | #172337 |

Main surfaces should be matte/smooth rather than all Neon material. Reserve emissive accents for status indicators, collector energy, capsule glow, active scan lights, and chamber rims. Use a restrained hierarchy of lights; avoid heavy bloom and flashing effects. Preserve high contrast and show status with icons/text, not color alone. Avoid busy fake labels or tiny unreadable text. Use actual readable UI for labels.

### Shape language

- Machines: chunky, rounded rectangles and cylinders with dark inset panels, thick corner rails and a glowing internal window. A few bolts/vents create recognizable industrial detail without excessive geometry.
- Laboratory: bright flooring with navy border, light-blue perimeter elements, window frames and clean cable ducting; open ceiling or selective overhead fixtures to preserve camera sight lines.
- Creatures: chunky toy silhouettes, small limbs, oversized eyes, asymmetric humorous details, friendly expressions. Design each silhouette to be recognizable at 64 px icon size.
- Capsules: 1–1.4 stud clear/translucent rounded cylinder or sphere, color-coded core per species; cap and thin rim. One reusable mesh/part assembly with color variation; no detailed creature rig for each moving output.
- UI: simple navy translucent cards, white text, rounded corners, yellow cash emphasis, readable numbers, concise icons, large touch targets.

### Asset generation workflow

Use ForgeGUI MCP only for capabilities actually available in the connected session. It is ideal for generating promotional artwork, species icon designs, consistent UI icon sheets, backgrounds or approved concept references; functional Roblox GUI/buttons must be actual Studio objects. Do not assume a PNG is an editable UI or that every 3D model can be directly imported through ForgeGUI. For the three gameplay creatures and machines, prefer reusable Roblox geometry/procedural construction or an approved 3D asset workflow. Do not import unknown third-party scripts or unverified IDs. No generated asset is considered delivered until its actual appearance and integration are inspected.

Start with a small art approval set: (1) one lab exterior/interior concept keyframe; (2) one consistent three-creature lineup with front and side reference, if supported; (3) one production-machine and chamber concept sheet; and (4) one HUD mockup/icon style. Ask before incurring paid generation credits according to the owner's budget. After approval, reuse shapes/colors, rather than repeatedly generating different art directions. Keep an asset registry with stable asset ID, source, approval state, use, and generation cost if observable. Derive UI icons from approved characters, not from unrelated stock imagery.

## 7. Original creature specification

These are ORIGINAL working character names and design briefs. Avoid recognizable copies of existing memes or franchise designs. The humor comes from mixing everyday objects and animal-like behaviors.

All three models should work as stand-alone models. Use a clear root/pivot at floor contact, facing local forward; predictable orientation, consistent scale, no scripts hidden inside models. Use anchored display geometry with lightweight tween/joint animations or a tested rig; visual-only characters must not award money, block the walkway or require pathfinding. Keep parts/meshes and material variants modest; target mobile stability rather than arbitrary polygon counts. Display height 3–4 studs inside chamber; icon preview presents the complete silhouette. Do not build complicated walking NPCs in alpha.

### Species 01 — TOASTOBOT

**Identifier:** `toastobot`  
**Theme:** Toast + retro little laboratory robot  
**Discovery:** Toastobot machines P01/P02; chamber displayed after P10  
**Personality:** Cheerful, eager to help, slightly clumsy.

- Body: tan rectangular loaf-shaped torso with a rounded darker-brown crust edge (approx. 2.2 studs tall and 1.8 studs wide). Front has two large cream eyes, dark navy pupils and a small smiling mouth. Use simple inset/slightly raised face pieces, not tiny text.
- Legs: two compact spring-like mechanical legs; rounded blue/silver feet with orange toe plates. Ensure balanced stance at floor height.
- Arms: short silver articulated arms ending in chunky oven-mitt-like pads; no sharp claws. Arms can be one main piece and simple cuff.
- Accent: one spring antenna topped with a warm yellow glow; two toast-style top slots with soft brown trim. No real appliance logos.
- Palette: golden bread #E9B66C, toasted crust #A96435, cream #FFF0C9, cool metal #7895AC, deep blue #273C56, energy yellow #FFD35B.
- Silhouette: upright rounded rectangle, distinctive antenna, big eyes and two squat legs.
- Idle loop (3–4s): gentle squash/bob, antenna wiggle; one periodic cheerful pop with arms lifted, then settle. Motion stays safely within chamber.
- Personality audio: short original cheerful mechanical chirp/playful pop; use approved audio or available original sound, do not invent asset IDs.
- Production capsule: amber translucent shell and golden core. Mk. II machine adds cyan corner armor and a second status bar while retaining the amber species identity.
- Chamber card: `Toastobot` / `The enthusiastic toast-powered helper.`

### Species 02 — MELONGATOR

**Identifier:** `melongator`  
**Theme:** A round watermelon with a playful baby crocodile silhouette  
**Discovery:** Melongator machines P03/P04; chamber after P12  
**Personality:** Sleepy, snack-loving, unexpectedly bouncy.

- Body: broad oval watermelon torso, approx. 2.8 studs long, 1.8 studs wide. Green surface with four or five broad darker-green curved stripes, painted geometry or a simple approved texture. Do not use tiny repeated patterns.
- Head: a small rounded crocodile head with a broad friendly snout, large curious eyes and a subtle grin; lime muzzle. No frightening teeth, gore or aggressive presentation.
- Limbs: four short rounded feet with pink or light green pads. Tiny curved tail, watermelon stripe continuing down it.
- Accent: a little curled green stem on the back and a single stylized pink watermelon-slice cheek detail. Preserve the readable fruit + animal silhouette.
- Palette: bright rind #75CC65, deep rind #319953, lime #B3F06D, pink fruit #FF8B9E, cream #FFF8D9, eyes #173A34.
- Idle loop (4–5s): slow breathing, tail swish, blink, then a little wobble and bounce. Use limited movement of feet/head for charm. Never make a realistic animal attack animation.
- Personality audio: soft bubbly chirp or sleepy yawn (original/approved; optional if unavailable).
- Production capsule: green transparent shell, lime core and tiny pink accent. Mk. II has white-blue reinforced trim and brighter green scan bar.
- Chamber card: `Melongator` / `Half fruit, half tiny reptile, all snack energy.`

### Species 03 — FRIDGESHARK

**Identifier:** `fridgeshark`  
**Theme:** Mini futuristic refrigerator fused with a gentle cartoon shark  
**Discovery:** Fridgeshark machines P05/P06; chamber after P14  
**Personality:** Dramatic, friendly, cool-headed, loves icy environments.

- Body: rounded upright refrigerator-like body about 2.7 studs tall, with a white/silver front panel, small blue handle and darker side panels. Do not add a recognizable brand or appliance logo.
- Head/front face: shark-inspired rounded nose emerging from the upper front panel, two oversize expressive eyes and a soft curved smile; a friendly silhouette rather than a realistic predator. No sharp teeth required.
- Fins: two soft blue side fins used as small arms; rounded dorsal fin sticks from top rear, small curved tail at rear. Use very simple separate pieces for fin movement.
- Legs/base: two stubby icy blue feet/skids, rounded; stable grounded stance.
- Accent: tiny blue snowflake badge (original geometric symbol), restrained frosty particle at an attachment point and one cyan status light. No large permanent particle cloud.
- Palette: ice white #ECF6FF, silver #A8C1D4, glacier blue #74C8F2, navy #22476C, cyan #41E6F1.
- Idle loop (4–6s): slight body rock, swimming-like fin flap, blink, small puff of frosty particles at infrequent intervals. Keep face visible.
- Personality audio: gentle fridge hum or friendly splash-like electronic chime, optional and low volume.
- Production capsule: cyan shell and icy-white glowing core. Mk. II uses purple/cyan energy stripe and reinforced shell while preserving the species color.
- Chamber card: `Fridgeshark` / `The coolest scientist in the laboratory.`

### Visual acceptance for each species

At normal shoulder-height gameplay camera, viewers can distinguish it without reading the name. Face is visible, proportions match the toy art style, body not obscured by status UI, animation has no unexpected clipping or jitter, no collision blocks players, and the model remains readable at smaller screen sizes. Match the HUD icon to the actual model. Show one lineup screenshot and a gameplay-scale screenshot of all three, not only zoomed-in concept images.

## 8. Models and mechanical animation

Build reusable model templates (list of expected deliverables):

| Asset | Requirements |
|---|---|
| Plot base | One reusable template floor, anchors and initial inactive equipment |
| Claim/purchase pad | One configurable template: inactive/ready, affordable, insufficient funds, purchased/hidden; labels actual UI |
| Dropper chassis | Rounded base, transparent inspection window, emitter at stable output anchor, 2–3 light accents; recolor variants rather than creating six incompatible assets |
| Feed arm/chute | Clear route from each dropper to conveyor; 1 animated piston/arm optional per active machine; no machine physics dependency |
| Conveyor kit | Reusable segments, side rails, direction arrows, animated belt/slats on clients; one route ID |
| Collector | Dark/navy frame, clear cyan chamber, intake chute, glow pulse on production; pending display and separately marked cash pad |
| Value amplifier | One small scanner gate/console near production route; two visual states; actual effect server-side |
| Observation chamber | Reusable base and frame, transparent shell with clear sight line, door seams, rim light, name/specimen card; species-swapped visual |
| Building kit | Entrance frame/sign, wall segments, window model, lights, pipes and ducts that appear at purchases |
| Director's desk | Rounded console, illuminated screen panel, a few science props, completion focal point; non-interactive in alpha |
| Capsule | Lightweight common model/geometry with species color; optional subtle pulse; no payout script attached |
| Campus kit | Spawn plaza, paths, planters, signs and background skyline; no elaborate unique environment generation |

Machine states: locked (model absent), active idle between emissions, emitting (short animation/light pulse), unavailable (only if a real state exists; no fake error mechanics). Use readable lights but don't rely on bright colors alone. A short `whoosh/pop` and play-local visual effect accompanies an emission. Tiny capsule models travel in a deterministic cosmetic route from each machine to the shared belt and toward collector; use client-side tween/pooling where practical, cap visible capsule count, disable unnecessary collision/touch/query and remove/recycle after travel. Vary timing subtly if this does not confuse observed money, but the server owns actual cycles.

On upgrade, play a brief `build-in` animation: part/model appears, 0.25–0.5s fade or scale/slide polish where safe, one sparkle pulse, purchase-confirmation chime, HUD notification, and next available pad revealed. Avoid camera seizure, screen shake, excessive flashing or long blocking animations. Important interactions must work while animations play. Only 3 display creatures per plot; their animations should share a small centralized visual controller or distance gating to avoid heavy cost across six plots.

## 9. User interface and sound

### HUD

- Top-left or safe-area anchor: `Cash` wallet value in large legible type, separate smaller `Ready to collect` pending amount. Use readable abbreviated thousands only when needed; exact cost and wallet available in purchase feedback.
- Top/near side: compact `Lab 0/15` completion with a subtle progress bar. Count every purchased ID including the free first machine.
- One short contextual objective, e.g. `Claim a lab`, `Start your first machine`, `Collect your cash`, `Buy another machine`. After onboarding, `Upgrade your lab` or the most useful next action; no endless repeating notification.
- Settings button: mute or adjust game music/SFX if implemented, toggle low effects if needed. Standard Roblox controls, menus and accessibility remain available.
- No shop, inventory, recipe, trading, currency conversion or rebirth screens in alpha.

### In-world interactions

- Claim pad: large readable `CLAIM LAB`, with a simple icon.
- Purchase pad: short upgrade name, price and clear required action. It shows a clear ready/affordable state, but don't hide price if unaffordable. Prerequisites not yet purchased mean the pad is not interactive/visible.
- Collector pad: `COLLECT CASH` and current pending value; when empty it is still recognizable but low-key.
- Plot sign: owner display name plus `Research Lab` and optional `15/15` completion.
- Chamber card: species name and one short funny line; use real readable text, not text baked into textures at tiny size.

### Mobile and audio

Design for touch screens, tablets and desktop, avoiding tiny UI targets and covering Roblox's built-in controls. Test at multiple viewport sizes. Cash feedback uses text and sound; do not rely only on sound. Use approved original or appropriately licensed background music/SFX; default to no music rather than copying a popular track. Sound categories: start, purchase, collect, machine emission, reveal, completion. Avoid constant overlapping machine audio from all six plots; distance-based volume and rate limiting recommended. All assets must be verified if imported.

## 10. Technical implementation and data model

Treat this architecture as a recommended modular baseline. Use Roblox Studio MCP to inspect the actual project before editing. Maintain consistent naming and avoid duplicate obsolete scripts. If a local source-control/Studio sync workflow is configured, document it; otherwise save safe private place checkpoints after milestone approval. Never publish without explicit owner authorization. Do not claim an MCP capability until observed.

```
ReplicatedStorage
  Shared/
    UpgradeDefinitions (ModuleScript)
    MachineDefinitions (ModuleScript)
    CreatureDefinitions (ModuleScript)
    ThemeConfig (ModuleScript)
  Remotes/
    StateChanged (RemoteEvent, server -> client)
    Feedback (RemoteEvent, server -> client)
    RequestState (RemoteFunction or bounded initial-state mechanism)
  ClientAssets/
    CapsuleVisualTemplate
    UIAssets
ServerStorage
  Templates/
    PlotBase
    DropperModel
    ConveyorSegment
    CollectorModel
    AmplifierModel
    ObservationChamber
    Creatures/ (Toastobot, Melongator, Fridgeshark)
    BuildingModules/
ServerScriptService
  Bootstrap.server.lua
  Services/
    PlayerDataService
    PlotService
    PurchaseService
    ProductionService
    EconomyService
    StateService
Workspace
  Campus
  PlotAnchors (six named anchors)
  ActivePlots (six instances)
StarterPlayer
  StarterPlayerScripts/
    HudController
    VisualProductionController
    TutorialController
StarterGui
  TycoonHUD
```

A validated alternative layout is permitted, but avoid separate money scripts for every purchase pad, duplicated server scripts inside each plot, or multiple sources of truth for cost/balance/multiplier. Keep server logic separate from client rendering. Prefer server-observed pad touch/interaction; if client requests are absolutely needed, validate ownership, distance, type, rate and prerequisites on server. Only authorized server code mutates money and purchases.

### Suggested configuration shapes (illustrative, not full implementation)

```lua
-- MachineDefinitions
return {
    D1 = { speciesId = "toastobot", upgradeId = "P01", cycleSeconds = 2, basePayout = 4 },
    D2 = { speciesId = "toastobot", upgradeId = "P02", cycleSeconds = 2, basePayout = 8 },
    D3 = { speciesId = "melongator", upgradeId = "P03", cycleSeconds = 2, basePayout = 12 },
    D4 = { speciesId = "melongator", upgradeId = "P04", cycleSeconds = 2, basePayout = 20 },
    D5 = { speciesId = "fridgeshark", upgradeId = "P05", cycleSeconds = 2, basePayout = 32 },
    D6 = { speciesId = "fridgeshark", upgradeId = "P06", cycleSeconds = 2, basePayout = 56 },
}
-- UpgradeDefinitions should encode the exact 15-row table above.
```

Profile example (server-only persisted values):

```lua
{
    schemaVersion = 1,
    cash = 0,
    pendingCash = 0,
    purchases = {}, -- set/dictionary keyed by purchased upgrade IDs, bool values
    tutorialComplete = false,
    -- No position, instance refs, visual capsules, machine objects or active plot ID saved.
}
```

Derive machine active state and multiplier from purchases; do not persist redundant values that may drift. Use stable IDs for species, upgrades and models so future collectible systems can reference them. Do not implement item-instance ownership or trading now; future secure trading will require a separately designed inventory, immutable item identity, atomic ownership changes, audit and duplication controls.

### Lifecycle and persistence

- Server initializes a plot template at each configured anchor once; unclaimed plots show claim marker only, with no production. Claim operation is atomic and assigns at most one plot to one player, at most one owner per plot.
- Load profile safely before enabling money/claim. If load fails, do not silently start a fresh writable profile and overwrite existing data; provide an understandable retry/rejoin state. Edit-mode tests use isolated test/mock data, not a live production store. Use versioned data, validation and appropriate session/concurrent-save safeguards. Avoid exposing raw data/errors to other players or saving secret keys.
- Restore cash, pending cash, purchase IDs and tutorial state after rejoining. Plot assignment is temporary and can be any available plot; reconstruct that player's unlocked visuals from the template and saved IDs. No profile is shared between users.
- Save periodically and on player leave/server shutdown using budget-aware retry/flush behavior. Avoid writing on every capsule or pad touch. Test save failures and protect against stale saves or concurrent sessions rather than treating failed saves as success.
- On leave, stop production, stop subscriptions/tweens, clear all purchased plot-specific instances and transient state, release ownership, reset collector and pads, and restore the template to unclaimed. An active player cannot claim a second plot. A new owner never inherits previous owner's cash/purchases.
- Respawn should restore the same session plot ownership; return player near their lab entrance where sensible. Do not duplicate production scheduler entries on respawn or repeated claim attempts.
- Avoid blocking production on client render, frame rate, or visual model arrival. In final checks, use observed counts/window to verify actual wallet + pending changes against the configured schedule.

## 11. Milestones, approval gates and team delegation

### Phase 0 — Setup and planning (no development changes yet)

Verify ForgeGUI and Roblox Studio MCP read-only; identify exact Studio target and confirm it is a private development place. Create concise `CLAUDE.md` and project assets/plan files (do not duplicate this specification); verify supported subagent/model settings. Confirm any uncertain technical capability, identify current limitations, summarize the plan and await owner approval. Do not spend ForgeGUI credits, publish, import assets or change the live place until authorized.

### Phase 1 — Gray-box functional proof, ONE plot

Build one functional plot with simple placeholder geometry, claim, P01/P02, 2-second production, collector, cash wallet, validation, respawn behavior, HUD and two purchases. Test end-to-end with correct arithmetic; no final graphics. Deliver one playable private iteration, screenshots, actual console/test evidence and a short known-issues list. Stop and ask for approval.

### Phase 2 — Production system and alpha economy

Implement the complete 15-row upgrade tree, data-driven six machines, two amplifiers, decorations/placeholders, all three chamber placements, completion and persistence logic. Keep one plot initially for dependency/economy testing. Validate progression paths, no soft-locking and actual earning rates. Confirm balance target with timed playtest or simulated arithmetic plus an observed walkthrough clearly labeled. Stop for approval.

### Phase 3 — Art direction and vertical slice

Request/approve a small concept set (Section 6), then polish one complete laboratory: actual three creature models, reusable variants, cells, capsules, animated conveyor, building kit, HUD treatment, camera and sound. Inspector checks one lab at gameplay distance as well as close-up. No six redundant art builds. Stop with screenshots and a playable build; revise targeted findings until CEO approves.

### Phase 4 — Full six-plot alpha and QA

Instantiate the approved template at six anchors, add the campus, verify multiplayer ownership and profile restoration, test target screen sizes/performance, fix bugs, and complete the acceptance checklist below. Save a verified private build and provide exact version/screenshot/test summary. Stop at alpha signoff; do not release or add subsequent systems automatically.

### Team and efficiency

The main Claude Code session is Project Manager/lead implementer. Use Sonnet for the manager and standard development/design/art tasks where available; Haiku for routine test summaries and simple inspection, with Sonnet for important QA/security work; optional Opus specialist only when difficult issues justify it and owner approves. Configure actual project subagent definitions in `.claude/agents/` with explicit model settings. Use independent specialists only when there is a clean benefit; do not run every employee constantly. The lead exclusively coordinates live Roblox Studio changes; no simultaneous writers into the same place. Agents get only relevant spec sections or stable file references and concise acceptance criteria. Preserve decisions in local docs rather than repeating this master document. Favor direct tool-backed verification and concise summaries over long debates. Limit repetitive fix loops to two before escalate. Do not treat compression plugins as guaranteed token savings or permit them to discard visual/test evidence that matters. Track available AI and asset-credit usage without inventing measurements.

Suggested project files: `CLAUDE.md` (short persistent rules), this master spec (authoritative design), `PLAN.md` (approved phase and tasks), `ASSET_REGISTRY.md`, `QA_REPORT.md`, `DECISIONS.md` and `CHANGELOG.md`. Update only files that actually changed. Keep summary documents short. Record any deviation from this spec and whether approved. If a real ambiguity remains, ask only an essential question, not a long redundant interview.

## 12. Acceptance checklist and tests

Report each test as PASS, FAIL, or NOT RUN. A screenshot alone is not proof of a correct economy, and passing arithmetic alone is not proof of good visual quality. Capture screenshots at representative gameplay distance; use short video only if animation cannot be evaluated from screenshots. Record exact observed results where possible.

### Gameplay / economy

- New user starts $0 wallet / $0 pending; a free claim is obvious. Can claim exactly one available plot. No production before P01.
- P01 costs $0, unlocks D1 once, and starts correct 2-second production. Observe expected pending cash after a known number of completed cycles. Repeated touch cannot unlock or add production twice.
- Cash collector transfers pending exactly once; zero balance does not generate money. Two machine cycles or collector visual collisions cannot duplicate cash.
- P02 is locked until P01; costs exactly $30; failed purchase preserves balances. P03–P06 and P07/P08 prerequisites and costs match table. Buying Amplifier II replaces multiplier rather than stacking; at full output expected nominal $99/sec.
- Every decorative purchase appears correctly, spends exact cost and adds no hidden revenue. Buying any optional branch in allowed order never blocks the next required upgrade. P15 alone does not complete the lab. All 15 IDs => completion exactly once.
- Camera, respawn and tutorial do not block progression. The first paid purchase is understandable without reading long text. Observe completion time; report if too fast/slow, do not silently inflate prices.

### Ownership / persistence / stability

- Two players cannot claim the same plot; one player cannot claim two. Spectator cannot collect someone else's cash, trigger their purchase or alter their creatures even if touching pads or firing invalid requests.
- Leaving releases/reset plot; new owner sees a clean plot and their own profile only. Existing users rejoin with exact saved money, pending cash and purchase state (test in approved isolated mode). No offline growth. Simulated failed load does not overwrite real profile with defaults.
- Invalid IDs, negative/huge price or client-defined money, distance bypass, repeat remote/interaction spam, simultaneous collection/purchase, duplicate request and respawn do not grant unauthorized resources. Sanity-check all server mutation paths.
- Test all six plots active with multiple machines and creatures where environment permits. Verify no uncapped moving capsules, excessive particles, repeated timers or persistent cleanup leaks. Record actual performance observations and limitations; do not invent FPS or benchmarks.

### Art / UX

- At default gameplay camera, each species is identifiable and meets the brief; displays and purchase labels fit, no clipping or obscured entry.
- New lab is an attractive but clearly unfinished campus plot; each purchased upgrade visibly appears. Completed lab has a coherent color/style, clean lighting and readable hierarchy. No generic placeholder models remain in visual signoff except explicitly approved exceptions.
- Conveyor visually routes toward collector; no capsules fall or collide with player. Frequent motion is smooth, lightweight and not overwhelming. Equipment animation is clear without distracting screen shake, intense flashing or intrusive audio.
- UI cash values, pending, lab count and progress match server state; readable against bright/dark backgrounds and at phone/tablet/desktop widths. Standard Roblox controls are unobstructed. No dead buttons or misleading UI.
- Art assets are original or appropriately sourced/approved, with known import origin. No fabricated asset IDs, unreviewed Toolbox scripts, or hidden dependencies.
- Console has no unresolved critical errors during observed tests. If Studio MCP cannot perform a specific multiplayer or persistence check, label NOT RUN and give a precise manual test for the owner; do not imply it was performed.

## 13. Future expansion only (not alpha)

Potential next floors/theme packs: containment facility featuring new chamber variants, underground experiments, research tower, space laboratory. Rebirths can reset approved lab purchases in exchange for a balanced permanent progression reward after the core loop is proven. Rebirth progression must be a separately approved spec. Avoid forced resets or deliberately frustrating grinding. The eventual collectible economy can let players obtain cosmetic miniatures of discovered species through clear earned achievements, display them and trade duplicate items; preserve standard tycoon progression regardless of trading. Design the inventory/trade transaction system separately before beta, verify platform rules, keep purchases/real-world exchange out of scope, and provide clear dual confirmation and transaction integrity. Do not implement any of this early just to advertise it.

## 14. Deliverable report after each phase

Return only a concise practical milestone report with: build/version, implemented features, playable location/state (private), relevant screenshots, observed test results and unperformed tests, unresolved issues, deviations/decisions requiring approval, available tokens/credits metrics or `not observable`, and next proposed phase. Save the milestone checkpoint as supported by the environment. Stop and allow the CEO to approve or request changes. The objective is a properly functioning, original and visually appealing tycoon, not maximal feature count.

## 15. Starting instruction for Claude Code

Read this document once as the authoritative brief. Create or update the short `CLAUDE.md` and the project-specific task/decision documents referencing it. Verify the two MCP connections read-only and confirm the target development place. Present the Phase 0 plan, the proposed exact alpha scope, and any genuine blockers. Wait for explicit approval before making Studio edits or spending generation credits. Do not start Phase 2 while Phase 1 is still under review, do not add beta features, and do not publish. In later sessions consult the relevant sections rather than summarizing the whole document repeatedly.
