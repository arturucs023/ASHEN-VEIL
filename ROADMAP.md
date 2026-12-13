# ASHEN VEIL — ROADMAP

**Versión:** 0.1
**Última actualización:** 2026-12-13

---

## 1. Principios del roadmap

- No se avanza de fase si hay errores críticos en la actual.
- Cada fase tiene objetivos, entregables y criterio de salida verificable.
- El alcance se controla: primero un vertical slice que demuestre calidad; después, producción.
- La documentación se actualiza en cada fase.

## 2. Fases

| Fase | Objetivo | Entregables principales | Criterio de salida | Estado |
|---|---|---|---|---|
| **0. Preproducción** | Preparar técnica y documentalmente el proyecto | Documentación, proyecto Godot, estructura, input map, tests, Git | Proyecto abre; tests pasan; estructura y docs revisadas | **Completada** |
| **1. Núcleo** | Movimiento y combate base | Player controller, FSM, frame data, Combat Resolver, Combat Lab, tests | Combate de laboratorio jugable y ajustable; tests verdes | **Completada (núcleo automatizado)**; playtest manual pendiente |
| **2. Vertical slice** | Demostrar el juego completo en miniatura | Segmento de Tierras Marchitas, 2 enemigos, 1 miniboss, checkpoint, guardado, HUD, arte | 20–30 min jugables; 60 FPS; sin bugs críticos | **Completada (automatizada)**; playtest manual y pulido pendientes |
| **3. Sistemas** | Completar el bucle de RPG | Inventario, equipo, atributos, nivel, muerte/recuperación, mapa, diálogo, NPCs | Bucle completo menú → mundo → muerte → recuperación → guardado | **Completada (automatizada)**; UI final pendiente |
| **4. Contenido** | Producir el juego | Regiones, enemigos, jefes, armas, items, NPCs, misiones | Contenido completo y conectado | **En curso**; IA y 3 jefes listos |
| **5. Audio/UI/Narrativa** | Dar identidad final | Música, SFX, UI definitiva, diálogos, finales | Pase de pulido coherente | Pendiente |
| **6. QA/Balance** | Estabilizar y balancear | Tests, playtests, rendimiento, accesibilidad, guardado | Release candidate estable | Pendiente |
| **7. Release** | Publicar | Builds, tienda, material de lanzamiento | Lanzamiento | Pendiente |

## 3. Vertical slice (Fase 2)

**Nombre de trabajo:** “El Umbral de la Campana Hueca”.

### Contenido mínimo

- 12–18 salas de Las Tierras Marchitas.
- Movimiento completo: idle, correr, saltar, caer, aterrizar, esquivar.
- Combate: ataque ligero, pesado, bloqueo, parry, resistencia, muerte y reaparición.
- 2 tipos de enemigo normal + 1 miniboss.
- 1 Campana de Descanso.
- 1 atajo desbloqueable.
- 1 NPC.
- 1 arma nueva.
- 1 pieza de armadura.
- HUD, menú principal, pantalla de muerte y guardado/carga.

### Criterios de aceptación

- 60 FPS estables en el hardware objetivo del slice.
- Controles responsivos con input buffer.
- Hitboxes/hurtboxes correctas y combate consistente.
- Guardado íntegro tras cerrar y reabrir el juego.
- Sin bugs críticos de progresión.
- Sensación de peso y peligro validada en playtest.

## 4. Hitos

| Hito | Descripción | Fase |
|---|---|---|
| M0 | Proyecto y documentación base | 0 |
| M1 | Combat Lab jugable | 1 |
| M2 | Vertical slice jugable de principio a fin | 2 |
| M3 | Bucle de progresión completo | 3 |
| M4 | Contenido completo | 4 |
| M5 | Release candidate | 6 |
| M6 | Lanzamiento | 7 |

## 5. Riesgos de planificación

- El arte y la animación son el mayor coste del proyecto.
- El alcance de siete regiones exige disciplina y posibles recortes.
- El “feel” del combate requiere iteración y playtests reales.
- La calidad visual no se negocia; si un sistema no se siente bien, no se considera terminado.

## 6. Próximo paso

Fase 1: implementar el núcleo de movimiento y combate en el Combat Lab, sin contenido de mundo todavía.
