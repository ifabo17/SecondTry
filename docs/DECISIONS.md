# Decisions and deviations

| # | Date | Decision | Spec ref | Approved? |
|---|---|---|---|---|
| D1 | 2026-12-19 | Luau source is kept in `src/` in this repo as the canonical copy; the lead syncs it into Studio via the Studio MCP. No Rojo unless the CEO already uses it. | §10 | Approved 2026-12-19 |
| D2 | 2026-12-19 | Phase 1 profiles are in-memory only; DataStore persistence arrives in Phase 2 as the spec schedules it. | §11 | Approved 2026-12-19 |
| D3 | 2026-12-19 | Lead session runs on Opus 5.5 (the thread's model), not Sonnet as §11 suggests. Specialists use Sonnet/Haiku as specified. | §11 | Approved 2026-12-19 |
| D4 | 2026-12-19 | Claim pad (0,30) and cash pad (-1,27) overlap; cash pad is hidden until claim and claim pad hidden after, so they never coexist. Anchors otherwise unchanged. | §5 | Pending |
| D5 | 2026-12-19 | Pads are detected by a server scan of HumanoidRootPart positions (edge-triggered on entering), not Touched events or client remotes. | §4, §10 | Pending |
| D6 | 2026-12-19 | `TycoonHUD` ScreenGui is built by `HudController` at runtime instead of a StarterGui instance, so all UI lives in source. | §10 | Pending |
| D7 | 2026-12-19 | Phase 1 capsules render only for the plot owner; distance-gated visuals for visitors come in Phase 3/4. | §8 | Pending |
| D8 | 2026-12-19 | Value amplifier is a scanner gate straddling the belt at local z=+20 (spec gives no anchor); pads stay at (6,22)/(13,22). | §5, §8 | Pending |
| D9 | 2026-12-19 | Walls: low (4 studs) back/side walls, two glass windows in the back wall, front opening x −22…+26. Entrance arch posts at x=±6 (≈11 stud clear passage) so they clear the owner sign. Lamp posts at x=−25.5 between machine pads and machines. | §5 | Pending |
| D10 | 2026-12-19 | In Studio / unpublished places persistence uses an isolated in-memory mock with failure injection (ServerStorage attribute `MockDataFail`); live servers use DataStore `BLT_Profiles_v1` with a session lock. | §10 | Pending |
| D11 | 2026-12-19 | Completion time is shown only when all 15 were bought in one session starting from an empty profile; otherwise it is omitted rather than guessed. | §3 | Pending |
| D12 | 2026-12-19 | Creature display names changed to Tostolino Bip Bop / Angurino Snappalino / Squalino Ghiacciolo with signature voice lines and sillier meme-able poses (popping toast, yawning snap-bounce, sunglasses + popsicle). Stable IDs toastobot/melongator/fridgeshark unchanged. Still original designs. | §7 | Approved 2026-12-19 |
| D13 | 2026-12-19 | Research Tower spec v2 (60 buttons, 3 floors + roof, 6 species, 12 machines, amplifier x1.25/x1.5/x2) replaces the 15-button alpha; Angurino becomes a watermelon turtle (Phase 3c art). | §2, §4, §5, §11 | Approved 2026-12-19 |
| D14 | 2026-12-19 | Saves move to schema 2. Alpha IDs map to tower IDs (P11 → T06+T11, P15 → T19 Reception Desk); T28 and T19 are kept even if a migrated save lacks their new prerequisites. | §10 | Pending |
| D15 | 2026-12-19 | One amplifier gate on the ground belt upgrades through all three tiers (the T28/T48 buttons sit upstairs). Upper floors have their own belts; capsules drop down glass tubes to the ground-floor collector (floor 2 tube is the T26 button). | §8 | Pending |
| D16 | 2026-12-19 | Entrance sign moved in front of the plot edge (z +37) as an arch over the path, so it clears the floor 2 slab and balcony. Purchases also require being on the pad's storey (±8 studs vertically). | §5, §4 | Pending |
| D17 | 2026-12-19 | Each species plays its own ForgeGUI unlock voice (falls back to the shared chirp at its pitch), and the specimen-card catchphrases were removed; cards show the name only (CEO request). | §7, §9 | Approved |
