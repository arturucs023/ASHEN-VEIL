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
| **1. Núcleo jugable** | Movimiento y combate base | Player controller, FSM, frame data, Combat Resolver, Combat Lab, tests | Combate de laboratorio jugable y ajustable; tests verdes | **Completada (automatizada)**; playtest manual pendiente |
| **2. Vertical slice** | Demostrar el juego completo en miniatura | 15 salas de Tierras Marchitas, enemigos, miniboss, checkpoint, guardado, HUD, arte | 20–30 min jugables; 60 FPS; sin bugs críticos | **Completada (automatizada)**; playtest manual y pulido pendientes |
| **3. Sistemas RPG** | Completar el bucle de RPG | Inventario, equipo, atributos, nivel, muerte/recuperación, mapa, diálogo, NPCs | Bucle completo menú → mundo → muerte → recuperación → guardado | **Completada (automatizada)**; UI final pendiente |
| **4. IA y jefes** | Enemigos variados y jefes reutilizables | FSM, enemigo a distancia, 7 jefes, fases | Enemigos y jefes funcionales | **Completada (automatizada)**; tuning y mecánicas únicas pendientes |
| **5. Mundo y exploración** | Construir el mundo interconectado | Hub + 7 regiones, 46 salas, puertas, atajos, checkpoints | Mundo navegable y conectado | **Estructura completa**; contenido por región pendiente |
| **6. Narrativa y contenido** | NPCs, misiones, lore y finales | Diálogos, misiones, flags, finales | Historia con principio y final | **Completada (base)**; contenido ampliable |
| **7. Arte definitivo** | Sustituir placeholders | Sprites, animaciones, tilesets, UI, retratos | Coherencia visual completa | **Parcial**: tema, icono, VFX y animación procedural; 33 placeholders siguen activos |
| **8. Audio y presentación** | Identidad sonora y juice | Música, SFX, partículas, cámara | Audio integrado | **Implementado (procedural)**; mezcla final pendiente |
| **9. UI y accesibilidad** | Interfaz completa y opciones | Menús, settings, remapeo, subtítulos, accesibilidad | UI completa y usable | **Implementado (base)**; tema pixel final pendiente |
| **10. QA y optimización** | Estabilizar y balancear | Tests, playtests, rendimiento, accesibilidad, guardado | Release candidate estable | **Completada (automatizada)**; QA humano pendiente |
| **11. Release** | Publicar | Builds, exportación, créditos, documentación | Lanzamiento | **Release candidate 0.9.0**; build verificada en headless |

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

Fase 6: narrativa y contenido. Ampliar NPCs, diálogos, misiones, flags de mundo y finales alternativos.

