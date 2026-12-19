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
