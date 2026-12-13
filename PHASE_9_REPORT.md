# PHASE 9 REPORT — ASHEN VEIL

**Fase:** 9 · Interfaz y accesibilidad
**Estado:** Opciones, accesibilidad y remapeo implementados y verificados técnicamente; prueba manual con mando pendiente
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Menús
- Menú principal con Continuar, Nueva partida, Opciones y Salir.
- Overlay modal de Opciones en el menú principal.
- Menú de pausa con pestañas: Inventario, Equipo, Atributos, Diario, Mapa, Ajustes y Sistema.
- HUD con vida, resistencia, Nombres, Cera, nivel, arma, jefe, sala y prompt de interacción.
- Pantalla de muerte.
- Diálogo con pausa del juego.
- Pantalla de finales con elección.

### Ajustes persistentes
- `SettingsManager` autoload con `user://settings.cfg`.
- Volumen de Master, Música, SFX y Ambiente.
- Pantalla completa.
- Sacudida de cámara on/off.
- Destellos on/off.
- Texto grande on/off.
- Remapeo de controles para 11 acciones.

### Accesibilidad
- Desactivar sacudida de cámara.
- Desactivar destellos.
- Texto de diálogo grande.
- Soporte de teclado/ratón y mando Xbox desde el diseño.
- Controles visibles y remapeables.
- Texto de diálogo siempre visible (el juego no depende de audio para la narrativa).

## 2. Archivos principales

- `scripts/core/settings_manager.gd`
- `scripts/ui/settings_panel.gd`
- `scripts/ui/settings_overlay.gd`
- `scripts/ui/pause_menu.gd`
- `scripts/ui/main_menu.gd`
- `scripts/ui/hud.gd`
- `scripts/ui/dialogue_ui.gd`
- `scripts/ui/death_overlay.gd`
- `scripts/ui/ending_choice_ui.gd`
- `scenes/ui/settings_panel.tscn`
- `scenes/ui/settings_overlay.tscn`
- `scenes/ui/main_menu.tscn`
- `scenes/ui/pause_menu.tscn`
- `scenes/ui/hud.tscn`
- `scenes/ui/dialogue_ui.tscn`
- `scenes/ui/death_overlay.tscn`
- `scenes/ui/ending_choice_ui.tscn`
- `tests/unit/test_settings.gd`

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Suite unitaria | `godot --headless --path . --script res://tests/test_runner.gd` | **36/36 PASS** |
| Integración del slice | `godot --headless --path . res://tests/integration/level_flow.tscn` | **10/10 PASS** |
| Menú principal | `godot --headless --path . --quit-after 5` | Sin errores |
| Arranque de las 8 regiones | loop headless `--quit-after 30` | **8/8 exit 0** |

El test de integración abre todas las pestañas del menú de pausa, incluida Ajustes, y verifica que se construyen sin errores. Los tests unitarios cubren la serialización de remapes de teclado y botón de mando.

## 4. Problemas encontrados y corregidos

1. **Acoplamiento del panel de ajustes a una única pantalla.** Se extrajo a `SettingsPanel` reutilizable, usado por pausa y por el overlay del menú principal.
2. **Captura inmediata del input del botón.** El remapeo ignora eventos durante los primeros 150 ms para no capturar la pulsación que abrió el modo escucha.
3. **Conflicto entre teclado y mando al remapear.** Se elimina solo el evento del mismo tipo de dispositivo, conservando el binding del otro.

## 5. Limitaciones

- La UI usa la fuente por defecto; falta tipografía bitmap y tema pixel-art final.
- El remapeo no se ha probado con un mando Xbox físico.
- No hay localización; todo el texto está en español.
- No hay opción de subtítulos separada porque no existen voces.
- No hay escalado de UI para distintas resoluciones más allá del escalado entero del viewport.
- No hay opciones de daltonismo ni de contraste alto.

## 6. Tareas pendientes

- Tipografía bitmap y tema visual definitivo.
- Prueba manual de remapeo con mando.
- Más opciones de accesibilidad.
- Continuar con Fase 10: QA y optimización.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Menú principal | **Implementado** |
| Pausa y pestañas | **Implementado** |
| Ajustes y persistencia | **Implementado** |
| Accesibilidad básica | **Implementado** |
| Remapeo | **Implementado**; prueba física pendiente |
| UI pixel-art final | **Pendiente** |
