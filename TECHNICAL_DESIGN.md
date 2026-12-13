# ASHEN VEIL — TECHNICAL DESIGN

**Versión:** 0.1
**Estado:** Bootstrap de Fase 0 verificado
**Fecha:** 2026-12-13
**Motor:** Godot 4.x (verificado con Godot 4.8 stable en Windows)
**Plataforma objetivo inicial:** PC (Windows), mando Xbox y teclado/ratón

---

## 1. Objetivos técnicos

1. **Rendimiento estable:** 60 FPS en el hardware objetivo, con margen para partículas y luces.
2. **Modularidad:** sistemas independientes y testeables, sin dependencias circulares.
3. **Datos sobre código:** armas, ataques, enemigos e items definidos como recursos.
4. **Determinismo de combate:** frame data y resolución de daño reproducibles y testeables.
5. **Persistencia fiable:** guardado versionado, atómico y validado.
6. **Iteración rápida:** herramientas de depuración visual y un Combat Lab configurable.
7. **Pixel art nativo:** resolución interna fija, escalado entero y filtro nearest.

## 2. Decisión de motor

**Godot 4.x** es el motor elegido. Razones:

- Renderizador 2D nativo y configuración pixel-perfect.
- Sistema de escenas composable para entidades y UI.
- `Resource` como formato de datos para contenido.
- GDScript tipado para iterar rápido; C# disponible si un sistema lo justifica.
- Exportación a Windows, Linux, macOS y Steam Deck.
- Código abierto, sin royalties.
- Ecosistema de testing suficiente (harness propio, GUT/gdUnit4 opcionales).

Alternativas descartadas: Unity 2D (más pesado y con licencias), GameMaker (débil en arquitectura y testing a gran escala), Unreal (sobredimensionado para 2D), motor propio (coste sin beneficio).

## 3. Configuración del proyecto (Fase 0)

Valores en `project.godot`:

| Ajuste | Valor | Estado |
|---|---|---|
| `application/config/name` | `Ashen Veil` | Configurado |
| `application/run/main_scene` | `res://scenes/bootstrap/main.tscn` | Configurado |
| `display/window/size/viewport_width` | `640` | Configurado |
| `display/window/size/viewport_height` | `360` | Configurado |
| `display/window/size/window_width_override` | `1280` | Configurado |
| `display/window/size/window_height_override` | `720` | Configurado |
| `display/window/stretch/mode` | `canvas_items` | Configurado |
| `display/window/stretch/aspect` | `keep` | Valor por defecto de Godot, verificado por test |
| `display/window/stretch/scale_mode` | `integer` | Configurado |
| `rendering/renderer/rendering_method` | `gl_compatibility` | Configurado |
| `rendering/textures/canvas_textures/default_texture_filter` | `0` (nearest) | Configurado |
| `rendering/2d/snap/snap_2d_transforms_to_pixel` | `true` | Configurado |
| `rendering/2d/snap/snap_2d_vertices_to_pixel` | `true` | Configurado |
| `physics/common/physics_ticks_per_second` | `60` | Valor por defecto, verificado por test |

El renderer `gl_compatibility` se elige por compatibilidad amplia en hardware modesto y por ser suficiente para 2D.

## 4. Criterios pixel-perfect (verificables)

Un render se considera pixel-perfect cuando cumple:

1. La resolución interna es exactamente **640×360**.
2. La ventana usa un **factor de escala entero**: 2× (1280×720), 3× (1920×1080), 4× (2560×1440), 6× (3840×2160).
3. No hay escalado fraccional: `scale_mode = integer` y `aspect = keep`.
4. La textura usa filtro **nearest**; no hay interpolación bilineal.
5. Los sprites y la cámara se alinean a la grid de píxeles (`snap_2d_transforms_to_pixel`, `snap_2d_vertices_to_pixel`).
6. Un píxel de arte ocupa exactamente N×N píxeles de pantalla, sin mezcla de colores.
7. La UI se dibuja a la resolución interna y usa fuentes bitmap a tamaños enteros.

**Verificación automática (Fase 0):** `tests/unit/test_project_setup.gd` comprueba resolución, escala entera, aspecto, filtro y snap.

**Verificación visual (Fase 1):** se añadirá una escena de prueba con un patrón de cuadros de 1 px, texto de referencia y captura a 720p/1080p/1440p. Hasta entonces, la comprobación visual queda pendiente.

## 5. Criterios de rendimiento (verificables)

### 5.1 Presupuesto objetivo

- **60 FPS estables** (16.67 ms por frame) en 1080p en hardware objetivo.
- **CPU:** ≤ 8 ms por frame en escenas de gameplay normales.
- **GPU:** ≤ 8 ms por frame en escenas de gameplay normales.
- **Margen:** ≥ 2 ms de holgura para picos de partículas y jefes.
- **Memoria:** sin crecimiento sostenido por fugas en 30 minutos de juego.

### 5.2 Reglas

