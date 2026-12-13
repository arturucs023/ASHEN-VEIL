# ASHEN VEIL — ART DIRECTION

**Versión:** 0.1
**Estado:** Guía fundacional de Fase 0
**Fecha:** 2026-12-13

---

## 1. Visión

ASHEN VEIL debe sentirse como un manuscrito iluminado que se está deshaciendo: arquitectura gótica opresiva, figuras de silueta legible, ceniza suspendida en el aire y una paleta desaturada que reserva el color saturado para lo sagrado, lo peligroso o lo vivo.

La referencia principal es el pixel art moderno de fantasía oscura, con la densidad de detalle y la atmósfera de Blasphemous como norte estético. No se copia ningún elemento protegido: composiciones, personajes, criaturas, escenarios, iconografía y animaciones deben ser originales.

## 2. Reglas duras

- **Todo el arte del juego es pixel art nativo.**
- **No se usan modelos 3D.**
- **No se usan gráficos vectoriales.**
- **No se usan sprites genéricos.**
- **No se mezclan estilos artísticos incompatibles.**
- **No se aplican filtros para simular pixel art sobre gráficos que no lo sean.**
- **No se usa anti-aliasing, motion blur ni interpolación de píxeles.**
- Ningún asset entra al juego sin revisión de coherencia con esta guía.

## 3. Lienzo técnico

| Parámetro | Valor |
|---|---|
| Resolución interna | 640×360 (16:9) |
| Escalado | Entero: 2×, 3×, 4×, 6× |
| Grid de entorno | 16×16 px |
| Módulos de arquitectura | 16, 32, 48 px |
| Protagonista | 56–64 px de alto |
| Enemigos básicos | 32–72 px |
| Élites / mini jefes | 80–120 px |
| Jefes | 160–320 px |
| Filtro | Nearest |
| Frame rate de animación | 12 fps base; 8–10 fps para pesos pesados |

Un píxel de arte debe corresponder a un bloque entero de píxeles en pantalla. La cámara y los sprites se alinean a la grid.

## 4. Paleta

### 4.1 Paleta maestra

| Nombre | Hex | Uso |
|---|---|---|
| Ash Black | `#141317` | Fondos profundos, contornos |
| Iron | `#3F444B` | Armaduras, piedra, metal |
| Bone | `#D8CFC0` | Hueso, luz, texto |
| Rust | `#8A4B32` | Óxido, sangre seca, tierra |
| Dried Blood | `#6E2B2B` | Daño, jefes, peligro |
| Old Gold | `#B08A4A` | Sagrado, campanas, reliquias |
| Moss | `#4D5A3A` | Catacumbas, bosque |
| Drowned Teal | `#2F4F4F` | Reino Sumergido |
| Veil Violet | `#4A3A58` | Catedral, magia arcana |
| Ember | `#D07A3A` | Brasas, fuego, interacción |

### 4.2 Subpaletas por región

- **Tierras Marchitas:** ocres, óxido, gris ceniza, blanco sucio.
- **Catedral del Silencio:** piedra fría, violetas de vitral, oro apagado.
- **Catacumbas del Olvido:** marfil, musgo, marrón profundo, negro.
- **Bosque de Cenizas:** verde muerto, carbón, ámbar, gris.
- **Fortaleza Desmoronada:** hierro, sangre seca, pizarra, estandartes descoloridos.
- **Reino Sumergido:** verde azulado, oro ahogado, negro, sal.
- **Santuario Final:** blanco ceniza, oro pálido, vacío.

Cada sprite debe limitarse a **8–16 colores + transparencia**. Cada escena, a 24–32 colores dominantes. Sin degradados suaves: usar dithering dibujado a mano.

## 5. Protagonista: El Veedor

### 5.1 Silueta

- Alto y delgado, con manto en capas.
- Velo largo y desgarrado que oculta el rostro.
- Hombrera izquierda de campana agrietada.
- Antebrazo derecho con cadenas.
- Campana pequeña en la cintura.

La silueta debe ser reconocible en negro puro a 1×.

### 5.2 Proporciones

- Cabeza + velo: 18–22 px.
- Torso: 20–24 px.
- Piernas: 18–22 px.
- Altura total: 56–64 px.
- Anchura máxima: 28–34 px con manto.

### 5.3 Expresividad

Sin rostro visible, la emoción se transmite por:

- Inclinación de cabeza y torso.
- Movimiento del velo.
- Tensión de las manos.
- Peso de la postura.
- Pausas y respiración en idle.

## 6. Diseño de personajes y criaturas

- Silueta primero: cada enemigo debe ser identificable en 1–2 segundos.
- Contraste de valor: figura oscura contra fondo medio, o figura clara contra fondo oscuro.
- Detalles narrativos: heridas, símbolos, objetos incrustados, ropa desgarrada.
- Criaturas grotescas pero legibles: exagerar una característica dominante.
- Sin diseños genéricos de esqueleto, zombi o caballero sin identidad propia.

## 7. Entornos

### 7.1 Principios

