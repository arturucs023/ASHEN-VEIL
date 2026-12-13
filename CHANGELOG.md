# Changelog

Todos los cambios relevantes de ASHEN VEIL se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa versionado semántico cuando existan builds publicables.

## [Unreleased]

### Pipeline SVG → PNG y animación frame-by-frame

- Todo el arte pasa a generarse como SVG y a rasterizarse con Godot (`SvgArt`), con paleta fija, `crispEdges` y threshold de alpha; se abandonan los modelos de generación de imágenes.
- Generadores SVG para entorno (8 regiones, props, portal, menú), arena gótica del Sepulturero, Veedor, Peregrino, Cuervo y Sepulturero con rigs paramétricos de poses distintas.
- Frames de ataque ligero y pesado del Veedor (5 + 5), slam y barrido del Sepulturero, y hoguera/recuperación del Cuervo.
- `AnimClipLibrary` como fuente única de clips; eventos `hitbox_on` / `hitbox_off` alineados con la frame data de `AttackData`.
- `CharacterAnimator.play_state()` con bloqueo de hurt/stagger/death; integrado en `Player` y `EnemyBase` sobre `AnimatedSprite2D`.
- FSM → clip mapping en tiempo real; la física y las hitboxes siguen siendo deterministas y gobernadas por el FSM.
- Animation Lab ampliado con Peregrino y Cuervo, eventos por frame y guías dinámicas de pivote, alineación, hurtbox y hitbox.
- 5 tests unitarios nuevos: clips requeridos, ausencia de frames duplicados consecutivos, eventos de hitbox, distinción slam/barrido y bloqueo de reacciones. Suite: **46/46**.

### Iteración de feedback

- Salto aumentado y geometría de plataformas corregida; nuevo test de alcanzabilidad de salas.
- Test de altura de salto en integración.
- Animación procedural de enemigos: bob, squash, anticipación, lunge y stagger.
- Animación corporal del jugador y arma visible (espada / lanza) con swing.
- Slash visible en ataques de enemigos.
- Menú principal con campana de fondo, partículas de ceniza y pulso del título.
- Tema global de UI y icono del juego en pixel art.
- Portal de región rediseñado con arco y brillo pulsante.
- Cooldown de interacción para evitar que el diálogo se reabra al cerrarse.
- Colisión jugador-enemigo y test de colisiones con suelo y pared.
- Audio procedural sustituido por SFX CC0 de Kenney y música CC0 de 3D Valley/OpenGameArt.
- Créditos de audio en `assets/audio/CREDITS.md`.
- Fondos, tiles, niebla y partículas ambientales únicos por región.
- Midground, props decorativos y frames alternativos de personajes.
- UI de ajustes compacta separada en Ajustes y Controles, con test de layout.
- Nuevo menú principal cinematográfico con fondo de ruinas, campana dorada, tipografía serif y disposición de la referencia.
- Sprite del Veedor basado en el diseño proporcionado por el usuario (frame estático).
- Tres temas musicales proporcionados por el usuario para menú, exploración y jefes; convertidos de Opus a Vorbis para Godot.
- Sistema de animación por frames: `AnimationClip`, `AnimationSet`, `CharacterAnimator` y eventos.
- Animation Lab con reproducción, pausa, step de frames, velocidad, pivote y hitbox de referencia.
- Arte del Sepulturero proporcionado por el usuario integrado como frame estático del jefe.
- Arena de jefe con el arte proporcionado y sin plataformas flotantes.
- Luz de antorcha en el jugador.
- Chispas de impacto y números de daño.

## [0.9.0] - 2026-12-13

### Añadido

- Generador procedural de SFX, ambientes y música de jefe.
- AudioManager con buses, pool de SFX, variación de pitch y música de jefe.
- SFX integrados en combate, mundo, pickups, checkpoint y muerte.
- Camera shake en impactos y defensa.
- SettingsManager persistente.
- Panel de ajustes reutilizable en pausa y menú principal.
- Volúmenes por bus, pantalla completa y opciones de accesibilidad.
- Remapeo de controles para 11 acciones.
- Texto grande en diálogos y toggles de sacudida/destellos.
- Tests de serialización de remapes.
- Tema global de UI de fantasía oscura.
- Icono del juego en pixel art.
- Export preset de Windows y release candidate 0.9.0 verificada.

### Corregido

- Preloads de audio antes de la importación inicial de WAV.
- Captura inmediata del input al remapear.
- Eliminación del binding del otro dispositivo al remapear.
- Máscara de Ceniza restaurada en la región incorrecta.
- Id de sala duplicado entre hub y Marchitas.

## [0.7.0] - 2026-12-13

### Añadido

- Sistema de misiones con etapas persistidas.
- Diario de misiones en el menú de pausa.
- Cuatro NPCs con diálogos y misiones.
- Tres misiones narrativas.
- Inscripciones de lore por región.
- Altar final y elección de dos finales.
- UI de finales con texto y retorno al menú.
- Persistencia de misiones y finales.

### Corregido

- Flujo de comprobación de objetos de misión.
- Apertura del menú de pausa durante un diálogo.

## [0.6.0] - 2026-12-13

### Añadido