- Sin asignaciones por frame en rutas calientes (combate, IA, VFX).
- Pooling de partículas, números de daño y proyectiles.
- Límite de luces dinámicas por sala; luces estáticas horneadas cuando sea posible.
- Carga por sala/región, no del mundo completo.
- Atlas de texturas y reutilización de materiales.
- Perfilado con el profiler de Godot y overlay propio.

### 5.3 Medición

La medición real requiere gameplay. En Fase 0 no hay escenas jugables, por lo que **no se declara ningún resultado de rendimiento**. El benchmark y el overlay se implementarán en Fase 1.

## 6. Arquitectura

### 6.1 Capas

```text
Presentación   → Animación, VFX, UI, Audio
Simulación     → Player, Combat, Enemy AI, Boss, World
Datos          → Resources: armas, ataques, enemigos, items, diálogos
Servicios      → EventBus, GameState, SaveManager, SceneRouter, AudioManager
```

Regla: las dependencias apuntan hacia abajo. La UI escucha eventos y emite intenciones; no modifica el combate directamente.

### 6.2 Módulos

| Módulo | Responsabilidad |
|---|---|
| Player Controller | Movimiento, estados, input buffer, interacción |
| Combat System | Frame data, hitboxes, daño, stamina, parry, hitstop |
| Enemy AI | Percepción, FSM, patrones, reacciones |
| Boss System | Fases, ataques, arena, transiciones |
| Inventory / Equipment | Items, slots, peso, mejoras |
| Progression | Atributos, nivel, escalado, Nombres |
| Save System | Serialización versionada, validación, backups |
| Dialogue / Quest | Diálogos, flags, misiones |
| World Manager | Regiones, salas, checkpoints, atajos, encuentros |
| Audio Manager | Buses, música adaptativa, SFX |
| UI Manager | HUD, menús, mapas, inventario |

### 6.3 Autoloads

Solo servicios transversales reales: `EventBus`, `GameState`, `SaveManager`, `AudioManager`, `SceneRouter`. Se evitarán autoloads de conveniencia.

### 6.4 Estructura de directorios

```text
res://
├── assets/
│   ├── art/            Sprites, tilesets, UI, VFX
│   ├── audio/          Música, SFX, ambientes
│   └── fonts/          Fuentes bitmap
├── docs/               Convenciones y documentación de apoyo
├── resources/          Recursos de datos (.tres)
│   ├── attacks/        AttackData
│   ├── enemies/        EnemyData
│   ├── items/          ItemData
│   ├── weapons/        WeaponData
│   ├── world/          Datos de regiones y salas
│   ├── dialogue/       Diálogos
│   └── quests/         Misiones
├── scenes/
│   ├── bootstrap/      main.tscn
│   ├── combat/         Escenas de combate
│   ├── debug/          Combat Lab y overlays
│   ├── entities/       player, enemies, bosses
│   ├── ui/             HUD y menús
│   └── world/          Regiones, salas, checkpoints
├── scripts/            Código por dominio
├── tests/
│   ├── unit/           Tests del harness
│   ├── integration/    Tests de escenas y flujos
│   └── test_runner.gd
└── tools/              Utilidades de desarrollo
```

## 7. Arquitectura de combate

### 7.1 AttackData

Campos mínimos:

```text
id, display_name, animation
startup_frames, active_frames, recovery_frames
cancel_windows
hitbox_frames[] (frame, offset, size, damage, poise, hitstop, knockback)
stamina_cost
scaling (strength, dexterity, faith, arcane)
sfx, vfx
```

### 7.2 CombatResolver

Lógica pura:

1. Recibe el estado de atacante y defensor.
2. Comprueba frame activo, hitbox y hurtbox.
3. Aplica i-frames, bloqueo, parry o daño.
4. Calcula daño, poise, stamina y hitstop.
5. Emite eventos (`hit_landed`, `parry_success`, `guard_broken`, `entity_died`).

Debe poder testearse sin escena, animación ni input.

### 7.3 Herramientas de depuración visual

Previstas para el Combat Lab de Fase 1:

- Hitboxes y hurtboxes coloreadas por tipo.
- Frame actual, fase (startup/active/recovery) y frame advantage.
- Valores de daño, poise, stamina e i-frames.
- Historial de eventos de combate.
- Congelar frame, avanzar frame a frame, repetir ataque.
- Dummy configurable (vida, poise, bloqueo, parry).
- Overlay de rendimiento (FPS, frame time, draw calls, partículas).

### 7.4 Sistema de animación

