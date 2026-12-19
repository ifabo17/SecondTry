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
