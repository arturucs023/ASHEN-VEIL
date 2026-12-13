# PHASE 1 REPORT — ASHEN VEIL

**Fase:** 1 · Núcleo jugable y combate
**Estado:** Núcleo implementado y verificado automáticamente; playtest visual manual pendiente
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Movimiento y estados
- Player Controller sobre `CharacterBody2D`.
- Máquina de estados explícita: IDLE, RUN, JUMP, FALL, LAND, DODGE, ATTACK, BLOCK, PARRY, HURT, DEAD.
- Movimiento con aceleración, fricción y gravedad.
- Salto, caída y aterrizaje.
- Esquiva con i-frames, coste de stamina y duración configurables.
- Input buffering para salto, esquiva, ataques y parry.
- Coyote time y jump buffering.
- Orientación del personaje y volteo del arma.

### Combate
- `AttackData` como recurso de datos: startup, frames activos, recovery, daño, poise, stamina, hitstop, knockback, hitbox, combo y tags.
- Ataque ligero con combo de dos golpes y ataque pesado.
- `Hitbox` y `Hurtbox` con capas de colisión dedicadas.
- Resolución de daño desacoplada de la animación (`CombatResolver`).
- Resistencia con gasto, retardo de regeneración y agotamiento.
- Bloqueo con reducción de daño, drenaje de stamina y guard break.
- Parry con ventana activa, stagger del atacante y feedback por hitstop.
- Stagger, knockback y hitstop global.
- Muerte y reaparición en el Combat Lab.

### Entrenamiento y depuración
- Dummy de entrenamiento pasivo.
- Dummy agresivo con telegráfico: idle, windup, active, recovery y stagger.
- Combat Lab jugable con suelo, paredes, cámara y HUD de debug.
- Overlay de hitboxes/hurtboxes (F1).
- Slow motion (F2).
- Reset del laboratorio (R).
- Información en vivo: estado, posición, velocidad, ataque, frame, fase, vida, stamina, i-frames y parry.

### Arte provisional
- Generador reproducible de pixel art placeholder.
- Set del Veedor: idle, run (4), jump, fall, land, dodge, block, parry, hurt, death (2).
- Dummy pasivo y atacante.
- Slash ligero y pesado.
- Tiles de piedra.
- Todos los placeholders están identificados con `__placeholder` y registrados en `assets/art/PLACEHOLDERS.md`.

## 2. Archivos principales

### Scripts
- `scripts/player/player.gd`
- `scripts/enemies/training_dummy.gd`
- `scripts/combat/combat_resolver.gd`
- `scripts/core/health_component.gd`
- `scripts/core/stamina_component.gd`
- `scripts/core/damage_packet.gd`
- `scripts/core/hitbox.gd`
- `scripts/core/hurtbox.gd`
- `scripts/core/hitstop.gd`
- `scripts/core/input_buffer.gd`
- `scripts/core/game_services.gd`
- `scripts/debug/combat_lab.gd`
- `scripts/debug/combat_debug_draw.gd`

### Recursos y escenas
- `resources/attacks/attack_data.gd`
- `resources/attacks/attack_light_01.tres`
- `resources/attacks/attack_light_02.tres`
- `resources/attacks/attack_heavy_01.tres`
- `resources/attacks/attack_enemy_swipe.tres`
- `scenes/entities/player/player.tscn`
- `scenes/entities/enemies/training_dummy.tscn`
- `scenes/combat/combat_lab.tscn`

### Tests
- `tests/unit/test_combat_core.gd` (8 tests)
- `tests/integration/combat_flow.gd` (3 escenarios: ataque, bloqueo, parry)

### Herramientas
- `tools/generate_placeholder_art.gd`

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Tests unitarios | `godot --headless --path . --script res://tests/test_runner.gd` | **16/16 PASS** |
| Integración de combate | `godot --headless --path . --script res://tests/integration/combat_flow.gd` | **3/3 PASS** (ataque, bloqueo, parry) |
| Arranque de la escena principal | `godot --headless --path . --quit-after 180` | Sin errores de script ni de escena |
| Importación del proyecto | `godot --headless --editor --path . --quit` | Sin errores de importación |

La integración verifica de forma real:
- El ataque ligero daña al dummy y consume stamina.
- El bloqueo reduce el daño y consume stamina.
- El parry evita el daño y deja al atacante en STAGGER.

## 4. Problemas encontrados y corregidos

1. **Acoplamiento al autoload `Hitstop`.** Los scripts de gameplay usaban el identificador global del autoload, lo que impedía compilarlos en contextos `--script` sin autoloads. Se sustituyó por `GameServices.request_hitstop(context, frames)`, que resuelve el servicio en runtime y degrada correctamente si no existe.
2. **Fugas de objetos en tests unitarios.** Los `HealthComponent` y `StaminaComponent` creados por los tests no se liberaban. Se añadió `free()` y el runner dejó de reportar fugas.
3. **Carrera entre hitbox y combo.** Al encadenar un ataque, la hitbox del ataque anterior podía permanecer un frame activa. Se desactiva explícitamente al iniciar un nuevo ataque.

## 5. Limitaciones

- El arte es **placeholder**: no es arte final y debe sustituirse en la Fase 7.
- No hay playtest visual humano ni prueba con mando físico en esta sesión.
- No hay animaciones frame-by-frame definitivas; el sistema visual es provisional.
- No hay sonido, partículas de impacto ni camera shake.
- No hay IA de enemigos más allá del dummy de entrenamiento.
- No hay sistema de guardado, menús, mundo ni progresión todavía.
- La precisión y el “feel” requieren ajuste manual con el juego en ventana.

## 6. Tareas pendientes

- Playtest manual del Combat Lab con teclado y mando Xbox.
- Ajustar frame data, i-frames, alcance y stamina con sensaciones reales.
- Añadir tests de esquiva con i-frames y de combo completo.
- Añadir efectos audiovisuales de impacto.
- Avanzar a Fase 2: vertical slice “El Umbral de la Campana Hueca”.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Movimiento y estados | **Implementado y verificado automáticamente** |
| Combate (ataque, bloqueo, parry) | **Implementado y verificado automáticamente** |
| Combo | **Implementado**; test de integración dedicado pendiente |
| Esquiva / i-frames | **Implementado**; test de integración dedicado pendiente |
| Combat Lab / debug | **Implementado** |
| Arte | **Parcial** (placeholder identificado) |
| Audio / juice | **Pendiente** |
| Playtest manual | **Pendiente** |
