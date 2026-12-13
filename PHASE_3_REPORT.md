# PHASE 3 REPORT — ASHEN VEIL

**Fase:** 3 · Sistemas RPG
**Estado:** Implementado y verificado automáticamente; arte/UX final pendiente
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Atributos y progresión
- `CharacterStats` con los seis atributos: Vitalidad, Resistencia, Fuerza, Destreza, Fe y Arcano.
- Vida máxima, resistencia máxima y carga de equipamiento derivadas de atributos.
- Coste de subida de nivel creciente.
- Subida de nivel gastando Nombres.
- Escalado de arma por atributos.
- Nivel de arma y refuerzo con materiales.

### Inventario y equipamiento
- Inventario persistente por id y cantidad.
- Objetos consumibles (Cera de Nombre).
- Materiales (Fragmento de Nombre).
- Armas y armaduras como recursos equipables.
- Equipamiento de arma/armadura con efecto real en combate, vida y defensa.
- Peso de equipamiento: afecta velocidad de esquiva e i-frames cuando se supera el umbral.
- Uso de consumible desde el mundo (`use_item`) y desde el menú.

### Interfaz RPG
- Menú de pausa con pestañas:
  - **Inventario:** lista de objetos, usar/equipar.
  - **Equipo:** arma y armadura actuales, carga, refuerzo de arma, armas y armaduras poseídas.
  - **Atributos:** nivel, Nombres, coste, seis atributos y estadísticas derivadas. La subida de nivel requiere estar cerca de una Campana de Descanso.
  - **Mapa:** vista esquemática del grafo de salas, revelando solo salas visitadas y marcando la actual.
  - **Sistema:** guardar, volver al menú principal y cerrar.
- HUD ampliado con Nombres, Cera, nivel, arma, jefe y sala actual.
- Pausa real del árbol de escenas con UI que sigue procesando input.

### Persistencia
- `GameState` guarda atributos, inventario, niveles de arma y salas visitadas.
- Guardado/carga integrados con el sistema existente.
- La Máscara de Ceniza y el checkpoint siguen funcionando con el nuevo estado.

## 2. Archivos principales

### Progresión y datos
- `scripts/progression/character_stats.gd`
- `resources/weapons/weapon_data.gd`
- `resources/items/armor_data.gd`
- `resources/items/consumable_data.gd`
- `resources/items/material_data.gd`
- `scripts/items/item_library.gd`
- Recursos de consumible y material en `resources/items/`.

### UI
- `scripts/ui/pause_menu.gd`
- `scripts/ui/map_view.gd`
- `scenes/ui/pause_menu.tscn`
- `scripts/ui/hud.gd`
- `scenes/ui/hud.tscn`

### Núcleo
- `scripts/core/game_state.gd`
- `scripts/core/save_manager.gd`
- `scripts/player/player.gd`
- `scripts/world/level_manager.gd`
- `scripts/world/world_pickup.gd`

### Tests
- `tests/unit/test_save_and_state.gd` ampliado.
- `tests/integration/level_flow.tscn` ampliado con pausa y progresión.

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Suite unitaria | `godot --headless --path . --script res://tests/test_runner.gd` | **32/32 PASS** |
| Combate integrado | `godot --headless --path . --script res://tests/integration/combat_flow.gd` | **3/3 PASS** |
| Vertical slice integrado | `godot --headless --path . res://tests/integration/level_flow.tscn` | **7/7 PASS** |
| Arranque del nivel | `godot --headless --path . res://scenes/world/level_01.tscn --quit-after 180` | Sin errores |

El test de integración verifica, además de lo anterior:
- El menú de pausa construye sus cinco pestañas sin errores.
- La subida de Vitalidad gasta Nombres, aumenta el nivel y actualiza la vida máxima del jugador.

## 4. Problemas encontrados y corregidos

1. **Conflicto de nombre `material`** con una propiedad nativa de `Area2D`. El campo se renombró a `material_data`.
2. **Inferencia de tipos en tests** al acceder a propiedades de `GameState` sin tipar. Se añadieron tipos explícitos.
3. **Dependencia de orden en la carga de clases globales** (`CharacterStats` no registrado en la primera ejecución). Se resolvió ejecutando la importación del editor antes de los tests.

## 5. Limitaciones

- La UI usa la fuente por defecto y un tema provisional; no es la UI pixel-art final.
- Solo hay un consumible y un material implementados.
- Fe y Arcano todavía no habilitan hechizos o resonancias propias.
- El poise de armadura está en los datos, pero aún no se aplica al combate.
- El mapa es esquemático, sin iconos ni leyenda final.
- El refuerzo de arma solo sube daño; no cambia el moveset.
- No hay playtest visual humano.

## 6. Tareas pendientes

- Más armas, armaduras, consumibles y materiales.
- Hechizos/resonancias ligados a Fe y Arcano.
- UI pixel-art definitiva.
- Aplicar poise de armadura y estados.
- Tests de uso de consumibles y refuerzo de arma.
- Continuar con Fase 4: IA y jefes.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Atributos y nivel | **Implementado y verificado** |
| Inventario | **Implementado y verificado** |
| Equipo y carga | **Implementado y verificado** |
| Consumibles | **Implementado**; test dedicado pendiente |
| Materiales y mejoras | **Implementado**; test dedicado pendiente |
| Checkpoints y guardado | **Implementado y verificado** |
| Mapa | **Implementado**; arte final pendiente |
| UI pixel-art final | **Pendiente** |
