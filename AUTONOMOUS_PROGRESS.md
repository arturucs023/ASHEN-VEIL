# AUTONOMOUS PROGRESS

**Última actualización:** 2026-12-13
**Rama de desarrollo:** `feat/autonomous-development`
**Estado general:** release candidate 0.9.0 exportada y verificada; arte definitivo, mezcla de audio y playtest humano pendientes.

## Fases

| Fase | Estado | Nota |
|---|---|---|
| 0. Preproducción | Completada | Proyecto, docs, tests, Git |
| 1. Núcleo jugable | Completada (automatizada) | Movimiento, combate, Combat Lab |
| 2. Vertical slice | Completada (automatizada) | 15 salas, enemigos, jefe, checkpoint, HUD, menú, guardado |
| 3. Sistemas RPG | Completada (automatizada) | Atributos, nivel, inventario, equipo, consumibles, materiales, mapa |
| 4. IA y jefes | Completada (automatizada) | FSM, enemigo a distancia, 7 jefes data-driven |
| 5. Mundo y exploración | Estructura completa | Hub + 7 regiones, 46 salas, puertas de región |
| 6. Narrativa y contenido | Base completada | NPCs, misiones, diario, inscripciones, dos finales |
| 7. Arte definitivo | Pendiente / parcial | Assets procedurales placeholder; 33 placeholders registrados |
| 8. Audio y presentación | Base completada | SFX, ambientes, música de jefe, camera shake, partículas |
| 9. UI y accesibilidad | Base completada | Tema, ajustes, volúmenes, remapeo, accesibilidad |
| 10. QA y optimización | Completada (automatizada) | 36 unitarios, 10 integración, 3 combate, 8 regiones OK |
| 11. Release | Release candidate | `build/windows/AshenVeil.exe` 0.9.0 verificada en headless |

## Última verificación conocida

- Tests unitarios: **37/37 PASS**.
- Integración del slice: **10/10 PASS**.
- Combate aislado: **5/5 PASS** (incluye salto y colisiones).
- Arranque de las 8 regiones: **8/8 exit 0**.
- QA audit: **PASS** (168 recursos, 37 placeholders, mapas ~1–11 ms, nivel ~32 ms).
- Binario exportado `AshenVeil.exe --headless --quit-after 10`: **ejecuta** (con warning de recursos al salir).

## Última iteración de feedback

- Salto aumentado y plataformas reposicionadas; test geométrico de alcanzabilidad.
- Animación procedural de enemigos y del cuerpo del jugador.
- Arma visible del jugador (espada / lanza) y slash en ataques enemigos.
- Portal de región rediseñado.
- Cooldown de diálogo para evitar reapertura inmediata.
- Colisión jugador-enemigo y test de colisiones.
- Audio CC0 de Kenney y 3D Valley/OpenGameArt; créditos en `assets/audio/CREDITS.md`.
- Fondos, tiles, niebla y partículas únicos por región.
- Luz de antorcha en el jugador.
- Portal de región y armas visibles.

## Cómo reanudar

```powershell
tools/run_tests.ps1 -Godot <ruta-a-godot>
godot --headless --path . --export-release "Windows Desktop" build/windows/AshenVeil.exe
```

## Bloqueos restantes para 1.0

1. Sustituir los 33 placeholders por arte definitivo y animaciones frame-by-frame.
2. Playtest humano completo con teclado y mando.
3. Mezcla de audio escuchada y masterizada.
4. Perfilado gráfico con ventana.
5. Resolver el warning de recursos al salir.
6. Firma de código e instalador.

