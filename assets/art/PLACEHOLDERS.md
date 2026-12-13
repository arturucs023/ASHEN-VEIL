# Placeholder Asset Registry

This file tracks provisional art assets. A placeholder is never final art.

**Important:** since the SVG pipeline was adopted, most `__placeholder.png` files are
**SVG-authored, palette-snapped, distinct rig poses** — not generic or duplicated
images. The suffix is kept for filename compatibility with the generators and the QA
audit. They remain "placeholder" until art direction signs them off.

## Rules

- Placeholder filenames must end with `__placeholder`.
- Every placeholder must have a row in the registry below.
- Placeholders must not appear in official screenshots or marketing without a label.
- Replacing a placeholder requires art-direction review against `ART_DIRECTION.md`.
- If a placeholder is removed, mark the row as `replaced` instead of deleting it.
- SVG is the source of truth. Regenerate PNGs with the `tools/generate_svg_*.gd`
  scripts; never hand-edit the runtime PNGs.

## Registry

| Asset | Type | Used in | Source | Status |
|---|---|---|---|---|
| `veedor_*__placeholder.png` (25 files) | Player frames | Veedor: idle×2, run×4, jump, fall, land, dodge, block, parry, hurt, light×5, heavy×5, death×2 | `generate_svg_characters.gd` | SVG-generated, pending visual sign-off |
| `veedor_hero__static.png` | Player sprite | Concept frame kept as reference only | User concept sheet | Reference, not used in gameplay |
| `sepulturero_*__placeholder.png` (15 files) | Boss frames | Sepulturero: idle×2, walk×4, slam×3, sweep×2, hurt, stagger, phase, death×2 | `generate_svg_enemies.gd` | SVG-generated, pending visual sign-off |
| `sepulturero_hero__static.png` | Boss sprite | Concept frame kept as reference only | User boss art | Reference, not used in gameplay |
| `peregrino_*__placeholder.png` (12 files) | Enemy frames | Peregrino: idle×2, run×4, attack×3, hurt, death×2 | `generate_svg_enemies.gd` | SVG-generated, pending visual sign-off |
| `cuervo_*__placeholder.png` (7 files) | Enemy frames | Cuervo: idle×2, fly×2, attack×2, hurt, death | `generate_svg_enemies.gd` | SVG-generated, pending visual sign-off |
| `dummy*__placeholder.png` (2 files) | Enemy sprites | Training dummy | Legacy generator | Active |
| `npc_cartografo__placeholder.png` | NPC sprite | Cartógrafo Ciego / tinted bosses | Legacy generator | Active |
| `bg_*__placeholder.png` (17 files) | Environment | 8 regions: background, midground, tile + menu | `generate_svg_environment.gd` | SVG-generated, pending sign-off |
| `bg_boss_arena.png` | Environment | Arena del Sepulturero | `generate_svg_arena.gd` | SVG-generated, pending sign-off |
| `prop_*__placeholder.png`, `portal__placeholder.png`, `bell__placeholder.png`, `tablet__placeholder.png` | Props | Region decoration / interactables | `generate_svg_environment.gd` | SVG-generated |
| `slash_*__placeholder.png` (2 files) | VFX | Attack feedback | Legacy generator | Active |
| `pickup_*`, `item_*`, `names_mask*`, `projectile_wave*`, `tile_stone*` | Items/VFX | Gameplay support | Legacy generator | Active |

## Final-art approval checklist

- [x] Native pixel art at the approved internal resolution.
- [x] Pixel grid aligned; `crispEdges` + alpha threshold + palette snap.
- [x] Palette-compliant or documented variant.
- [ ] Readable silhouette at 1× — visual review pending.
- [x] Complete animation set; no duplicated frames (`test_animation_library.gd`).
- [x] Integrated in Godot (`CharacterAnimator` in `Player` / `EnemyBase`).
- [x] Matches combat frame data (`hitbox_on` / `hitbox_off` events aligned).
- [ ] Approved by art direction.

## Source notes

- The three `pixellab-*.png` files in `~/Downloads` are concept references supplied by
  the project owner: a four-character dark-fantasy sheet, the Sepulturero character and
  a gothic hall. They are **not** used as runtime textures. The Sepulturero rig and the
  arena background were rewritten as SVG from those references.
- `generate_svg_enemies.gd` and `generate_svg_characters.gd` are the source for every
  character frame; `generate_svg_arena.gd` is the source for the boss arena.
