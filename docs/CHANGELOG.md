# Changelog

## 0.0.0 — Phase 0 (2026-12-19)
- Added `CLAUDE.md`, `docs/` (plan, decisions, asset registry, QA report, changelog) and specialist subagents in `.claude/agents/`.
- No Studio or asset changes.

## 0.1.0 — Phase 1 gray-box (2026-12-19)
- One plot: claim, free P01 (D1), P02 ($30, D2), 2 s server scheduler, collector + cash pad, HUD, objective line, owner-only capsule visuals.
- Full 15-row upgrade table and six machines in config; only P01/P02 enabled.
- Hardening from security review: guarded apply/release, dead-body pad check, balance clamp.
- Local dev place `BrainrotLabTycoon_dev.rbxl` on the CEO's PC (not in git).

## 0.2.0 — Phase 2 alpha economy (2026-12-19)
- All 15 upgrades live with gray-box visuals: six machines, amplifier gate (2 states), three chambers with specimen cards, entrance arch, walls, lighting/pipes, director's desk.
- Completion: fires once on the 15th purchase, owner sign 15/15, "Laboratory Complete!" sign with session time.
- Persistence: DataStore with session lock, retries, safe failed-load state; isolated mock store in Studio.
- Observed full run: 15/15 in 11:24 (target 8–12 min).

## 0.3.0 — Phase 3 art vertical slice (2026-12-19)
- Procedural art kit from the approved concepts: three creatures with idle animations, Mk I/II machines per species, chambers with specimen cards, scanner gate (2 states), collector, animated belt, capsules with shell + core.
- Daylight lighting, softer lamps, framed windows, entrance ramp and path. HUD restyle (rounded type, white outline, coin icon). Build-in slide + sparkle on purchase.
- 501 parts on a completed plot. No audio yet (needs approval for paid SFX).

## 0.4.0 — Phase 3b gray-box Research Tower (2026-12-19, in progress)
- 60 buttons (T01–T60) over Production Floor, Specimen Wing, Executive Lab and roof; machines D7–D12; amplifier tier III.
- Switchback stairs (6 wide), slabs with stairwell holes, railings, balcony, drop tubes, roof deck.
- New placeholder creatures: Lampadino Gufetto, Ventolino Pinguino, Bradipiano Lentissimo.
- Entrance sign rebuilt as a 3D marquee sign with block letters; owner sign uses outlined type.
- Save schema 2 with migration from the 15-button alpha. Objective line names the next button and its floor.

## 0.4.1 (2026-12-19)
- Per-creature unlock chirp pitch; specimen cards show the creature name only (catchphrases removed).
- Click a creature tank to hear its voice.
