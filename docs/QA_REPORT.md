# QA report

## Phase 0 — tool verification (2026-12-19, read-only, no credits)
| Check | Result | Evidence |
|---|---|---|
| ForgeGUI MCP reachable | PASS | `asset_capabilities` v6 returned; `style_list` empty |
| ForgeGUI image/GUI/3D/music/SFX generation tools present | PASS (listed, not called) | Tool schemas loaded; no paid call made |
| ForgeGUI Roblox publish connection | PASS | One active OAuth "Roblox account" connection (user creator), Model/Image/Audio |
| ForgeGUI limits noted | Info | Animation upload/retarget, mesh-UV textures, group publish: unavailable. Rig output targets provider rig, not R15 |
| Roblox Studio MCP reachable | NOT RUN | No Studio MCP tools in the cloud session; device reports no local MCP servers to this session |
| Private dev place identified | NOT RUN | Depends on Studio MCP |
| Subagent model settings | PASS | `sonnet`, `haiku`, `opus` aliases supported; set in `.claude/agents/*.md` frontmatter |

## Phase 1 — offline checks (2026-12-19, no Studio)
| Check | Result | Evidence |
|---|---|---|
| All `src/` Luau files compile | PASS | `luau-compile` on every file, 0 errors |
| Economy rules (`tests/run.sh`) | PASS 61/61 | Costs, prereqs, integer payouts, 66 → 82.5 → 99 $/s, Amp II replaces, completion only at 15, P15 alone incomplete, no soft-lock, P01 shows alone |
| Simulated completion time | Info | 678 s of income (~11.3 min) buying cheapest available, excluding walking. Within the 8–12 min target, not a playtest |
| In-Studio play tests | See below | Run 2026-12-19 in local place `BrainrotLabTycoon_dev.rbxl` |

## Phase 1 — Studio play tests (2026-12-19, local place `BrainrotLabTycoon_dev.rbxl`, no credits)
Studio scripts are byte-identical to `src/` (18 files, length + djb2 hash vs git HEAD). Walking simulated by pivoting the client character onto pads; state read from `StateChanged` / `Feedback` on the client.

| Test | Result | Observed |
|---|---|---|
| T1 boot, new player | PASS | "[Bootstrap] ... server ready", no script errors. Cash 0 / pending 0; still 0 / 0 after waiting before claim |
| T2 claim Plot1 | PASS | Owner set; sign "<DisplayName>'s Research Lab"; visible pads: CashPad, Pad_P01 only |
| T3 P01 | PASS | One D1 model; P01 purchased; 4 cycles in 10.02 s (client clock from purchase toast) → pending 16 = 4 × 4. Re-entering the P01 spot: no feedback, no change |
| T4 P02 with cash 0 | PASS | Not purchased; cash 0 → 0; pending not reduced; feedback `insufficient` needed=30 cost=30, toast "Need $30 more" |
| T5 collect | PASS | Pending 84 → collected 84 → cash 84, pending 0. Immediate re-entry: `noCash`, cash 84 → 84 |
| T6 P02 | PASS | Cash 84 → 54 (−30); one D2 model; 6 rapid off/on re-entries: 1 purchase event, cash stays 54. Income 60 in 10.2 s = 12 per 2 s (D1/D2 phases offset, sometimes two events 4 + 8) |
| T7 respawn | PASS | Respawn after 3.4 s at (0, 3.1, 36) = plot entrance; still owner; 60 in 10 s = 12 per 2 s, no duplicate schedule |
| T8 restart | Info | New play session: cash 0, pending 0, nothing purchased (in-memory profiles, expected in Phase 1) |

Screenshots: `docs/screenshots/phase1/S1_unclaimed.jpg`, `S2_after_P01.jpg`, `S3_after_P02.jpg`.

Known issues
- Claiming fires a spurious "No cash ready": the cash pad (shown on claim) overlaps the claim pad (D4), so the next pad scan counts it as entered and calls collect with 0 pending. Its toast replaces "Lab claimed!". Proposed fix: on a successful claim, treat pads the player already stands in as occupied.
- Capsules render near-grey (Glass + 0.2 transparency washes out the species colour).

## Phase 1 — fix verification (2026-12-19, commit 41b1108, local place, no credits)
Studio copies of PlotService, VisualProductionController, TutorialController match `src/` (length + hash, LF-normalised); place saved.

