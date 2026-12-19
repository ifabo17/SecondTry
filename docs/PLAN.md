# Plan

Status: **Phase 3b (gray-box Research Tower) in progress, 2026-12-19.** Tower spec v2 approved (docs/TOWER_SPEC.md); it supersedes master spec §2, §4, §5 and §11 counts.

## Phase 3b — Gray-box Research Tower (approved 2026-12-19)
| Task | State |
|---|---|
| Configs: 60 buttons T01–T60, machines D1–D12, 6 species, 3 amplifier tiers | Done |
| PlotLayout: 3 storeys + roof, switchback stairs, slab holes | Done |
| TowerKit gray-box builders for every new button; 3 placeholder creatures | Done |
| Entrance sign rebuilt from block letters + marquee bulbs (CEO: old one "looked AI") | Done |
| Save migration schema 1 → 2 (P IDs → T IDs) | Done, unit-tested |
| Offline tests + timing sim | 310/310 PASS, 52.8 min simulated |
| Studio sync, walk test, build-all test, screenshots | Pending |


## Phase 0 — Setup and planning (spec §11)
| Task | State |
|---|---|
| Read spec | Done |
| `CLAUDE.md`, docs, subagents | Done |
| ForgeGUI MCP read-only check | PASS (see QA_REPORT) |
| Roblox Studio MCP read-only check | NOT RUN — not reachable from the cloud session (blocker B1) |
| Confirm private dev place | NOT RUN — needs B1 |

### Blockers
- ~~B1 Roblox Studio MCP~~ resolved: registered on the PC as `Roblox_Studio`; dev place `Downloads\BrainrotLabTycoon\BrainrotLabTycoon_dev.rbxl` (local, never published).

## Phase 1 — Gray-box, ONE plot (approved 2026-12-19)
Goal: claim → P01 free → 2 s production → collect → buy P02 ($30), placeholder geometry.
1. `ReplicatedStorage/Shared`: `UpgradeDefinitions` (full 15-row table, data only), `MachineDefinitions` (D1–D6), `ThemeConfig` (palette).
2. `Remotes`: `StateChanged`, `Feedback`, `RequestState`.
3. Server services: `PlayerDataService` (in-memory profile in Phase 1; DataStore in Phase 2), `PlotService` (one anchor, claim/release, respawn at entrance), `EconomyService` (wallet/pending, $1B cap, debounced collect), `ProductionService` (single Heartbeat-free scheduler on `os.clock`, 2 s cycles), `PurchaseService` (7 validation rules from §4, server-observed pad touch, 7-stud distance, per-player lock), `StateService` (replication).
4. Plot template (gray-box): 78×64 slab, claim pad, collector + cash pad, conveyor frame, P01/P02 pads, D1/D2 placeholder blocks.
5. Client: minimal `HudController` (Cash, Ready to collect, Lab n/15, objective line), `TutorialController` (contextual objective text only).
6. Tests in Studio play mode: arithmetic over N cycles, double-collect, P02 before P01, insufficient funds, pad spam, respawn, leave/release.
7. Report per spec §14 with screenshots, then stop.

Phases 2–4 follow spec §11 unchanged; each is planned in detail only after the previous gate is approved.

## Delegation plan (token budget)
- Lead (this session): Studio writes, integration, reports.
- `gameplay-engineer` (Sonnet): service Luau in `src/`.
- `ui-engineer` (Sonnet): HUD/client controllers, Phase 1 + 3.
- `art-builder` (Sonnet): procedural models and ForgeGUI prompts, Phase 3 only.
- `qa-tester` (Haiku): test log summaries. `security-reviewer` (Sonnet): remotes/economy audit at end of Phases 1, 2, 4.
- `opus-specialist`: only on CEO approval for a hard bug.
