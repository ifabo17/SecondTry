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
| In-Studio play tests | NOT RUN | Studio MCP not registered on the PC yet (B1) |
