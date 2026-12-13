# PHASE 8 REPORT — ASHEN VEIL

**Fase:** 8 · Audio y presentación
**Estado:** Audio procedural integrado y verificado técnicamente; mezcla final y escucha humana pendientes
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Audio original procedural
- Generador reproducible `tools/generate_audio.py` (Python estándar, sin dependencias externas).
- 15 SFX originales: swings, impactos, parry, bloqueo, esquiva, pasos, salto, aterrizaje, checkpoint, pickup, muerte, proyectil y click de UI.
- 8 ambientes en loop, uno por región: hub, Marchitas, Catedral, Catacumbas, Bosque, Fortaleza, Reino Sumergido y Santuario.
- Música de jefe en loop.
- WAV mono 22.05 kHz, 16-bit.

### AudioManager
- Autoload `Audio`.
- Buses `Master`, `Music`, `SFX` y `Ambience` creados en runtime.
- Pool de 10 reproductores de SFX.
- Variación de pitch por SFX.
- Reproducción de ambiente por región y música de jefe.
- Control de volumen por bus.
- Repetición de ambientes/música al terminar el stream.

### Presentación y feedback
- Integración de SFX en jugador, enemigos, jefes, proyectiles, pickups, checkpoint y muerte.
- Música de jefe activada por proximidad y estado del jefe.
- Camera shake en impactos, parry, bloqueo y daño.
- Hitstop ya existente integrado con audio.
- Opciones de accesibilidad para desactivar sacudida y destellos.

## 2. Archivos principales

- `tools/generate_audio.py`
- `assets/audio/sfx/*.wav` (15)
- `assets/audio/ambience/*.wav` (8)
- `assets/audio/music/mus_boss.wav`
- `scripts/core/audio_manager.gd`
- `scripts/core/game_services.gd`
- `scripts/core/settings_manager.gd`
- `scripts/player/player.gd`
- `scripts/enemies/enemy_base.gd`
- `scripts/world/checkpoint.gd`
- `scripts/world/world_pickup.gd`
- `scripts/world/level_manager.gd`
- `project.godot`

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Generación de audio | `python tools/generate_audio.py` | 24 WAV generados |
| Importación en Godot | `godot --headless --editor --path . --quit` | Sin errores de importación |
| Arranque del nivel | `godot --headless --path . res://scenes/world/level_01.tscn --quit-after 180` | Sin errores de script |
| Arranque de las 8 regiones | loop headless `--quit-after 30` | **8/8 exit 0** |
| Integración del slice | `godot --headless --path . res://tests/integration/level_flow.tscn` | **10/10 PASS** |

## 4. Problemas encontrados

1. **Preloads de audio antes de importar los WAV.** El primer escaneo no reconocía `.wav`; tras importarlos, el proyecto compiló sin errores.
2. **Warning de recursos al salir.** Godot reporta 2 objetos y 1 recurso retenidos al cerrar. No afecta al gameplay ni a los tests; parece asociado a los streams precargados por el autoload. Queda documentado como limitación menor.

## 5. Limitaciones

- No se ha podido escuchar el audio en un entorno headless: la calidad subjetiva no está verificada.
- No hay mezcla final, ducking, ni variación adaptativa por fase de jefe.
- No hay voces.
- El warning de cierre de recursos sigue presente.

## 5b. Iteración posterior: audio CC0

El audio procedural de esta fase fue sustituido después por assets CC0 reales:
- SFX de Kenney (RPG Audio e Impact Sounds).
- Música de 3D Valley / OpenGameArt.
- Créditos completos en `assets/audio/CREDITS.md`.

También se añadieron reverb en el bus de SFX y volúmenes por defecto más bajos. La mezcla final sigue pendiente de escucha humana.

## 6. Tareas pendientes

- Escucha y mezcla manual.
- Variaciones adaptativas.
- Audio final y créditos de sonido.
- Continuar con Fase 9: UI y accesibilidad.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| SFX | **Implementado**; calidad subjetiva pendiente |
| Ambientes por región | **Implementado** |
| Música de jefe | **Implementado**; un único tema |
| Buses y volumen | **Implementado** |
| Camera shake / hitstop | **Implementado** |
| Mezcla final | **Pendiente** |
