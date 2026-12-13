# PHASE ANIMATION REPORT — ASHEN VEIL

**Fase:** Pipeline SVG → PNG + animación real frame-by-frame integrada en gameplay
**Estado:** Implementado y verificado por tests; pendiente de revisión visual humana
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. cambio de enfoque de arte

Se abandonó el uso de modelos de generación de imágenes. Todo el arte del juego se
escribe ahora como **SVG fuente** y se rasteriza con Godot (`Image.load_svg_from_string`),
se ajusta a una paleta fija y se guarda como **PNG de runtime**.

- `tools/svg_art.gd`: primitivas SVG (rect, path, polígonos, líneas), documentos con
  `shape-rendering="crispEdges"`, rasterizado, snap de paleta y threshold de alpha.
- `tools/generate_svg_environment.gd`: 8 regiones × fondo / midground / tile, props,
  portal, campana, tablilla y fondo de menú.
- `tools/generate_svg_arena.gd`: salón gótico del arena del Sepulturero (arcos, columnas,
  rejas, antorchas y suelo de piedra), basado en la referencia del usuario.
- `tools/generate_svg_characters.gd`: rig paramétrico del Veedor con 16 poses de
  idle, run, salto, caída, aterrizaje, dodge, bloqueo, parry, **5 + 5 frames de ataque
  ligero/pesado**, hurt y muerte.
- `tools/generate_svg_enemies.gd`: rigs del Peregrino (12 poses), Cuervo (7 poses) y
  Sepulturero (15 poses: idle, walk, slam, barrido, hurt, stagger, fase y muerte).

Cada frame es una postura distinta del rig (miembros, arma, capa y cabeza recolocados),
no una imagen estática repetida ni un sprite estirado.

## 2. Implementado y verificado

### Sistema de animación
- `AnimationClip` / `AnimationSet` / `CharacterAnimator` sobre `AnimatedSprite2D` y `SpriteFrames`.
- `AnimClipLibrary` (`scripts/animations/anim_clip_library.gd`) es la fuente única de
  clips de jugador, peregrino, cuervo y sepulturero, con eventos por frame alineados a
  las ventanas de `AttackData` (`hitbox_on` / `hitbox_off`).
- `CharacterAnimator.play_state()` permite que locomotion se reemplace libremente pero
  bloquea hurt / stagger / death (prioridad ≥ 20) hasta que termina el clip.
- El FSM sigue siendo la autoridad determinista de física y hitboxes; la animación es
  la autoridad de frames y dispara feedback (pasos, windup) y guías de depuración.

### Integración en gameplay
- `Player` y `EnemyBase` usan `AnimatedSprite2D` + `CharacterAnimator`.
- Mapeo FSM → clip:
  - Jugador: idle, run, jump, fall, land, dodge, block, parry, hurt, death,
    light_attack y heavy_attack.
  - Enemigos: idle/walk, attack, hurt, stagger, death.
  - Sepulturero: idle, walk, attack_1 (slam), attack_2 (barrido), hurt, stagger,
    death y phase_transition al cambiar de fase.
- Los `EnemyData` apuntan a los frames SVG (textura base, alternativa y de ataque).

### Animation Lab
- `scenes/debug/animation_lab.tscn` permite seleccionar Veedor, Peregrino, Cuervo y
  Sepulturero; reproducir, pausar, avanzar/retroceder frame, cambiar velocidad.
- Muestra por frame: número, fps, flag PROVISIONAL, animaciones requeridas faltantes y
  el evento del frame (`hitbox_on`, `hitbox_off`, `footstep`, `windup`, `phase`).
- Guías de pivote, alignación, hurtbox y hitbox; la hitbox se resalta cuando el evento
  `hitbox_on` coincide con el frame mostrado.

### Verificación
| Prueba | Resultado |
|---|---|
| Suite unitaria (incluye 5 tests nuevos de biblioteca de clips) | **46/46 PASS** |
| Integración de combate | **5/5 PASS** |
| Integración del slice | **11/11 PASS** |
| QA audit (273 recursos, 8 mapas, nivel) | **PASS** |
| Importación headless del editor | **Sin errores** |

## 3. Implementado provisionalmente

- `stagger` del jugador y del Peregrino/Cuervo reutiliza el frame de `hurt` y está
  marcado `provisional = true`. Es funcional, pero no tiene dibujo propio.
- Los nombres de archivo conservan `__placeholder` por compatibilidad con el pipeline,
  aunque ahora son arte SVG real, no imágenes genéricas.
- Los jefes que reutilizan `npc_cartografo` con tint (Abadesa, Primer Veedor, etc.)
  mantienen ese frame base; sus clips provienen de la biblioteca del Peregrino.
- Las pistas musicales siguen pendientes de confirmación de licencia para distribución.

## 4. Pendiente de recursos / revisión

- Revisión visual humana de los frames en ventana y en contexto de combate.
- Ajuste artístico fino del Sepulturero (el rig actual es legible a 1× pero más simple
  que el conceptual detallado de referencia).
- Sustituir los frames compartidos de `stagger` por poses propias.
- Verificar que la duración percibida de los clips de ataque coincide con la frame data
  en sensación de juego (los eventos ya están alineados estructuralmente).

## 5. No implementado

- Captura de animación desde arte externo (el usuario pidió explícitamente no usar
  modelos de generación de imágenes).
- Doblaje / audio por frame específico más allá de los SFX ya existentes.

## 6. Conclusión

El arte del juego se genera íntegramente desde SVG, se convierte a PNG y se usa en
runtime. Las animaciones del Veedor, el Peregrino, el Cuervo y el Sepulturero son
frame-by-frame reales, están integradas en el combate y se pueden inspeccionar en el
Animation Lab con eventos y hitboxes alineados. Lo que queda es pulido artístico y
validación visual humana, no implementación técnica.