- `AnimationClip` define frames, fps, loop, prioridad, flag provisional y eventos por frame.
- `AnimationSet` agrupa clips por personaje.
- `AnimClipLibrary` es la fuente única de clips de Veedor, Peregrino, Cuervo y Sepulturero.
- `CharacterAnimator` construye `SpriteFrames`, controla `AnimatedSprite2D` y expone señales de frame, evento, fin y clip faltante. `play_state()` permite alternar locomotion y bloquea hurt/stagger/death mientras su clip no termina.
- `Player` y `EnemyBase` integran el animador: la FSM mapea estados a clips y la física/hitbox permanece determinista; los eventos `hitbox_on`/`hitbox_off` están alineados con `AttackData` y alimentan feedback y guías de depuración.
- Los clips faltantes se reportan explícitamente; no se rellenan duplicando frames (`test_animation_library.gd` lo verifica).
- `Animation Lab` (`scenes/debug/animation_lab.tscn`) permite reproducir, pausar, avanzar frame a frame, cambiar velocidad y visualizar pivote, alineación, hurtbox y hitbox resaltada por evento.
- Arte: SVG es la fuente; `tools/svg_art.gd` rasteriza con Godot, aplica paleta fija y alpha threshold, y guarda PNG de runtime. Los rigs paramétricos generan posturas distintas por frame.
- Estado actual: pipeline y animaciones integradas y verificadas por tests; pendiente de revisión visual humana y del `stagger` dedicado.

## 8. IA de enemigos

FSM mínima: `Idle`, `Patrol`, `Alert`, `Approach`, `Attack`, `Recover`, `Retreat`, `Stagger`, `Dead`.

Percepción: distancia, cono de visión, línea de vista y estímulos (ruido, daño recibido).

Jefes: máquina de estados por fases, selección de ataques con pesos, cooldowns y transiciones. Nada de “input reading” injusto; las reacciones deben ser legibles y consistentes.

## 9. Guardado

Formato: JSON versionado en `user://saves/slot_XX.json`.

```json
{
  "save_version": 1,
  "player": {},
  "world": {},
  "inventory": {},
  "equipment": {},
  "progression": {},
  "npcs": {},
  "quests": {},
  "shortcuts": [],
  "checkpoint": {},
  "playtime": 0,
  "checksum": ""
}
```

Reglas:

- Escritura atómica: archivo temporal + rename.
- Checksum SHA-256 del contenido.
- Backup del guardado anterior.
- Validación de esquema y migraciones por versión.
- Tests de corrupción, versión antigua y campos faltantes.

## 10. Input

Diseñado desde el inicio para **Xbox + teclado/ratón**. Deadzone inicial: 0.25.

| Acción | Teclado/Ratón | Xbox |
|---|---|---|
| move_left | A / ← | D-pad ← / stick izquierdo −X |
| move_right | D / → | D-pad → / stick izquierdo +X |
| move_up | W / ↑ | D-pad ↑ / stick izquierdo −Y |
| move_down | S / ↓ | D-pad ↓ / stick izquierdo +Y |
| jump | Espacio | A |
| dodge | Shift | B |
| light_attack | J / Clic izquierdo | RB |
| heavy_attack | K / Clic derecho | RT |
| block | L | LB |
| parry | I | LT |
| interact | E | X |
| use_item | Q | Y |
| pause | Escape | Start |
| inventory | Tab | Back |
| map | M | L3 |

Pendiente: remapeo en menú, detección de dispositivo, glifos de mando dinámicos.

## 11. Testing

### 11.1 Harness actual

- `tests/test_runner.gd`: descubre tests `test_*` en `tests/unit/*.gd`.
- `tests/test_case.gd`: assertions mínimas (`assert_true`, `assert_eq`, etc.).
- Ejecución: `godot --headless --path . --script res://tests/test_runner.gd`.

### 11.2 Estrategia

| Nivel | Qué cubre |
|---|---|
| Unitario | Fórmulas de daño, stamina, inventario, guardado, escalado |
| Integración | Carga de escenas, flujos de checkpoint/muerte, guardado/carga |
| Manual | Combat Lab, playtests de feel, pixel-perfect visual |
| Rendimiento | Benchmarks por escena, perfilado continuo |

### 11.3 CI

Pendiente. El runner headless es compatible con GitHub Actions u otro CI cuando se configure el repositorio remoto.

## 12. Convenciones y calidad

- Documentación en español; código e identificadores en inglés.
- GDScript tipado, indentación con tabs, `snake_case` para archivos y funciones, `PascalCase` para clases.
- Una escena = una responsabilidad; composición sobre herencia profunda.
- Sin rutas de nodo largas ni acoplamientos ocultos; usar señales, exports y eventos.
- Todo cambio debe pasar los tests existentes y actualizar la documentación afectada.

Detalle completo en [docs/CONVENTIONS.md](docs/CONVENTIONS.md).

## 13. Riesgos técnicos

| Riesgo | Mitigación |
|---|---|
| Feel del combate | Combat Lab, frame data ajustable, playtests |
| Complejidad de IA | FSM simple y legible primero; utility scoring después |
| Corrupción de guardado | Escritura atómica, checksum, backups, tests |
| Rendimiento | Presupuestos, pooling, perfilado desde Fase 1 |
| Deuda de arquitectura | Reglas de dependencia, tests, revisión por fase |

## 14. Decisiones pendientes

- ¿GUT/gdUnit4 o mantener harness propio?
- ¿C# para algún sistema o todo GDScript?
- ¿FMOD/Godot Audio nativo para música adaptativa?
- ¿Plugins de pixel art/importación necesarios?
- ¿Soporte de Steam Deck y resoluciones objetivo finales?