- Mundo multi-región con hub y las siete regiones del GDD.
- 46 salas distribuidas en 8 regiones.
- Registro central de regiones, escenas y puntos de entrada.
- Puertas de viaje entre regiones con persistencia.
- Persistencia de la región actual en el guardado.
- Cuatro jefes regionales adicionales.
- Tintes de paleta por región.
- Mapa y menú de pausa adaptados a la región activa.
- Tests estructurales de todas las regiones y sus grafos.

### Corregido

- Spawn inválido en la Fortaleza.
- Acoplamiento del mundo a un único nivel.
- Carga de la región incorrecta desde el menú Continuar.

## [0.5.0] - 2026-12-13

### Añadido

- Enemigo a distancia Coro Mudo con proyectiles.
- Sistema de proyectiles con colisión contra mundo y jugador.
- Tres jefes data-driven: Sepulturero, Abadesa del Velo y Primer Veedor.
- Soporte de tres ataques y tres fases por jefe.
- Barra de jefe basada en el jefe vivo más cercano.
- Mensajes de victoria por jefe.

### Corregido

- Línea de vista de enemigos apuntando al suelo.
- Configuración de proyectil acoplada al enemigo en lugar del ataque.
- Ambigüedad del HUD con varios jefes en escena.

## [0.4.0] - 2026-12-13

### Añadido

- Atributos RPG de seis estadísticas y estadísticas derivadas.
- Subida de nivel gastando Nombres.
- Escalado de armas por atributos.
- Inventario persistente con consumibles y materiales.
- Refuerzo de armas con Fragmentos de Nombre.
- Peso de equipamiento con efecto en la esquiva.
- Menú de pausa con Inventario, Equipo, Atributos, Mapa y Sistema.
- Vista esquemática del mapa de salas.
- HUD ampliado con Cera, nivel y sala actual.
- Persistencia de atributos, inventario, niveles de arma y salas visitadas.

### Corregido

- Conflicto entre el campo `material` y la propiedad nativa de Area2D.
- Inferencia de tipos en tests de progresión.

## [0.3.0] - 2026-12-13

### Añadido

- Vertical slice “El Umbral de la Campana Hueca” con 15 salas interconectadas.
- Ensamblado de nivel por datos: plantillas de sala, layout y conexiones explícitas.
- Dos enemigos normales: Peregrino sin Nombre y Cuervo de Ceniza.
- Miniboss Sepulturero de Nombres con dos ataques y fase 2.
- Campana de Descanso, atajo de una dirección y Máscara de Ceniza.
- NPC Cartógrafo Ciego con diálogo.
- Arma Badajo de la Campana y armadura Manto de Ceniza Reforzado.
- HUD, menú principal, pantalla de muerte y barra de jefe.
- GameState global y guardado/carga persistente con checksum y backup.
- Tests estructurales del mundo y test de integración del slice completo.

### Corregido

- Conflicto de nombre `is_connected` en LevelLayout.
- Runner de tests ante scripts inválidos.
- Backup de guardado con rutas virtuales.
- Spawn de enemigo dentro de un pilar.
- Persistencia indebida de `last_loaded_player` al empezar partida nueva.

## [0.2.0] - 2026-12-13

### Añadido

- Player Controller con máquina de estados, movimiento, salto, caída, aterrizaje y esquiva con i-frames.
- Input buffering, coyote time y jump buffering.
- Sistema de combate basado en `AttackData` y frame data.
- Hitboxes, hurtboxes, daño, poise, knockback, hitstop y stagger.
- Resistencia con gasto, regeneración retardada y guard break.
- Bloqueo, parry y contraataque básico.
- Dummy de entrenamiento pasivo y dummy agresivo con telegráficos.
- Combat Lab con HUD de debug, overlay de hitboxes, slow motion y reset.
- Arte placeholder original generado de forma reproducible y registrado.
- Tests unitarios del núcleo de combate.
- Tests de integración de ataque, bloqueo y parry.

### Corregido

- Acoplamiento a autoload en scripts de gameplay, resuelto mediante `GameServices`.
- Fugas de objetos en tests unitarios.
- Solapamiento de hitbox al encadenar combos.

## [0.1.0] - 2026-12-13

### Añadido

- Proyecto Godot 4.x inicializado con resolución interna 640×360 y escalado entero.
- Configuración pixel-perfect: filtro nearest, snap 2D y renderer GL Compatibility.
- Input map inicial para Xbox y teclado/ratón.
- Escena bootstrap vacía en `scenes/bootstrap/main.tscn`.
- Estructura modular de directorios para assets, recursos, escenas, scripts, tests y herramientas.
- Harness de tests propio en GDScript con descubrimiento de tests unitarios.
- Tests de configuración del proyecto, escena principal, input map y estructura.
- Documentación fundacional: README, GDD, diseño técnico, dirección artística, roadmap, changelog y convenciones.
- Repositorio Git inicializado en la rama `main` con `.gitignore`, `.gitattributes` y `.editorconfig`.
- Utilidad de desarrollo `tools/configure_input_map.gd` para regenerar el input map.
- Política de placeholders y estándar de calidad artística.

### Cambiado

- Nada; primera versión del repositorio.

### Corregido

- Nada; primera versión del repositorio.

### Eliminado

- Nada; primera versión del repositorio.

### Seguridad

- No se han descargado assets de procedencia desconocida.
