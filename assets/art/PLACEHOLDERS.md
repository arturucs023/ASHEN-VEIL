# Placeholder Asset Registry

This file tracks provisional art assets. A placeholder is never final art.

## Rules

- Placeholder filenames must end with `__placeholder`.
- Every placeholder must have a row in the registry below.
- Placeholders must not appear in official screenshots or marketing without a label.
- Replacing a placeholder requires art-direction review against `ART_DIRECTION.md`.
- If a placeholder is removed, mark the row as `replaced` instead of deleting it.

## Registry

| Asset | Type | Used in | Replacement owner | Status |
|---|---|---|---|---|
| `veedor_*__placeholder.png` (15 files) | Player sprites | Player visuals | Phase 7 art | Active |
| `veedor_hero__static.png` | Player sprite | Single frame extracted from user-provided concept sheet | Animation frames pending | Active |
| `sepulturero_hero__static.png` | Boss sprite | Single frame extracted from user-provided boss art | Animation frames pending | Active |
| `dummy*__placeholder.png` (2 files) | Enemy sprites | Training dummy | Phase 7 art | Active |
| `peregrino__placeholder.png` | Enemy sprite | Peregrino sin Nombre | Phase 7 art | Active |
| `cuervo__placeholder.png` | Enemy sprite | Cuervo de Ceniza | Phase 7 art | Active |
| `sepulturero__placeholder.png` | Boss sprite | Sepulturero de Nombres | Phase 7 art | Active |
| `npc_cartografo__placeholder.png` | NPC sprite | Cartógrafo Ciego | Phase 7 art | Active |
| `bell__placeholder.png` | World prop | Campana de Descanso | Phase 7 art | Active |
| `gate__placeholder.png` | World prop | Atajo | Phase 7 art | Active |
| `pickup_weapon__placeholder.png` | Item icon | Pickup de arma | Phase 7 art | Active |
| `pickup_armor__placeholder.png` | Item icon | Pickup de armadura | Phase 7 art | Active |
| `names_mask__placeholder.png` | World prop | Máscara de Ceniza | Phase 7 art | Active |
| `item_wax__placeholder.png` | Item icon | Cera de Nombre | Phase 7 art | Active |
| `item_shard__placeholder.png` | Item icon | Fragmento de Nombre | Phase 7 art | Active |
| `projectile_wave__placeholder.png` | VFX | Ataque a distancia | Phase 7 art | Active |
| `tablet__placeholder.png` | World prop | Inscripción de lore | Phase 7 art | Active |
| `slash_*__placeholder.png` (2 files) | VFX | Attack feedback | Phase 7 art | Active |
| `tile_stone*__placeholder.png` (2 files) | Environment | Combat Lab / level | Phase 7 art | Active |

## Final-art approval checklist

- [ ] Native pixel art at the approved internal resolution.
- [ ] Pixel grid aligned; no anti-aliasing.
- [ ] Palette-compliant or documented variant.
- [ ] Readable silhouette at 1×.
- [ ] Complete animation and clean loop, if animated.
- [ ] Integrated in Godot and reviewed in context.
- [ ] Matches combat frame data, if used by combat.
- [ ] Approved by art direction.

## Source notes

- `veedor_hero__static.png` was extracted from `docs/concepts/veedor_design_sheet.png`, provided by the project owner. It is a single static frame; frame-by-frame animation is still pending.
