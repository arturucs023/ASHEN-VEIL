# PHASE 2 REPORT — ASHEN VEIL

**Fase:** 2 · Vertical slice “El Umbral de la Campana Hueca”
**Estado:** Implementado y verificado automáticamente; pulido visual y playtest manual pendientes
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Mundo interconectado
- Nivel continuo de **15 salas** sobre una grid de 5×3, cada sala de 40×22 tiles (640×352 px).
- Ensamblado de mapa por datos: plantillas de sala, layout de salas y conexiones explícitas.
- Puertas talladas únicamente en conexiones declaradas; las salas adyacentes no conectadas permanecen selladas.
- TileMapLayer para sólidos y plataformas, colisión fusionada por filas, cámara con límites del mapa.
- Detección de sala actual y nombre mostrado en HUD.
- Atajo de una sola dirección entre la Sala Sellada y El Umbral, con barrera física que se abre desde el lado lejano.

### Contenido del slice
- Dos tipos de enemigo: **Peregrino sin Nombre** (terrestre) y **Cuervo de Ceniza** (volador).
- Miniboss: **El Sepulturero de Nombres**, con dos ataques, fase 2 al 50% de vida y barra de jefe.
- Una **Campana de Descanso** que cura, fija respawn, reinicia enemigos y guarda.
- Un NPC con diálogo: **El Cartógrafo Ciego**.
- Un arma nueva: **Badajo de la Campana** (lanza).
- Una armadura nueva: **Manto de Ceniza Reforzado** (+25 vida, +2 defensa).
- HUD con vida, resistencia, Nombres, arma, jefe, prompt de interacción, sala actual y victoria.
- Menú principal con Continuar / Nueva partida / Salir.
- Pantalla de muerte.
- Sistema de muerte: pérdida de Nombres, Máscara de Ceniza y recuperación.
- Guardado y carga persistentes con checksum, backup y migración de versión.

### Sistemas de soporte
- `GameState` global: Nombres, checkpoint, jefes, atajos, items, equipo, NPCs, flags y tiempo.
- `SaveManager` con escritura atómica y validación.
- `SaveCodec` versionado y testeable.
- Sistema de interacción por sensor del jugador.
- Equipamiento de arma/armadura con efecto real en combate y vida.
- Diálogo con pausa del juego.
- Generación reproducible de placeholders de pixel art.

## 2. Archivos principales

### Mundo y nivel
- `scripts/world/room_library.gd`
- `scripts/world/level_layout.gd`
- `scripts/world/level_map.gd`
- `scripts/world/level_manager.gd`
- `scripts/world/interactable.gd`
- `scripts/world/checkpoint.gd`
- `scripts/world/npc.gd`
- `scripts/world/world_pickup.gd`
- `scripts/world/shortcut_gate.gd`
- `scripts/world/names_mask.gd`
- `scenes/world/level_01.tscn`
- `scenes/world/checkpoint.tscn`
- `scenes/world/npc.tscn`
- `scenes/world/world_pickup.tscn`
- `scenes/world/shortcut_gate.tscn`
- `scenes/world/names_mask.tscn`

### Enemigos y jefes
- `resources/enemies/enemy_data.gd`
- `resources/enemies/enemy_peregrino.tres`
- `resources/enemies/enemy_cuervo.tres`
- `resources/enemies/boss_sepulturero.tres`
- `scripts/enemies/enemy_base.gd`
- `scenes/entities/enemies/enemy.tscn`
- Ataques de enemigo y jefe en `resources/attacks/`.

### RPG y persistencia
- `scripts/core/game_state.gd`
- `scripts/core/save_manager.gd`
- `scripts/core/save_codec.gd`
- `resources/weapons/weapon_data.gd`
- `resources/items/armor_data.gd`
- Recursos de arma y armadura en `resources/weapons/` y `resources/items/`.

