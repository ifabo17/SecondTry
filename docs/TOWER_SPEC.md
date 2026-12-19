# Brainrot Research Tower — spec update v2

Proposed change to the Alpha 1.0 master spec, for CEO sign-off. Everything not listed here stays as in the master spec (server-authoritative economy, one currency, saving, no trading, rebirths or Robux).

## What changes

- **Scope:** 15 buttons and about 11 minutes becomes **60 buttons and about 53 minutes**, built as a 3-floor tower that keeps growing, like the big-building feel of mansion tycoons. Layout, art and items stay our own.
- **Species:** 3 becomes **6** original brainrot creatures, two per floor.
- **Machines:** 6 becomes **12**. Each species has a Mk I and a Mk II. Amplifiers go from 2 tiers to **3** (x1.25, x1.5, x2). A higher tier replaces the lower one; tiers never stack.
- **Footprint unchanged:** each plot stays 78 x 64 studs, so the six-plot campus still fits. The lab grows upward, about 14 studs per floor plus a roof.
- **Master spec sections superseded:** §2 (counts), §4 (upgrade table), §5 (adds floors 2–3 and the roof) and §11 (phase plan below).

## The tower

- **Floor 1, Production Floor:** today's lab. Machines and belt on the left, three chambers on the right, then walls, plants, benches, reception desk and an outdoor hedge. The first 20 buttons take about 12 minutes.
- **Floor 2, Specimen Wing:** reached by a staircase in the back-right corner. It holds 4 machines, a small belt and a drop tube that carries capsules down into the ground-floor collector (cosmetic only), two chambers, a lounge with a sofa, vending machine and arcade cabinet, big windows, a balcony and an aquarium wall.
- **Floor 3, Executive Lab and roof:** 2 top-tier machines, the last chamber, the director's office with desk, bookshelves and trophy case, and a glass roof frame. The rooftop has a garden, satellite dish, telescope, decorative landing pad and a giant neon lab sign. The capstone is a **Golden Brainrot Statue**.
- **Cash collection** stays on the ground floor by the entrance, so players come back down past everything they've built. Each floor also shows the "ready" amount on a sign.
- **Walking:** the stairs are wide (6 studs) and in fixed corners. Floors 2 and 3 have open railings so the camera never gets trapped. There are no elevators.

## Creatures

| # | Name | Concept | Voice line | Floor |
|---|---|---|---|---|
| 1 | Tostolino Bip Bop | toast robot | "Bip bop, croccante croccante!" | 1 |
| 2 | Angurino Snappalino | watermelon creature (see note) | "Snap snap, anguria!" | 1 |
| 3 | Squalino Ghiacciolo | fridge shark with sunglasses | "Ghiaccio ghiaccio, Squalino!" | 1 |
| 4 | **Lampadino Gufetto** | lightbulb owl that flickers when it blinks | "Blink blink, Gufetto!" | 2 |
| 5 | **Ventolino Pinguino** | desk-fan penguin whose face-fan spins when it waddles | "Whirr whirr, Ventolino!" | 2 |
| 6 | **Bradipiano Lentissimo** | sleepy sloth fused with a grand piano that plays one slow note | "Plinnnk... Bradipiano..." | 3 |

**Originality note (needs your decision):** a well-known meme character is already a watermelon crocodile. To stay clearly original, I recommend turning Angurino into a **watermelon turtle**, with the rind as its shell, and keeping the name and voice line. That's a small model change.

## Economy

- Production is still one 2-second cycle per machine. Base payouts are $4, 8, 12, 20, 32, 56, 88, 136, 208, 320, 480 and 720 per cycle (D1–D12). All are divisible by 4, so every multiplier gives whole numbers.
- The final income is **$2,084 per second** with Amplifier III.
- **Simulated run,** buying the cheapest available button with 8 seconds of walking per purchase: Floor 2 opens at **12.6 min**, Floor 3 at **33.5 min**, and the statue lands at **52.8 min**. The longest wait between buttons is about **1.8 min**. This is a simulation, not a playtest, and will be confirmed in Studio.
- Cheap decor buttons are spread between the big machine buys, so something new appears every 30–60 seconds.

### Floor 1: Production Floor

| ID | Button | Price | Needs | Effect |
|---|---|---:|---|---|
| T01 | Start Production (Tostolino Mk I) | $0 | — | D1: $4/cycle |
| T02 | Entrance Sign | $15 | T01 | Decor |
| T03 | Tostolino Mk II | $30 | T01 | D2: $8/cycle |
| T04 | Lab Floor Tiles | $40 | T03 | Decor |
| T05 | Tostolino Chamber | $70 | T03 | Reveals creature |
| T06 | Front Walls | $100 | T02, T03 | Decor |
| T07 | Angurino Mk I | $150 | T03 | D3: $12/cycle |
| T08 | Potted Plants | $120 | T06 | Decor |
| T09 | Value Amplifier I | $350 | T07 | Income x1.25 |
| T10 | Angurino Chamber | $300 | T07 | Reveals creature |
| T11 | Side Walls & Windows | $400 | T06 | Decor |
| T12 | Angurino Mk II | $650 | T07 | D4: $20/cycle |
| T13 | Lab Benches | $500 | T11 | Decor |
| T14 | Ceiling Lights & Pipes | $900 | T12, T11 | Decor |
| T15 | Squalino Mk I | $2,000 | T12 | D5: $32/cycle |
| T16 | Squalino Chamber | $1,500 | T15 | Reveals creature |
| T17 | Water Cooler & Lockers | $1,200 | T14 | Decor |
| T18 | Squalino Mk II | $5,000 | T15 | D6: $56/cycle |
| T19 | Reception Desk | $2,500 | T17 | Decor |
| T20 | Outdoor Hedges & Path Lights | $3,000 | T06 | Decor |

