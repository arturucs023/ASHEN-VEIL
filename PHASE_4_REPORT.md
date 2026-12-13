# PHASE 4 REPORT — ASHEN VEIL

**Fase:** 4 · Inteligencia artificial y jefes
**Estado:** Implementado y verificado automáticamente; tuning y mecánicas únicas pendientes
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### IA de enemigos
- FSM reutilizable: PATROL, CHASE, WINDUP, ACTIVE, RECOVER, STAGGER, DEAD.
- Percepción por distancia y línea de vista con `RayCast2D`.
- Persecución, ataque, recuperación, stagger y muerte.
- Variantes data-driven: terrestre, voladora y a distancia.
- Nuevo enemigo a distancia: **Coro Mudo**, que lanza ondas mediante proyectiles.
- Sistema de proyectiles con colisión contra mundo y hurtbox del jugador.
- Los enemigos muertos se reinician en checkpoints; los jefes derrotados permanecen derrotados.

### Jefes
- Framework de jefe reutilizable sobre `EnemyBase` con `is_boss`.
- Soporte de hasta tres ataques por jefe y tres fases (100%, 50%, 25%).
- Cambio de fase al cruzar umbrales de vida, con ajuste de cooldown.
- Barra de jefe en HUD que muestra el jefe más cercano.
- Mensaje de victoria específico por jefe.
- Tres jefes implementados:
  - **El Sepulturero de Nombres** (Arena del Sepulturero): slam y sweep, fase 2.
  - **La Abadesa del Velo** (Coro Vacío): onda a distancia, sweep y slam, fases 2 y 3.
  - **El Primer Veedor** (Campanario Menor): ataques rápidos de espada, sweep y golpe pesado, fases 2 y 3.

### Datos y arquitectura
- `EnemyData` con ataques primario, secundario y terciario.
- `AttackData` con proyectil opcional, velocidad y parámetros propios.
- Los jefes se definen como recursos, no como clases duplicadas.
- El HUD resuelve el jefe activo por cercanía para evitar ambigüedad con varios jefes en el nivel.

## 2. Archivos principales

- `scripts/enemies/enemy_base.gd`
- `resources/enemies/enemy_data.gd`
- `resources/enemies/enemy_coro_mudo.tres`
- `resources/enemies/boss_abadesa.tres`
- `resources/enemies/boss_primer_veedor.tres`
- `resources/enemies/boss_sepulturero.tres`
- `scripts/combat/projectile.gd`
- `scenes/combat/projectile.tscn`
- `resources/attacks/attack_choir_wave.tres`
- `resources/attacks/attack_crow_peck.tres`
- `resources/attacks/attack_boss_slam.tres`
- `resources/attacks/attack_boss_sweep.tres`
- `scripts/ui/hud.gd`
- `scripts/world/level_layout.gd`
- `scripts/world/level_manager.gd`
- `tests/integration/level_flow.gd`

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Suite unitaria | `godot --headless --path . --script res://tests/test_runner.gd` | **32/32 PASS** |
| Combate integrado | `godot --headless --path . --script res://tests/integration/combat_flow.gd` | **3/3 PASS** |
| Vertical slice integrado | `godot --headless --path . res://tests/integration/level_flow.tscn` | **9/9 PASS** |
| Arranque del nivel | `godot --headless --path . res://scenes/world/level_01.tscn --quit-after 180` | Sin errores |

El test de integración verifica:
- Cambio de fase de un jefe al bajar del 50% de vida.
- Detección y persecución de un enemigo terrestre.
- Ataque a distancia del Coro Mudo con daño real al jugador.
- Checkpoint, guardado/carga, pickups, atajo, pausa, progresión y bucle de muerte.

## 4. Problemas encontrados y corregidos

1. **Línea de vista apuntando a los pies del jugador.** El raycast impactaba contra el suelo. Se corrigió apuntando al centro del cuerpo.
2. **Proyectil acoplado a `EnemyData`.** Todos los ataques de un enemigo con proyectil disparaban a distancia. Se movió la configuración del proyectil a `AttackData`, permitiendo jefes híbridos melee/ranged.
3. **HUD ambiguo con varios jefes.** Se selecciona el jefe vivo más cercano al jugador.

## 5. Limitaciones

- Los jefes comparten la misma FSM base; no tienen todavía mecánicas únicas de arena, invocación o cambio de escenario.
- Las arenas de jefe no se cierran durante el combate.
- No hay intros, cinemáticas ni música de jefe.
- El arte de enemigos y jefes es placeholder con tintes.
- El equilibrio de daño, vida y ventanas requiere playtest.
- La IA no navega entre salas ni usa pathfinding.

## 6. Tareas pendientes

- Arenas con cierre de puertas y recompensa.
- Mecánicas exclusivas por jefe.
- Más variantes de enemigos.
- Audio y feedback visual de combate.
- Continuar con Fase 5: expansión del mundo y regiones.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| FSM de enemigos | **Implementado y verificado** |
| Enemigo a distancia | **Implementado y verificado** |
| Framework de jefes | **Implementado y verificado** |
| Tres jefes | **Implementado**; tuning pendiente |
| Arenas cerradas | **Pendiente** |
| Música/intro de jefes | **Pendiente** |