### UI
- `scripts/ui/hud.gd`
- `scripts/ui/stat_bar.gd`
- `scripts/ui/main_menu.gd`
- `scripts/ui/dialogue_ui.gd`
- `scripts/ui/death_overlay.gd`
- `scenes/ui/hud.tscn`
- `scenes/ui/main_menu.tscn`
- `scenes/ui/dialogue_ui.tscn`
- `scenes/ui/death_overlay.tscn`

### Tests
- `tests/unit/test_level_design.gd` (9 tests)
- `tests/unit/test_save_and_state.gd` (4 tests)
- `tests/integration/level_flow.gd` + `level_flow.tscn` (6 escenarios)

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Suite unitaria completa | `godot --headless --path . --script res://tests/test_runner.gd` | **30/30 PASS** |
| Combate integrado | `godot --headless --path . --script res://tests/integration/combat_flow.gd` | **3/3 PASS** |
| Vertical slice integrado | `godot --headless --path . res://tests/integration/level_flow.tscn` | **6/6 PASS** |
| Arranque del nivel | `godot --headless --path . res://scenes/world/level_01.tscn --quit-after 180` | Sin errores |
| Menú principal | `godot --headless --path . --quit-after 5` | Sin errores |

El test `level_flow` verifica:
1. Entidades del nivel: HUD, checkpoint, NPC, atajo, jefe, enemigos y pickups.
2. IA: un enemigo terrestre detecta al jugador y abandona PATROL.
3. Checkpoint + guardado/carga: cambia el respawn, escribe el archivo y restaura Nombres.
4. Pickups: el arma se equipa y la armadura aumenta la vida máxima.
5. Atajo: se registra en GameState y desactiva la barrera.
6. Muerte: el jugador reaparece, deja Nombres y puede recuperarlos con la Máscara de Ceniza.

## 4. Problemas encontrados y corregidos

1. **Conflicto de nombre `is_connected`** en `LevelLayout` con `Object.is_connected`. Se renombró a `are_connected`.
2. **Runner de tests colgado ante scripts con error de parseo.** Se añadió `Script.can_instantiate()` para evitar instanciar scripts inválidos.
3. **Backup de guardado fallando** con `DirAccess.copy` sobre rutas virtuales. Se sustituyó por backup con `FileAccess` y rename en directorio absoluto.
4. **Spawn de enemigo dentro de un pilar** en el Claustro. Se validó con test estructural y se movió a una celda libre.
5. **`last_loaded_player` persistía al iniciar una partida nueva.** Se limpia al borrar el guardado.

## 5. Limitaciones

- El arte sigue siendo **placeholder** identificado; no es arte final.
- No hay animaciones frame-by-frame definitivas ni audio.
- La IA es una FSM básica; los enemigos no usan navegación avanzada entre salas.
- El jefe tiene dos ataques y una fase 2 simple; requiere más patrones y tuning.
- No hay menú de pausa, inventario, pantalla de atributos ni mapa interactivo.
- El diálogo es lineal y no tiene retratos.
- El guardado se realiza en checkpoint y en muerte de jefe; no hay slots múltiples ni autosave continuo.
- No se ha realizado playtest visual humano con teclado y mando físico.
- El equilibrio de dificultad y el “feel” requieren iteración manual.

## 6. Tareas pendientes

- Playtest manual del slice completo.
- Añadir audio, partículas y feedback de cámara.
- Ampliar patrones del jefe y variedad de enemigos.
- Implementar UI de pausa, inventario, equipo, atributos y mapa.
- Continuar con Fase 3 y siguientes según el plan.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Mundo de 15 salas | **Implementado y verificado estructuralmente** |
| Enemigos normales | **Implementado**; IA básica verificada |
| Miniboss | **Implementado**; tuning pendiente |
| Checkpoint y respawn | **Implementado y verificado** |
| Atajo | **Implementado y verificado** |
| NPC y diálogo | **Implementado**; contenido ampliable |
| Arma y armadura | **Implementado y verificado** |
| HUD / menú / muerte | **Implementado**; arte y UX pendientes |
| Guardado/carga | **Implementado y verificado** |
| Arte final | **Pendiente** (placeholders identificados) |
| Audio | **Pendiente** |
| Playtest manual | **Pendiente** |
