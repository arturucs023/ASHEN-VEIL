# ASHEN VEIL

Action RPG 2D Soulslike de pixel art ambientado en un reino decadente donde los nombres se deshacen bajo un velo de ceniza.

> Estado: **release candidate 0.9.0 exportada y verificada**; arte definitivo, mezcla final y playtest manual pendientes.
> Motor: **Godot 4.x** (verificado con Godot 4.8 en Windows).
> Documentación de diseño: [GDD](GAME_DESIGN_DOCUMENT.md) · [Diseño técnico](TECHNICAL_DESIGN.md) · [Dirección artística](ART_DIRECTION.md) · [Roadmap](ROADMAP.md).

---

## 1. Visión

ASHEN VEIL es un Soulslike 2D lateral con exploración interconectada, combate exigente basado en lectura de patrones, progresión de atributos y una identidad visual de fantasía oscura medieval en pixel art nativo.

El jugador encarna a **El Veedor**, el último miembro de una orden que custodiaba la **Campana Hueca**, el artefacto que pronunciaba el nombre de todas las cosas. Cuando la campana se quebró, el **Velo de Ceniza** cubrió el reino y quienes perdieron su nombre se convirtieron en los **Desollados**. El Veedor deberá atravesar un mundo en ruinas, recuperar los Nombres perdidos y decidir si restaura el orden antiguo o completa la extinción.

## 2. Estado actual

| Fase | Estado | Nota |
|---|---|---|
| 0. Preproducción | Completada | Proyecto Godot, estructura, input map, tests y documentación |
| 1. Núcleo de combate | Completada (automatizada) | Combat Lab jugable; playtest manual pendiente |
| 2. Vertical slice | Completada (automatizada) | 15 salas, enemigos, miniboss, checkpoint, HUD, menú, muerte y guardado |
| 3. Sistemas RPG | Completada (automatizada) | Atributos, nivel, inventario, equipo, consumibles, materiales, mapa y pausa |
| 4. IA y jefes | Completada (automatizada) | FSM, enemigo a distancia y 7 jefes con fases |
| 5. Mundo y exploración | Estructura completa | Hub + 7 regiones, 46 salas y puertas de viaje; contenido por región pendiente |
| 6. Narrativa y contenido | Base completada | Misiones, NPCs, diario, inscripciones y dos finales |
| 7. Arte definitivo | Pendiente | Placeholders identificados; arte procedural placeholder |
| 8. Audio y presentación | Base completada | SFX, ambientes por región, música de jefe y camera shake |
| 9. UI y accesibilidad | Base completada | Ajustes, volúmenes, remapeo y accesibilidad |
| 10. QA y optimización | Completada (automatizada) | 36 tests unitarios, 10 de integración, auditoría y 8 regiones verificadas |
| 11. Release | Release candidate | Build de Windows exportada y arrancada en headless |

El juego ya tiene un release candidate jugable con menú principal, hub, siete regiones, combate, progresión, guardado, jefes y dos finales. El arte y la mezcla de audio siguen siendo provisionales; la versión no se declara 1.0 final.

## 3. Requisitos

- **Godot 4.x** (el proyecto fue verificado con 4.8 stable).
- **Git**.
- Windows, Linux o macOS para desarrollo; el objetivo inicial de juego es PC.
- Mando Xbox y teclado/ratón para probar los controles.

## 4. Cómo abrir y ejecutar

```powershell
# Abrir el proyecto en el editor
godot --path .

# Ejecutar la escena principal
godot --path .
```

Si `godot` no está en el `PATH`, usar la ruta completa al ejecutable.

## 5. Build de Windows

Release candidate 0.9.0:

```powershell
build/windows/AshenVeil.exe
```

La build se genera con:

```powershell
godot --headless --path . --export-release "Windows Desktop" build/windows/AshenVeil.exe
```

Requiere las plantillas de exportación oficiales de Godot 4.8.

## 6. Cómo ejecutar los tests

```powershell
# Suite individual
godot --headless --path . --script res://tests/test_runner.gd

# Todas las suites (unitarias, integración y auditoría QA)
tools/run_tests.ps1 -Godot <ruta-a-godot>
```

El runner descubre automáticamente los métodos `test_*` de `tests/unit/*.gd`. El harness es propio y mínimo para no introducir dependencias en esta fase; puede migrarse a GUT o gdUnit4 si el proyecto lo necesita más adelante.

## 7. Controles iniciales

Los bindings están configurados en `project.godot` para **Xbox** y **teclado/ratón**.

| Acción | Teclado / Ratón | Xbox |
|---|---|---|
| Mover | WASD / Flechas | Stick izquierdo / D-pad |
| Saltar | Espacio | A |
| Esquivar | Shift | B |
| Ataque ligero | J / Clic izquierdo | RB |
| Ataque pesado | K / Clic derecho | RT |
| Bloquear | L | LB |
| Parry | I | LT |
| Interactuar | E | X |
| Usar objeto | Q | Y |
| Pausa | Escape | Start |
| Inventario | Tab | Back |
| Mapa | M | L3 |

La implementación de movimiento, combate y remapeo de controles pertenece a fases posteriores.

## 8. Estructura del proyecto

```text
assets/       Arte, audio y fuentes
docs/         Convenciones y documentación de apoyo
resources/    Recursos de datos (armas, ataques, enemigos, items, mundo)
scenes/       Escenas de Godot (bootstrap, entidades, combate, UI, debug)
scripts/      Código GDScript organizado por dominio
tests/        Harness y tests automatizados
tools/        Utilidades de desarrollo
```

La estructura completa y las reglas de dependencia están en [TECHNICAL_DESIGN.md](TECHNICAL_DESIGN.md).

## 9. Documentación

- [GAME_DESIGN_DOCUMENT.md](GAME_DESIGN_DOCUMENT.md) — visión, pilares, combate, mundo y progresión.
- [TECHNICAL_DESIGN.md](TECHNICAL_DESIGN.md) — arquitectura, ajustes de motor, criterios de rendimiento y testing.
- [ART_DIRECTION.md](ART_DIRECTION.md) — resolución, paleta, animación, pipeline y estándar de calidad.
- [ROADMAP.md](ROADMAP.md) — fases, objetivos y criterios de salida.
- [CHANGELOG.md](CHANGELOG.md) — historial de cambios.
- [docs/CONVENTIONS.md](docs/CONVENTIONS.md) — convenciones de código, nombres, tests y Git.
- [assets/audio/CREDITS.md](assets/audio/CREDITS.md) — procedencia y licencias del audio CC0.
- [AUTONOMOUS_PROGRESS.md](AUTONOMOUS_PROGRESS.md) — estado consolidado y próximos pasos.

## 10. Licencia

Pendiente de decisión. No se ha añadido una licencia al repositorio en esta fase.
