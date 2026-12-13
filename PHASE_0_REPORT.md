# PHASE 0 REPORT — ASHEN VEIL

**Fase:** 0 · Preproducción técnica y organización inicial
**Estado:** Completada y verificada
**Fecha:** 2026-12-13
**Entorno:** Windows, PowerShell
**Motor:** Godot 4.8 stable (`4.8.stable.official.6b1d9928d`)

---

## 1. Trabajo realizado

- Se inicializó el proyecto Godot con configuración pixel-art: resolución interna 640×360, escalado entero, aspecto keep, filtro nearest y snap 2D.
- Se configuró el tick de física a 60 Hz y el renderer GL Compatibility.
- Se creó la escena bootstrap vacía `scenes/bootstrap/main.tscn` y se configuró como escena principal.
- Se generó el input map inicial para **Xbox y teclado/ratón** mediante una utilidad de desarrollo reproducible.
- Se creó la estructura modular de directorios para arte, audio, recursos de datos, escenas, scripts, tests y herramientas.
- Se preparó un harness de tests en GDScript con descubrimiento automático de tests unitarios.
- Se escribieron tests de configuración del proyecto, escena principal, input map y estructura de directorios.
- Se documentaron visión, GDD, diseño técnico, dirección artística, roadmap, changelog, convenciones y política de placeholders.
- Se inicializó el repositorio Git en la rama `main` con `.gitignore`, `.gitattributes` y `.editorconfig`.

## 2. Archivos creados

### Documentación

- `README.md`
- `GAME_DESIGN_DOCUMENT.md`
- `TECHNICAL_DESIGN.md`
- `ART_DIRECTION.md`
- `ROADMAP.md`
- `CHANGELOG.md`
- `docs/CONVENTIONS.md`
- `assets/art/PLACEHOLDERS.md`
- `PHASE_0_REPORT.md` (este informe)

### Proyecto y configuración

- `project.godot`
- `.gitignore`
- `.gitattributes`
- `.editorconfig`
- `scenes/bootstrap/main.tscn`

### Tests y herramientas

- `tests/test_case.gd`
- `tests/test_runner.gd`
- `tests/unit/test_project_setup.gd`
- `tools/configure_input_map.gd`

### Estructura

- `assets/art/` (personajes, enemigos, jefes, entorno, UI, VFX)
- `assets/audio/` (música, SFX, ambientes)
- `assets/fonts/`
- `resources/` (attacks, enemies, items, weapons, world, dialogue, quests)
- `scenes/` (bootstrap, combat, debug, entities, ui, world)
- `scripts/` (core, combat, player, enemies, world, items, progression, narrative, ui, audio, save, debug)
- `tests/` (unit, integration)
- `tools/`

## 3. Configuración aplicada

### `project.godot`

| Ajuste | Valor |
|---|---|
| Resolución interna | 640×360 |
| Ventana inicial | 1280×720 |
| Stretch mode | `canvas_items` |
| Aspect | `keep` (valor por defecto de Godot, verificado) |
| Scale mode | `integer` |
| Renderer | `gl_compatibility` |
| Filtro de textura | Nearest (`0`) |
| Snap de transforms | `true` |
| Snap de vértices | `true` |
| Física | 60 Hz (valor por defecto, verificado) |
| Escena principal | `res://scenes/bootstrap/main.tscn` |

### Input map

15 acciones configuradas: `move_left`, `move_right`, `move_up`, `move_down`, `jump`, `dodge`, `light_attack`, `heavy_attack`, `block`, `parry`, `interact`, `use_item`, `pause`, `inventory`, `map`.

Cada acción tiene al menos un binding de teclado/ratón y uno de mando Xbox. Deadzone inicial: 0.25.

### Git

- Repositorio inicializado en la rama `main`.
- `.gitignore` para caché de Godot, builds, IDEs y temporales.
- `.gitattributes` con normalización LF y binarios declarados.
- `.editorconfig` con tabs para GDScript y UTF-8/LF.