| Test | Result | Observed |
|---|---|---|
| Claim feedback | PASS | Only `claimed` event (no `noCash`) over 3 s on the pad; toast "Lab claimed!", cash 0 / pending 0 |
| T3 P01 | PASS | 4 cycles in 10.01 s → pending 16 = 4 × 4; one D1 model |
| T5 collect | PASS | Pending 40 → `collected` 40 → cash 40, pending 0; re-entry 0.8 s later: `noCash`, cash 40 → 40 |
| T6 P02 | PASS | Cash 40 → 10 (−30); one D2 model; 6 rapid re-entries: 1 purchase event, cash stays 10 |
| Capsule colour | PASS | Capsules SmoothPlastic, opaque, Toastobot colour (screenshot S4) |

Screenshot: `docs/screenshots/phase1/S4_after_fixes.jpg` (objective shows "Collect your cash" with pending > 0). Both earlier known issues resolved.

## Phase 1 — final regression (2026-12-19, commit 930145b, local place)
All 18 scripts in `BrainrotLabTycoon_dev.rbxl` match `src/` by hash. PASS: claim (only `claimed`), P01 +4 every 2 s (4…20 over 10.05 s), P02 refused at $0 (needed 30), collect 40 → 40, P02 40 → 10, income 12/cycle (36 in 6.1 s), dead body on cash pad for 3.2 s collects nothing, respawn at entrance (0, 3.1, 36) still owner at 12/cycle, console clean.

NOT RUN in Phase 1 (single-player Studio test): second player claiming the same plot / visitor touching owner pads, leave → plot reset for a new owner, rejoin restore, DataStore failure. Manual check for the CEO: Studio → Test → Clients and Servers → 2 players; player 2 steps on player 1's pads and cash pad, nothing should happen.

Known issues
- A player who stops exactly on the edge where the claim pad and the cash pad overlap may see one "No cash ready" toast right after claiming. Cosmetic, no money effect.
- Gray-box art only (expected until Phase 3). Capsules render only for the plot owner (D7).

## Phase 2 — Studio play-test (2026-12-19, commit a5f3447, local place, no credits)
All 19 scripts in `BrainrotLabTycoon_dev.rbxl` match `src/` (length + djb2, LF-normalised), incl. new `ServerStorage.Templates.BuildingKit`; place saved. Walking simulated by pivoting the client character onto pads (stepping off to a neutral spot between pads); state read from `StateChanged`/`Feedback` on the client. Server state read/injected through a temporary play-session-only Script (`QA_TestHook`, never in Edit/src), because `execute_luau` requires give a separate, uninitialised module copy.

| Test | Result | Observed |
|---|---|---|
| P1 boot | PASS | `[PlayerData] using isolated in-memory mock store`, `[Bootstrap] … ready`, no errors |
| P2 full timed run (no injected cash) | PASS | 15/15 in 684 s (sign: "Completed in 11:24"); every delta = −cost; every expected model present; visible pads = available list at every step (0 mismatches, max 4 visible); `complete` once; owner sign "… Research Lab  15/15" |
| P2 income | PASS | After P06+P07: 825 in 10.21 s = 5 × 165. After P08: 990 in 10.21 s = 5 × 198 ($99/s). 132 measured in P3 (cheapest-first order buys P07 before P06) |
| P3 P15 early | PASS | With P01–P06, $90,670: no P15 pad; server tryPurchase at its spot → false, cash unchanged |
| P3 P08 without P07 | PASS | No P08 pad; tryPurchase → false, cash 90,670 unchanged. Income P01–P06 without P07: 1320 in 20.02 s = 10 × 132 |
| P3 insufficient | PASS | Cash 10: step on P07 → `insufficient` (needed 340); tryPurchase same frame → cash 10→10, pending 182→182 |
| P3 decor-first order | PASS | P01,P09,P02,P10,P11,P03,P12,P04,P13,P05,P14,P06,P15,P07,P08 (injected $100,000): each delta = −cost, no soft-lock, `complete` once |
| P4 persistence round-trip | PASS | release+unload, 5 s wait, load: cash 90 / pending 4359 / 15 purchases identical (pending did not grow); reclaim rebuilt 15 models (Amplifier L2, CompletionSign), sign 15/15, only `claimed` feedback |
| P5 failed load | PASS | 4 attempts warn, state `loadFailed`, objective "Couldn't load your lab. Please rejoin.", claim pad does nothing; cleared → reload: cash 90 / pending 5151 / 15 purchases (not reset) |
| P6 failed save | PASS | Unload with save failure: 3 warnings, no crash (6.0 s); reload → previous saved data (cash 90, pending 5151) intact |
| P7 cross-server session lock | NOT RUN | Needs a second server; the mock store is a module-local table with no safe way to plant a foreign lock without editing src. Manual: test in a published private place with two servers, or add a test-only lock injection flag |
| P8 console | PASS | Only the expected injected-failure warnings |

