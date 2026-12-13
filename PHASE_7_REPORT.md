# PHASE 7 REPORT — ASHEN VEIL

**Fase:** 7 · Arte definitivo
**Estado:** Parcial. Se mejoró la presentación y la animación procedural, pero el arte definitivo no está completado.
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Trabajo realizado

### Mejoras de presentación
- Tema global de UI de fantasía oscura (`assets/ui/ashen_theme.tres`).
- Icono del juego en pixel art (`icon.png`).
- Menú principal mejorado:
  - Campana de fondo en silueta.
  - Partículas de ceniza.
  - Línea de Velo.
  - Cita ambiental.
  - Pulso lento del título y del icono.
- Chispas de impacto con partículas pixeladas.
- Números de daño flotantes.
- Animación procedural de enemigos:
  - Bob y squash al caminar/perseguir.
  - Anticipación con inclinación y compresión.
  - Lunge en frames activos.
  - Wobble en stagger.
  - Aleteo más rápido en enemigos voladores.

### Audio
- SFX regenerados con menos ruido agresivo y más cuerpo tonal.
- Reverb en buses de SFX, ambiente y música.
- Volúmenes por defecto reducidos.

### Correcciones de jugabilidad
- Salto aumentado de -305 a -330 de velocidad inicial.
- Pilares de 4 tiles reducidos a 3 y plataformas reposicionadas a alturas alcanzables.
- Test geométrico de alcanzabilidad de plataformas por sala.
- Test de altura real de salto en integración (≥ 56 px).

## 2. Archivos principales

- `tools/generate_placeholder_art.gd`
- `tools/build_theme.gd`
- `tools/generate_audio.py`
- `assets/ui/ashen_theme.tres`
- `icon.png`
- `scenes/ui/main_menu.tscn`
- `scripts/ui/main_menu.gd`
- `scripts/enemies/enemy_base.gd`
- `scripts/vfx/combat_feedback.gd`
- `scripts/vfx/damage_number.gd`
- `scripts/vfx/hit_spark.gd`
- `scenes/vfx/hit_spark.tscn`
- `scripts/core/audio_manager.gd`
- `scripts/player/player.gd`
- `scripts/world/room_library.gd`

## 3. Pruebas ejecutadas

| Prueba | Resultado |
|---|---|
| Suite unitaria | **37/37 PASS** |
| Integración de combate (incluye altura de salto) | **4/4 PASS** |
| Integración del slice | **10/10 PASS** |
| Arranque de las 8 regiones | **8/8 exit 0** |
| Arranque del menú principal | Sin errores |
| QA audit | **PASS** |

## 4. Limitaciones

- **33 placeholders siguen activos.** No se han sustituido por sprites, tilesets, retratos o animaciones definitivas.
- No hay animaciones frame-by-frame definitivas; la mejora es procedural sobre placeholders.
- No se ha validado visualmente el resultado con un playtest humano.
- No hay arte único por región: las regiones comparten tileset y cambian por tinte.
- La tipografía sigue siendo la fuente por defecto, no una bitmap font original.
- La música y los SFX son procedurales, no una banda sonora final.

## 5. Conclusión

La presentación es mejor que en la Fase 2 y el problema de saltos imposibles se corrigió con tests. Sin embargo, **la Fase 7 no puede declararse terminada**: el arte definitivo y las animaciones finales siguen pendientes.

## 6. Segunda iteración: identidad visual por región

Se añadió una capa de dirección artística por región:
- Tile propio por región con paleta y patrón diferenciados (hueso, raíces, metal, agua, oro).
- Fondo de 640×360 único por región con siluetas temáticas (campana, arcos, calaveras, árboles, torres, columnas sumergidas).
- Niebla de color por región.
- Partículas ambientales propias: ceniza, polvo, esporas, hojas, lluvia, burbujas y motas doradas.
- Luz de antorcha en el jugador con textura radial pixelada.
- Tinte y atmósfera diferenciados en las ocho regiones.
- Capa de midground por región para dar profundidad.
- Props decorativos por región (velas, estatuas, cadenas, estandartes, cristales, calaveras).
- Frames alternativos de idle del jugador y de enemigos (peregrino, cuervo).
- UI de ajustes dividida en Ajustes y Controles, con barras compactas y test de límites horizontales.

Limitación: siguen siendo assets procedurales placeholder. La identidad regional está implementada, pero no es arte final.