- Verticalidad gótica: arcos, pilares, escaleras, campanarios.
- Capas de parallax: fondo, midground jugable, foreground de encuadre.
- Plataformas legibles por contraste y silueta, no por líneas de debug.
- Espacio negativo para respirar y para leer el combate.
- Landmarks visuales para orientación.

### 7.2 Regiones

| Región | Motivos visuales | Atmósfera |
|---|---|---|
| Tierras Marchitas | Capillas rotas, cruces, campos de ceniza | Viento, sol pálido, abandono |
| Catedral del Silencio | Vitrales, campanas, nervaduras góticas | Penumbra, incienso, eco |
| Catacumbas del Olvido | Nichos, huesos, raíces, faroles | Humedad, oscuridad, opresión |
| Bosque de Cenizas | Árboles petrificados, hongos, niebla | Podredumbre, quietud, falsa vida |
| Fortaleza Desmoronada | Murallas, estandartes, ballestas | Lluvia, hierro, asedio |
| Reino Sumergido | Palacio ahogado, columnas, algas | Silencio acuático, melancolía |
| Santuario Final | Campana hueca, vacío, ceniza blanca | Revelación, finalidad |

## 8. Iluminación y atmósfera

- `Light2D` con bordes duros y radios limitados.
- Shaders de desplazamiento de paleta, no de interpolación suave.
- Niebla en capas de textura pixelada.
- Brasas, polvo y ceniza como partículas de 1–4 px.
- Sombras profundas; la luz guía la mirada y marca zonas seguras o peligrosas.
- Sin bloom blando ni motion blur.

## 9. VFX

- Partículas pixeladas alineadas a la grid.
- Impactos: flash de 2–3 frames, chispas, polvo, sangre seca, fragmentos.
- Humo y niebla: sprites de 8–32 px con dithering.
- Ataques mágicos: formas legibles, no ruido.
- Cada VFX debe tener variante de color por región cuando corresponda.

## 10. Animación

### 10.1 Principios

- Anticipación → impacto → recuperación.
- Poses clave claras; frames de breakdown mínimos.
- Peso: los ataques pesados tienen más anticipación y recovery.
- Secundarios: velo, manto, cadenas, polvo.
- Loop limpio en idle, caminar y correr.

### 10.2 Fps y duración

- Base: 12 fps.
- Enemigos pesados: 8–10 fps.
- Jefes: 10–15 fps según ataque.
- Ataques rápidos: 3–6 frames de anticipación.
- Ataques pesados: 6–12 frames de anticipación.

La animación debe coincidir con el frame data de combate.

## 11. UI

- Tipografía bitmap, tamaños enteros (8/10/12/16 px).
- Marcos de hierro, pergamino oscuro, sellos de cera, motivos de campana.
- Iconos de 16×16 o 24×24.
- Sin gradientes modernos, sin glassmorphism, sin flat design.
- Legibilidad ante todo: contraste alto y jerarquía clara.

## 12. Pipeline de producción

```text
Concepto → Boceto → Pixel rough → Limpieza a 1× → Paleta → Animación
→ Integración en Godot → Revisión en juego → Aprobación
```

- Formato fuente: `.aseprite` (o `.kra` si aplica).
- Exportación: PNG con atlas cuando corresponda.
- Nombres de archivo descriptivos y consistentes.
- Cada asset debe poder rastrearse hasta su fuente y autoría.
- No se descargan assets de procedencia desconocida.

## 13. Estándar de calidad y política de placeholders

### 13.1 Regla principal

**Un placeholder nunca se considera arte final.** Todo asset provisional debe estar marcado, registrado y tener una tarea de reemplazo. Si un placeholder llega a una build jugable, debe ser visualmente obvio o estar documentado en el manifiesto.

### 13.2 Identificación

- Sufijo obligatorio: `__placeholder`.
- Registro en [assets/art/PLACEHOLDERS.md](assets/art/PLACEHOLDERS.md).
- Prohibido usar placeholders en capturas oficiales o material de marketing sin etiqueta.

### 13.3 Criterios de aprobación de arte final

Un asset se considera terminado solo si:

1. Respeta la resolución y la grid.
2. Usa la paleta aprobada (o una variante documentada).
3. Tiene silueta legible a 1×.
4. No tiene anti-aliasing ni píxeles fuera de grid.
5. Tiene animación completa y loop limpio si aplica.
6. Está integrado en Godot y revisado en contexto.
7. Coincide con el frame data si es una animación de combate.
8. Pasó revisión de dirección artística.

## 14. Convenciones de nombres de assets

```text
chr_player_idle_01.png
chr_enemy_husk_walk_01.png
chr_boss_abbess_phase2_attack_01.png
env_cathedral_tileset.png
env_cathedral_prop_bell_01.png
ui_hud_health_frame.png
vfx_hit_blood_01.png
```

Prefijos: `chr_`, `env_`, `ui_`, `vfx_`, `fx_`, `item_`.

## 15. Referencias y originalidad

Las referencias sirven para estudiar tono, composición y sensación. No se copian personajes, escenarios, enemigos, animaciones, música, interfaces ni otros elementos protegidos. La identidad de ASHEN VEIL debe poder reconocerse sin depender de una referencia concreta.