### Floor 2: Specimen Wing

| ID | Button | Price | Needs | Effect |
|---|---|---:|---|---|
| T21 | Staircase to Floor 2 | $4,500 | T18 | Decor |
| T22 | Floor 2 Slab | $4,880 | T21 | Decor |
| T23 | Floor 2 Railings | $3,000 | T22 | Decor |
| T24 | Lampadino Mk I | $6,750 | T22 | D7: $88/cycle |
| T25 | Specimen Hall Walls | $5,250 | T22 | Decor |
| T26 | Drop Tube to Collector | $3,750 | T24 | Decor |
| T27 | Lampadino Chamber | $6,000 | T24 | Reveals creature |
| T28 | Value Amplifier II | $12,000 | T24, T09 | Income x1.5 |
| T29 | Lampadino Mk II | $13,500 | T24 | D8: $136/cycle |
| T30 | Big Windows | $7,500 | T25 | Decor |
| T31 | Lounge Sofa & Rug | $6,750 | T25 | Decor |
| T32 | Ventolino Mk I | $22,500 | T29 | D9: $208/cycle |
| T33 | Ventolino Chamber | $15,000 | T32 | Reveals creature |
| T34 | Snack Vending Machine | $11,250 | T31 | Decor |
| T35 | Hall Lighting | $13,500 | T30 | Decor |
| T36 | Ventolino Mk II | $37,500 | T32 | D10: $320/cycle |
| T37 | Arcade Cabinet | $18,750 | T34 | Decor |
| T38 | Specimen Gallery Posters | $16,500 | T35 | Decor |
| T39 | Balcony | $22,500 | T23, T30 | Decor |
| T40 | Aquarium Wall | $26,250 | T38 | Decor |

### Floor 3: Executive Lab & Roof

| ID | Button | Price | Needs | Effect |
|---|---|---:|---|---|
| T41 | Staircase to Floor 3 | $43,200 | T36 | Decor |
| T42 | Floor 3 Slab | $46,800 | T41 | Decor |
| T43 | Executive Walls | $32,400 | T42 | Decor |
| T44 | Bradipiano Mk I | $64,800 | T42 | D11: $480/cycle |
| T45 | Glass Roof Frame | $36,000 | T43 | Decor |
| T46 | Bradipiano Chamber | $50,400 | T44 | Reveals creature |
| T47 | Director's Desk | $43,200 | T43 | Decor |
| T48 | Value Amplifier III | $108,000 | T44, T28 | Income x2.0 |
| T49 | Bradipiano Mk II | $115,200 | T44 | D12: $720/cycle |
| T50 | Bookshelves & Globe | $39,600 | T47 | Decor |
| T51 | Trophy Case | $50,400 | T47 | Decor |
| T52 | Executive Lounge Chairs | $46,800 | T45 | Decor |
| T53 | Rooftop Access | $64,800 | T49 | Decor |
| T54 | Rooftop Garden | $57,600 | T53 | Decor |
| T55 | Satellite Dish | $72,000 | T53 | Decor |
| T56 | Observatory Telescope | $86,400 | T53 | Decor |
| T57 | Landing Pad (decor) | $100,800 | T53 | Decor |
| T58 | Giant Neon Lab Sign | $129,600 | T53, T47 | Decor |
| T59 | Fountain Courtyard | $79,200 | T20, T54 | Decor |
| T60 | Golden Brainrot Statue | $180,000 | T58, T46, T33, T27, T16, T10, T05 | Decor |


## UI (done, ready for review)

The HUD and the floor-button signs are rebuilt in a chunky simulator style. That means a big cash counter with a drawn money icon, thick dark outlined text, bevelled gradient bars, a lab progress bar at the top, and popping toasts. Button signs now float a bold name and a big green or red price above a white-rimmed pad.

## Still out of scope

Trading, rebirths, Robux or game passes, pets, multiple currencies, elevators, NPCs and offline income. Rebirths and collectibles stay on the long-term roadmap, each with its own future spec.

## Revised plan

1. **Phase 3b, gray-box tower:** all 60 buttons, 3 floors, stairs, new machines and amplifiers using placeholder art, persistence migration, and a full timed run in Studio. Then stop for review.
2. **Phase 3c, art:** 3 new creatures plus the Angurino turtle change. This needs paid ForgeGUI concept images (one lineup) with your OK, followed by the floor 2–3 art, new decor art and sound (paid SFX, with your OK).
3. **Phase 4, six-plot campus and QA:** as in the master spec.

## Decisions for the CEO

1. Approve this tower spec, including the 60 buttons, prices and about 53 minutes to finish.
2. Approve the Angurino watermelon-turtle change, or keep the croc.
3. Approve one paid concept image for the 3 new creatures, when we reach Phase 3c.
