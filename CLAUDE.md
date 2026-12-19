# Brainrot Laboratory Tycoon — project rules

Authoritative brief: `Brainrot_Laboratory_Tycoon_Master_Spec.md` (the "spec"). Read only the sections a task needs; never paste it into prompts or docs. Section map: §2 scope, §3 first session, §4 economy/purchase table, §5 layout/anchors, §6 visual system, §7 creatures, §8 models/animation, §9 UI/sound, §10 architecture/data, §11 phases, §12 acceptance tests.

## Roles
- Hokie = CEO / Creative Director. Approves every phase, every deviation, every paid generation, and any publish.
- Main session = Project Manager and lead implementer. Only the lead writes to Roblox Studio (one writer at a time).
- Specialists live in `.claude/agents/`. Delegate only when it clearly saves effort; pass spec section numbers + file paths + acceptance criteria, not the whole spec.

## Hard rules
1. Alpha scope only (spec §2). No trading, rebirths, monetization, Robux, inventories, extra currencies, floors, pets, NPCs or hidden stubs of them.
2. Server-authoritative economy: only server services mutate cash, pending cash, purchases. Visuals never pay out.
3. All costs/prereqs/payouts come from one config module each (`UpgradeDefinitions`, `MachineDefinitions`, `CreatureDefinitions`, `ThemeConfig`). No magic numbers in services.
4. No ForgeGUI paid generation, asset import, Roblox publish or live-place change without explicit CEO approval in the thread. Free reads (capabilities, lists, status) are fine.
5. Never invent asset IDs, test results, FPS or MCP capabilities. Report PASS / FAIL / NOT RUN.
6. Original art only; no copies of existing memes, brands or games.
7. Max two fix loops on the same issue, then escalate to the CEO.
8. Stop at each phase gate (spec §11) with the §14 report: build, features, screenshots, observed tests, NOT RUN tests + manual steps, known issues, deviations, credits used.

## Repo layout
- `src/` — Luau source mirroring the Studio tree in spec §10 (canonical copy of all scripts; Studio is synced from here by the lead).
- `docs/PLAN.md` current phase + tasks · `docs/DECISIONS.md` deviations/decisions · `docs/ASSET_REGISTRY.md` · `docs/QA_REPORT.md` · `docs/CHANGELOG.md`.
- Update only the docs that changed. Keep them short.

## Code style
Luau, `--!strict` where practical, one ModuleScript per service, stable string IDs (P01–P15, D1–D6, toastobot/melongator/fridgeshark). No per-pad or per-plot server scripts. Client controllers only render state.
