# ASHEN VEIL — CONVENCIONES DE DESARROLLO

**Versión:** 0.1
**Fecha:** 2026-12-13

---

## 1. Idioma

- **Documentación:** español.
- **Código, identificadores, nombres de archivos y commits:** inglés.
- **Comentarios de código:** inglés para APIs y sistemas; español permitido para notas de diseño.
- **UI del juego:** español inicialmente; la localización se diseñará más adelante.

## 2. GDScript

- Usar GDScript tipado siempre que sea razonable.
- Indentación con **tabs** (convención de Godot).
- `snake_case` para archivos, funciones, variables y señales.
- `PascalCase` para `class_name`.
- `UPPER_SNAKE_CASE` para constantes.
- Preferir composición sobre herencia profunda.
- Evitar `get_node("../../...")`; usar `@onready`, exports o señales.
- No usar autoloads salvo servicios transversales reales.
- Una clase por archivo; el nombre del archivo coincide con la clase.
- Funciones cortas y con una responsabilidad clara.
- Usar `@warning_ignore` solo con justificación.

### Ejemplo

```gdscript
class_name HealthComponent
extends Node

signal died

@export var max_health: int = 100

var current_health: int


func _ready() -> void:
	current_health = max_health


func apply_damage(amount: int) -> void:
	current_health = maxi(current_health - amount, 0)
	if current_health == 0:
		died.emit()
```

## 3. Escenas y recursos

- Nombre de escena en `snake_case`: `player.tscn`, `boss_abbess.tscn`.
- Un nodo raíz con un script claro y una responsabilidad.
- Preferir escenas instanciables y composición de componentes.
- Recursos de datos con prefijo de dominio: `weapon_sword_voice_01.tres`, `attack_light_01.tres`.
- No guardar estado de gameplay en recursos compartidos; los recursos son datos inmutables de diseño.

## 4. Assets

- Prefijos: `chr_`, `env_`, `ui_`, `vfx_`, `item_`, `sfx_`, `mus_`, `amb_`.
- Placeholders con sufijo `__placeholder` y registro en `assets/art/PLACEHOLDERS.md`.
- Formatos: PNG para pixel art, OGG/WAV para audio, fuente bitmap para UI.
- No descargar assets de procedencia desconocida.
- Documentar autoría y licencia de cada asset externo.

## 5. Tests

- Archivos `test_<sistema>.gd` en `tests/unit/`.
- Métodos `test_<comportamiento>`.
- Cada test debe ser independiente y no depender del orden de ejecución.
- Los tests no deben requerir ventana ni input real; usar headless.
- Un bug corregido debe añadir un test de regresión cuando sea posible.

Comando:

```powershell
godot --headless --path . --script res://tests/test_runner.gd
```

## 6. Git

- Rama principal: `main`.
- Ramas de trabajo: `feat/<tema>`, `fix/<tema>`, `docs/<tema>`, `chore/<tema>`.
- Commits en imperativo y con prefijo:
  - `feat:`
  - `fix:`
  - `docs:`
  - `test:`
  - `chore:`
  - `refactor:`
  - `art:`
- Commits pequeños y con una intención clara.
- No subir `.godot/`, builds ni archivos temporales.
- Los archivos `.uid` de Godot se versionan.

## 7. Documentación

- Mantener actualizados README, GDD, diseño técnico, dirección artística, roadmap y changelog.
- Cada fase termina con un informe de resultados.
- No afirmar que algo está terminado sin verificación.
- Las decisiones abiertas se documentan como pendientes, no se inventan.

## 8. Definición de “terminado”

Una tarea está terminada cuando:

1. Está implementada.
2. Tiene tests o verificación manual documentada.
3. No introduce errores críticos.
4. La documentación afectada está actualizada.
5. El cambio está revisado y commiteado.