Purchase timeline (P2, seconds since claim / cash before → after): P01 2.5 0→0 · P09 14.6 20→0 · P02 30.6 32→2 · P10 44.6 78→8 · P03 68.8 152→2 · P11 87.0 206→6 · P07 117.1 366→16 · P12 140.6 370→20 · P04 182.9 650→0 · P13 217.1 910→10 · P05 290.9 2045→45 · P14 326.4 1715→215 · P06 461.0 6580→80 · P15 490.9 2485→85 · P08 684.8 16090→90.

Screenshots `docs/screenshots/phase2/`: `mid_p05_thirdperson.jpg`, `mid_p05_overview.jpg` (injected cash, 10/15), `complete_overview.jpg`, `chambers_row.jpg`, `hud_complete.jpg`.

Known issues (minor, no fix applied)
- When a load fails mid-session (test-only path), the HUD keeps the last cash/pending/"Lab 15/15" numbers next to the failure objective. On a real join there are no previous numbers.
- The completion time is shown whenever the lab was built from an empty purchase list in one session; injected cash in tests also gets a time ("0:39").
- Phase 1 note still applies: claim-pad/cash-pad edge can give one "No cash ready" toast (seen once at 0.4 s, no money effect).

### Phase 2 review notes (lead)
- Longest wait in the run: 194 s saving for P08 ($16,000) at $82.5/s, after P15. Candidate for a price tweak if the CEO wants (balance only).
- Overhead lamps and Mk. II neon trim read too bright in the overview; Phase 3 art pass will tone lighting down.

## Phase 3 — art vertical slice, Studio play-test (2026-12-19, commits 04903fb + animator fix, local place, no credits)
All 24 scripts in `BrainrotLabTycoon_dev.rbxl` match `src/` (length + djb2, LF-normalised), incl. new `ServerStorage.Templates.Art` (Parts, Creatures, LabKit, Environment) and `StarterPlayerScripts.CreatureAnimator`. Eight existing scripts were stale (incl. the D12 renames) and were updated; five are new. Place saved, Studio left in Edit. Cash injected through the play-session-only `QA_TestHook` (never in Edit/src). No generation, import or publish calls.

