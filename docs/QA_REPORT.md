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
