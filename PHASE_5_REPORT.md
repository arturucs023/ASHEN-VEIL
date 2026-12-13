# PHASE 5 REPORT — ASHEN VEIL

**Fase:** 5 · Mundo y exploración
**Estado:** Estructura completa de las siete regiones implementada y verificada; contenido y arte por región pendientes
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Mundo multi-región
- Mundo organizado en **8 regiones**: hub + las siete regiones previstas.
- **46 salas** en total:
  - El Campanario Roto (hub): 1 sala.
  - Las Tierras Marchitas: 15 salas (vertical slice).
  - Las seis regiones restantes: 5 salas cada una.
- Cada región es una escena independiente con su propio `LevelManager` y `region_id`.
- `RegionLibrary` centraliza escenas, nombres y puntos de entrada.
- `LevelLayout` ahora contiene los grafos de todas las regiones.
- `LevelMap` ensambla mapas por región.
- Puertas de región (`RegionDoor`) que viajan entre escenas y conservan el progreso.
- Punto de entrada por región y respawn coherente al cargar.
- `GameState.current_region` persistido en el guardado.
- Continuar partida carga la región correcta.

### Regiones
1. El Campanario Roto (hub).
2. Las Tierras Marchitas.
3. La Catedral del Silencio.
4. Las Catacumbas del Olvido.
5. El Bosque de las Cenizas.
6. La Fortaleza Desmoronada.
7. El Reino Sumergido.
8. El Santuario Final.

### Jefes regionales
- Tierras Marchitas: El Sepulturero de Nombres.
- Catedral: La Abadesa del Velo.
- Catacumbas: El Custodio de los Huesos.
- Bosque: La Madre Hueca.
- Fortaleza: El Último Alcaide.
- Reino Sumergido: La Reina sin Nombre.
- Santuario: El Primer Veedor.

### Exploración
- Conexiones explícitas por región.
- Atajos, puertas, checkpoints y rutas secundarias en el slice principal.
- Tintes de paleta por región en el tilemap.
- Mapa esquemático region-aware.

## 2. Archivos principales

- `scripts/world/level_layout.gd`
- `scripts/world/region_library.gd`
- `scripts/world/region_door.gd`
- `scripts/world/level_map.gd`
- `scripts/world/level_manager.gd`
- `scenes/world/region_door.tscn`
- `scenes/world/regions/region_*.tscn`
- `resources/enemies/boss_custodio.tres`
- `resources/enemies/boss_madre_hueca.tres`
- `resources/enemies/boss_alcaide.tres`
- `resources/enemies/boss_reina.tres`
- `scripts/ui/map_view.gd`
- `scripts/ui/pause_menu.gd`
- `scripts/ui/main_menu.gd`
- `scripts/core/game_state.gd`

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Suite unitaria | `godot --headless --path . --script res://tests/test_runner.gd` | **33/33 PASS** |
| Integración del slice | `godot --headless --path . res://tests/integration/level_flow.tscn` | **9/9 PASS** |
| Arranque de las 8 regiones | loop headless `--quit-after 30` por escena | **8/8 exit 0, sin errores** |

Los tests estructurales verifican:
- Registro completo de regiones y escenas existentes.
- Salas únicas por región, posiciones válidas y grafos conectados.
- Conexiones entre salas adyacentes existentes.
- Entidades mínimas y puertas de región.
- Hub conectado con todas las regiones.
- Puntos de entrada válidos.
- Spawns sobre superficies y fuera de sólidos.
- Dimensiones de mapa y puertas abiertas solo donde hay conexión.
- Salas adyacentes no conectadas permanecen selladas.

## 4. Problemas encontrados y corregidos

1. **Grafo de salas con un spawn dentro de un pilar** en la Fortaleza. Se corrigió la celda.
2. **Dependencia del nivel único.** El sistema se generalizó a regiones mediante `region_id`, `RegionLibrary` y datos por región.
3. **Persistencia de la región actual.** Se añadió al guardado y a la carga del menú principal.
4. **Mapa y pausa acoplados al layout del slice.** Ahora consultan la región activa.

## 5. Limitaciones

- Las regiones comparten tileset y plantillas de sala; solo cambian el tinte y los enemigos. Falta arte propio por región.
- Cada región nueva tiene 5 salas, un boss y pocos encuentros. Es una estructura jugable, no contenido final.
- No hay NPCs ni misiones propias en la mayoría de regiones.
- Las puertas de región son placeholders visuales.
- No hay arenas cerradas de jefe.
- No hay final del juego ni condiciones de victoria globales.
- El equilibrio y la dificultad son provisionales.

## 6. Tareas pendientes

- Arte y tilesets propios por región.
- Más enemigos y variantes por región.
- NPCs, misiones y eventos.
- Arenas de jefe cerradas.
- Final del juego y créditos.
- Audio.
- Playtest y balance.
- Continuar con Fase 6: narrativa y contenido.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Estructura de 7 regiones + hub | **Implementado y verificado** |
| Puertas entre regiones | **Implementado**; flujo visual manual pendiente |
| Persistencia de región | **Implementado y verificado** |
| Identidad visual por región | **Parcial** (tinte, sin tilesets propios) |
| Contenido por región | **Parcial** (5 salas, jefe, pocos enemigos) |
| NPCs/misiones | **Pendiente** en la mayoría de regiones |
| Final del juego | **Pendiente** |