| Test | Result | Observed |
|---|---|---|
| V1 console | PASS | Two runs: only `[PlayerData] … mock store` and `[Bootstrap] … ready`. One Studio-plugin line about the camera type that my capture tool reset (not a game script) |
| V2 walk onto plot | PASS | `Humanoid:MoveTo` from spawn (0, 3.3, 52) to the claim pad, no teleport: reached in 2.6 s, Y 3.3 → 4.2 over the entrance ramp, `MoveToFinished` true, only `claimed` feedback |
| V3 regression | PASS | P01: +4 at 2.08 / 4.01 / 6.08 / 8.05 / 10.03 s. Collect: pending 20 → `collected` 20 → cash 20, pending 0. P02 at $20 refused (`insufficient`). At $48: 48 → 18 (−30). Capsules (shell + core, Tostolino colours #E9B66C / #FFD35B) machine → belt → collector; 17 belt slats; collector core pulse 0.25 → 0.05 → 0.25; build-in slide on D2 (pivot Y −0.5 → 1.67 overshoot → 1.50) |
| V4 all 15 visuals | PASS after fix | Order P09,P10,P11,P03,P12,P04,P13,P05,P14,P06,P07,P15,P08: every delta = −cost, `complete` once, 15 models present, Amplifier level 2 |
| V4 creatures | PASS after fix | On pedestals (feet at pedestal top 2.60), look vector (−1, 0, 0) = facing the aisle, bounding boxes inside the glass with ≥ 1.6 stud margin. Idle motion over 5 s: antenna 22.7° wiggle, toast slice up 0.70, bread bounce 0.17; tail swish 41.3°, lids blink 0.34, body bounce 0.34; fin flap 12.5°, tail 26°, body rock 3.3°, frost emitter present. 8.8 s video recorded (local file, not in git) |
| V4 specimen cards | PASS | Name + line readable at gameplay distance and close up (screenshots 3, 4a–c) |
| V4 pads / entrance / collector | PASS | No purchased/static part overlaps any of the 15 pad spots (4×4, 6.4 high), the cash pad, the claim pad or the entrance corridor (x −5..5, z 30..36) |
| V4 camera | PASS | Third-person camera stays at 12.5 studs at the back wall windows, solid back wall, side wall and behind a chamber (walls are 4 high, camera passes over; glass doesn't pop it) |
| V5 part count | Info | 501 BaseParts under `ActivePlots.Plot1` when complete (75 collidable) |
| V5 capsule cap | PASS | Max 9 capsule cores in `LocalVisuals` over 10 s at full production (cap 24) |

Bug fixed (1 attempt): `CreatureAnimator` built its tag list with `table.insert(e.anim, nil)`, which is a no-op in Luau, so animation tags shifted onto the wrong parts (Tostolino's face plate and a toe rotated 14° with the arm pop; `bug_before_fix_tostolino.jpg`). Now indexed by part number; re-test shows no untagged part rotating.

Screenshots `docs/screenshots/phase3/`: `1_entrance_thirdperson.jpg`, `2_overview_complete.jpg`, `3_chambers_lineup.jpg`, `4a_tostolino_closeup.jpg`, `4b_angurino_closeup.jpg`, `4c_squalino_closeup.jpg`, `5_machines_mk1_vs_mk2.jpg`, `6_amplifier_l2_capsules.jpg`, `7_hud_closeup.jpg`.

NOT RUN: real-device mobile FPS and readability (Studio desktop only); second player viewing another owner's creatures (animator is distance-gated at 90 studs).

Visual tuning ideas (not changed)
- The owner sign at the entrance hides the collector and belt end from the entrance camera; could move it beside the arch or lower it.
- Toastobot capsule shell (#E9B66C glass) almost disappears on the dark belt; only the yellow core reads. A slightly more opaque shell would help.
- The glass door seams read as two dark bars right in front of each creature at close range; thinner or off-centre seams.
- Specimen card text is small in the 3-chamber lineup; a slightly larger card or a short billboard above the cap.
- "Laboratory Complete!" board near the desk is cut off at the right edge from the lineup camera; fine in normal play.

## Phase 3b — Gray-box Research Tower (2026-12-19, Studio on CEO PC, local dev place)
| Test | Result |
|---|---|
| Offline: 60-row table integrity, income, amp tiers, soft-lock walks, migration | PASS 310/310 |
| Timing sim (cheapest-first, 8 s walk) | 52.8 min; Floor 2 at 13.6 min, Floor 3 at 34.6 min, longest gap 106 s |
| Sync 26 scripts (2 new modules) | PASS |
| Build-all T01–T60 via pads | PASS, 0 failures, 1,923 BaseParts, completion sign + "60/60" owner sign |
| Walk test ground → F2 → F3 → roof via stairs | PASS (root Y 3.7 / 17.7 / 31.7 / 45.7), never stuck |
| 12-min real-time bot run | PASS: 13 buttons at 5:00, 18 at 10:00, 20 at 12:00 (sim matches; T22 due 13.6 min) |
| HUD cash updates in play | FAIL in first run (startup crash: TextStrokeThickness on TextLabel) → fixed 998b57c → PASS |
| Console errors after fixes | PASS, none |
| Full 53-min real-time run | NOT RUN (sim + 12-min segment only) |
| Session lock across two servers | NOT RUN |
| Real phone test | NOT RUN |

Known issues: roof neon sign letters run together at that size (2 fix loops used, deferred to Phase 3c art); statue gold reads as yellow; T60 pad sits next to the statue; one bot purchase retry at a pad edge (T10, 0.9 studs from the pad); owner sign partly hidden by the entrance-arch post; camera feels close inside covered floors.

## Phase 3c — Art + sound (2026-12-19, Studio on CEO PC, local dev place)
| Test | Result |
|---|---|
| Build-all T01–T60, console clean | PASS (after fixing T43 office-order crash, 79427ed) |
| Client vs server part offsets after build-in slide fix | PASS (0 offsets across 59 models) |
| Roof sign, entrance sign, satellite dish, owner sign readable/visible | PASS |
| 6 sounds load (preloaded) and play: collect, purchase, capsule, denied, chirp, complete | PASS |
| Creatures vs concept (turtle, Lampadino bulb + filament, Ventolino fan head, Bradipiano on keys) | PASS, visual notes below |
| Phone test, full real-time run, cross-server lock | NOT RUN |

Known issues: statue reads warm yellow-gold rather than shiny metal (2 fix loops used, CEO call); Lampadino filament overlaps the eyes at some angles; Bradipiano's piano is an upright box, not an open grand.

## Phase 4 — Six-plot campus + QA (2026-12-19, Studio on CEO PC, local dev place)
| Test | Result |
|---|---|
| 6 plots, claim pads, 2x3 facing promenade, spawn at plaza | PASS |
| One plot per player (second claim pad ignored) | PASS (solo) |
| Rotated north-row plot: buy, collect, capsules on own belt | PASS |
| Security review (subagent): 0 exploits; 4 robustness issues fixed in 8e52b8f | PASS |
| Player-vs-player: claim, visitor buy/collect blocked, pass-through | NOT RUN (Studio MCP is single-player); collision group verified in config |
| 6 finished towers (5 visual clones): 12,511 server / 12,577 client BaseParts; 60.0 FPS avg over 20.3 s, worst frame 21.6 ms (Studio 60 FPS cap, CEO PC) | PASS on PC; phone NOT RUN |
| Persistence across sessions / DataStore session lock | NOT RUN (Studio mock store resets per Play; needs a published private test place) |

Manual multiplayer steps: Studio Test tab, Clients and Servers, 2 Players, Start. A claims a plot and steps on a second claim pad (no second claim). B claims another plot and walks onto A's buy pads and cash pad (nothing happens, A's balance unchanged). A and B walk into each other (they pass through).
Known issues: skyline blocks look pale/translucent up close; dark backs of entrance signs visible in aerial views.

## Phase 4b: tank-click voices + fuller trees (2026-12-20)
Synced by checksum (length + djb2, LF): LabKit, SoundController, Campus, TowerKit updated; all 30 scripts match `src/`. Cash from a play-only temp script (removed; Studio mock store).
| Check | Result |
|---|---|
| Console errors in Play | PASS (none) |
| Buy to T05 and T10 | PASS |
| Each chamber Glass has ClickDetector `CreatureVoice` + SpeciesId | PASS (toastobot, melongator) |
| Real mouse click on Tostolino tank plays `voice_toastobot` | PASS (Played fired, IsPlaying true) |
| Real mouse click on Angurino tank plays `voice_melongator` | PASS |
| Hand cursor over tank | NOT RUN visually (OS cursor not in captures); Mouse.Target was the Glass with the ClickDetector in range, default CursorIcon |
| Trees/bushes screenshots | PASS: `screenshots/phase4b/trees.jpg`, `bushes.jpg` |
Campus parts 88 → 262. Known issue: forecourt trees at x=±43 are built twice (neighbouring plots share the spot), 4 duplicate trees.

## Phase 4b: trees v2 (2026-12-20, local dev place)
Synced by checksum: the local `BrainrotLabTycoon_dev.rbxl` was behind 4b, so CreatureDefinitions, SoundConfig, LabKit, Campus, TowerKit, SoundController were updated; all 30 scripts match `src/`.
| Check | Result |
|---|---|
| Console errors in Play | PASS (none) |
| Broadleaf limbs fork up into the crown, no side stubs | PASS: `screenshots/phase4b/trees_v2_close.jpg` |
| Pines read as round stacked tiers with a ball tip | PASS: `screenshots/phase4b/trees_v2.jpg` |

Published 2026-12-20 (CEO approved in thread): online place 130878742388677 opened in Studio; only `ServerStorage.Templates.Campus` differed from `src/` and was updated (29 others already matched). Play test console clean, new trees visible. Saved to Roblox (version 6), then File > Publish: Studio confirmed "published to Roblox". Privacy untouched.
