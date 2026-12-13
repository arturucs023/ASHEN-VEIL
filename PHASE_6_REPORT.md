# PHASE 6 REPORT — ASHEN VEIL

**Fase:** 6 · Narrativa y contenido
**Estado:** Base narrativa implementada y verificada; contenido ampliable
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Funcionalidades implementadas

### Sistema de misiones
- `QuestLibrary` con definiciones de misión y descripciones por etapa.
- Etapas de misión persistidas en `GameState.quest_stages`.
- Serialización de misiones en el guardado.
- Tres misiones implementadas:
  - **La Campana Rota** (Cartógrafo).
  - **El Nombre Perdido** (Monja sin Boca).
  - **El Último Eco** (Eco de los Veedores).

### NPCs y diálogo
- `NPCLibrary` centraliza conversaciones y progresión de misiones.
- Cuatro NPCs con identidad propia:
  - El Cartógrafo Ciego.
  - La Monja sin Boca.
  - El Herrero de Nombres.
  - Eco de los Veedores.
- Diálogos que cambian según estado de misión, objetos y jefes derrotados.
- Recompensas narrativas: Nombres, Fragmentos de Nombre y Cera de Nombre.
- Tintes de placeholder distintos por NPC.

### Diario
- Nueva pestaña **Diario** en el menú de pausa.
- Muestra misiones activas, etapa actual y Nombres perdidos.
- Se actualiza con el estado del mundo.

### Lore ambiental
- `InscriptionLibrary` con textos de lore por región.
- Objeto interactivo de inscripción en piedra.
- Inscripciones en Tierras Marchitas, Catedral, Catacumbas y Santuario.
- Flags de mundo al leerlas.

### Finales
- Altar de la Campana Hueca que aparece tras derrotar al jefe final.
- UI de elección final con dos finales:
  - **Restaurar los Nombres**.
  - **Completar la extinción**.
- Opción de seguir explorando.
- Flag de final persistida en el guardado.
- Reinicio al menú principal tras el final.

## 2. Archivos principales

### Narrativa
- `scripts/narrative/quest_library.gd`
- `scripts/narrative/npc_library.gd`
- `scripts/narrative/inscription_library.gd`
- `scripts/world/npc.gd`
- `scripts/world/lore_inscription.gd`
- `scripts/world/ending_altar.gd`
- `scripts/ui/ending_choice_ui.gd`
- `scenes/world/lore_inscription.tscn`
- `scenes/world/ending_altar.tscn`
- `scenes/ui/ending_choice_ui.tscn`

### Integración
- `scripts/core/game_state.gd`
- `scripts/ui/pause_menu.gd`
- `scripts/world/level_manager.gd`
- `scripts/world/level_layout.gd`
- `tests/unit/test_save_and_state.gd`
- `tests/integration/level_flow.gd`

## 3. Pruebas ejecutadas

| Prueba | Comando | Resultado |
|---|---|---|
| Suite unitaria | `godot --headless --path . --script res://tests/test_runner.gd` | **34/34 PASS** |
| Integración del slice | `godot --headless --path . res://tests/integration/level_flow.tscn` | **10/10 PASS** |
| Arranque de regiones | loop headless por las 8 escenas | **8/8 exit 0** |

El test de integración verifica:
- Apertura de diálogo y arranque de misión.
- Apertura de inscripción de lore.
- Elección final registrada en `GameState`.
- Persistencia de etapas de misión en guardado/carga.

## 4. Problemas encontrados y corregidos

1. **Confusión entre inventario y objetos adquiridos.** Las misiones comprobaban `has_item`, que registra adquisición única, mientras el test añadía al inventario. Se alineó el test con el flujo real de pickup.
2. **Pausa durante diálogo.** El menú de pausa comprueba si el diálogo está abierto antes de abrirse.
3. **Diario dependiente de datos estáticos.** Se conectó a `GameState.quest_stages` y se añadió al test de pausa.

## 5. Limitaciones

- El diálogo es lineal; no hay ramas de elección salvo el final.
- No hay retratos ni animaciones de diálogo.
- Solo hay tres misiones y cuatro NPCs.
- Las inscripciones son pocas y el arte es placeholder.
- Los finales son texto + retorno al menú, sin secuencia cinematográfica.
- No hay localización.
- El Altar de la Campana solo aparece en Santuario tras derrotar al Primer Veedor; falta pulir el flujo de guardado posterior al final.

## 6. Tareas pendientes

- Más NPCs, misiones y eventos por región.
- Ramas de diálogo y decisiones intermedias.
- Retratos y UI de diálogo pixel-art.
- Secuencias de final más elaboradas.
- Créditos.
- Continuar con Fase 7: arte definitivo.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Sistema de misiones | **Implementado y verificado** |
| NPCs y diálogo | **Implementado**; contenido ampliable |
| Diario | **Implementado** |
| Inscripciones de lore | **Implementado** |
| Finales | **Implementado**; presentación pendiente |
| Persistencia narrativa | **Implementado y verificado** |
