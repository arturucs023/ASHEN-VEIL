# PHASE ANIMATION REPORT — ASHEN VEIL

**Fase:** Sistema profesional de animaciones 2D
**Estado:** Framework implementado y verificado; frames definitivos de jugador y jefe pendientes
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Auditoría inicial

### Jugador
- Nodo visual: `Sprite2D`.
- Implementación previa: intercambio manual de texturas en `player.gd` y transformaciones procedurales (bob, squash, lean, lunge).
- Recursos existentes: set placeholder del Veedor con 2 idle, 4 run, jump, fall, land, dodge, block, parry, hurt y 2 death.
- Diseño proporcionado por el usuario: `veedor_hero__static.png`, **un único frame estático** extraído de la hoja de conceptos.
- Conclusión: hay frames reales del placeholder, pero **no hay un set completo de frames del diseño proporcionado**.

### Jefe Sepulturero
- Nodo visual: `Sprite2D` dentro de `EnemyBase`.
- Implementación previa: una imagen placeholder y transformaciones procedurales; ataques definidos por frame data.
- Diseño proporcionado por el usuario: `sepulturero_hero__static.png`, **un único frame estático**.
- Conclusión: no existen frames de walk, attack, hurt, stagger, death o phase transition del diseño proporcionado.

### Arquitectura de combate
- `EnemyBase` y `Player` usan máquinas de estados y frame data propio.
- Las hitboxes se activan por frames de ataque, no por eventos de animación.
- No existía un componente de animación por frames basado en `SpriteFrames`.

## 2. Implementado y verificado

### Sistema de animación
- `AnimationClip`: id, frames, fps, loop, prioridad, flag provisional y eventos por frame.
- `AnimationSet`: colección de clips con búsqueda y detección de animaciones faltantes.
- `CharacterAnimator`:
  - Construye `SpriteFrames` y los aplica a `AnimatedSprite2D`.
  - Prioridades para que hurt/death no sean interrumpidos.
  - Señales de inicio, fin, frame, evento y animación faltante.
  - Velocidad adjustable, pausa, avance y retroceso de frame.
  - No duplica frames para fingir animaciones.
- Tests unitarios del núcleo de animación: clips, eventos, sets, prioridad, fuerza y clips faltantes.

### Animation Lab
- Escena `scenes/debug/animation_lab.tscn`.
- Selector de personaje: Veedor y Sepulturero.
- Selector de animación disponible.
- Play, pausa, frame anterior y frame siguiente.
- Control de velocidad.
- Marcador de pivote y hitbox de referencia.
- Visualización del estado: frame actual, total, fps y aviso PROVISIONAL.
- Lista de animaciones requeridas que faltan.

### Integración de arte
- El jefe Sepulturero usa ahora el arte proporcionado por el usuario como frame de idle.
- El Veedor conserva el diseño proporcionado como frame estático.
- Los créditos e inventario de assets están documentados.

## 3. Implementado provisionalmente

- Movimiento visual del jugador mediante transformaciones y un único frame del diseño proporcionado.
- Movimiento y ataques del jefe mediante transformaciones procedurales sobre un frame estático.
- Clips del Veedor en el Animation Lab construidos con el set placeholder antiguo.
- Todas las animaciones están marcadas como `provisional = true` cuando no tienen un set definitivo.

## 4. Pendiente de recursos gráficos

### Jugador (diseño proporcionado)
- idle (mínimo 2–4 frames).
- walk.
- run (6–8 frames).
- jump, fall, land.
- dodge.
- light attack (3–5 frames).
- heavy attack (4–6 frames).
- block, parry.
- hurt, stagger, death.

### Sepulturero (diseño proporcionado)
- idle.
- walk.
- attack 1.
- attack 2.
- heavy attack.
- hurt.
- stagger.
- death.
- phase transition.

Formato recomendado: PNG por frame, fondo transparente, misma escala, mismo pivote en los pies, alineación estricta a la grid, paleta consistente.

## 5. No implementado

- Integración completa del `CharacterAnimator` en el gameplay del jugador y del jefe.
- Sincronización de eventos de animación con hitboxes en tiempo real (el combate sigue usando frame data propio).
- Animaciones definitivas frame-by-frame de los diseños proporcionados.
- Verificación visual humana de las animaciones.

## 6. Pruebas

| Prueba | Resultado |
|---|---|
| Suite unitaria | **41/41 PASS** |
| Integración de combate | **5/5 PASS** |
| Integración del slice | **10/10 PASS** |
| Animation Lab arranca en headless | **Sin errores** |

## 7. Conclusión

El sistema técnico de animación está implementado y probado, y el Animation Lab permite inspeccionar clips reales. No se declara terminada ninguna animación de los diseños proporcionados: solo existe un frame estático de cada uno. Para completarlas se necesitan los frames listados en la sección 4.