## 4. Pruebas ejecutadas

| Comprobación | Comando | Resultado real |
|---|---|---|
| Versión del motor | `godot --version` | `4.8.stable.official.6b1d9928d` |
| Apertura/importación del proyecto | `godot --headless --editor --path . --quit` | Proyecto importado sin errores |
| Escena inicial | `godot --headless --path . --quit-after 2` | Escena ejecutada sin errores |
| Tests automatizados | `godot --headless --path . --script res://tests/test_runner.gd` | **8 tests ejecutados, 0 fallidos** |
| Enlaces locales de documentación | Script PowerShell de validación | OK tras corregir un enlace |
| Estructura de directorios | Test automatizado + inspección manual | Directorios requeridos presentes |
| Git | `git init -b main` + `git status` | Repositorio inicializado correctamente |

### Tests que pasan

1. `test_internal_resolution_is_640x360`
2. `test_integer_scaling_and_keep_aspect`
3. `test_nearest_filter_and_pixel_snap`
4. `test_physics_tick_is_60_hz`
5. `test_main_scene_is_configured_and_loads`
6. `test_core_input_actions_exist`
7. `test_core_actions_have_keyboard_and_xbox_bindings`
8. `test_required_directories_exist`

## 5. Resultados reales

- **Godot abre el proyecto:** verificado en modo headless con importación del editor.
- **La escena inicial funciona:** verificado ejecutando el proyecto durante 2 frames sin errores.
- **Tests disponibles:** 8/8 en verde.
- **Estructura de carpetas:** verificada por test y por inspección del árbol.
- **Documentación:** revisada; los enlaces locales resuelven correctamente.
- **Limitaciones:** documentadas en la sección 7.

No se ha declarado terminada ninguna tarea que no haya sido ejecutada o comprobada.

## 6. Problemas encontrados

1. **Godot no estaba instalado inicialmente.** Se instaló Godot Engine 4.8 mediante `winget` desde la release oficial de GitHub. El hash del paquete fue verificado por winget.
2. **El comando `godot` no estaba disponible en la shell actual.** Los cambios de `PATH` requieren reiniciar la shell y la creación de alias puede requerir permisos de administrador. Se usó la ruta completa al ejecutable de consola para todas las verificaciones.
3. **`ProjectSettings.save()` omite valores que coinciden con los defaults de Godot** (por ejemplo, `window/stretch/aspect` y el tick de física). Los valores efectivos son correctos y están cubiertos por tests.
4. **No hay verificación visual pixel-perfect en esta fase.** El entorno de ejecución es headless; la comprobación con captura a 720p/1080p/1440p queda para Fase 1 con una escena de prueba dedicada.
5. **No hay medición de rendimiento real.** Sin gameplay no existen escenas representativas que perfilar; los criterios están definidos en `TECHNICAL_DESIGN.md`.

## 7. Limitaciones pendientes

- No hay sistema de combate, movimiento de personaje ni gameplay implementado.
- El Combat Lab y sus herramientas visuales de depuración están planificados y documentados, pero **no implementados** todavía.
- No hay arte, animaciones, audio ni fuentes definitivas. La política de placeholders está documentada.
- No hay layout de buses de audio ni música.
- No hay presets de exportación ni build jugable.
- No hay CI configurado.
- No se ha probado con un mando Xbox físico.
- No hay menú de remapeo de controles.
- No hay sistema de guardado.
- El harness de tests es propio; la adopción de GUT/gdUnit4 queda como decisión abierta.
- La licencia del proyecto está pendiente de decisión.
- El proyecto fue verificado con Godot 4.8; debe revisarse la compatibilidad si se cambia de versión 4.x.

## 8. Conclusión

La Fase 0 queda cerrada con el proyecto Godot operativo, la estructura modular creada, el input map configurado, el harness de tests funcionando y la documentación fundacional escrita. El siguiente paso es la **Fase 1: núcleo de movimiento y combate en el Combat Lab**, sin contenido de mundo todavía.
