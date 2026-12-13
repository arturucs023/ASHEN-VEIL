# PHASE 11 REPORT — ASHEN VEIL

**Fase:** 11 · Release
**Estado:** Release candidate exportado y verificado; no es una versión 1.0 final
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable
**Versión:** 0.9.0

---

## 1. Entregables

### Build de Windows
- Preset: **Windows Desktop**.
- Arquitectura: **x86_64**.
- Ejecutable: `build/windows/AshenVeil.exe` (**104.416.256 bytes**).
- Paquete de datos: `build/windows/AshenVeil.pck` (**1.383.376 bytes**; cambia con cada exportación).
- Plantillas de exportación oficiales de Godot 4.8 instaladas.

### Configuración de release
- `export_presets.cfg` versionado.
- Icono del juego generado en pixel art (`icon.png`).
- Nombre de producto, compañía, versión y descripción configurados.
- `project.godot` con versión `0.9.0` e icono.
- Tema global de UI oscuro.
- README con instrucciones de ejecución.

## 2. Verificación

| Prueba | Comando | Resultado |
|---|---|---|
| Exportación | `godot --headless --path . --export-release "Windows Desktop" build/windows/AshenVeil.exe` | Build generado |
| Arranque del binario exportado | `AshenVeil.exe --headless --quit-after 5` | **exit 0**, sin errores de script |
| Suite unitaria | `godot --headless --path . --script res://tests/test_runner.gd` | **36/36 PASS** |
| Integración del slice | `godot --headless --path . res://tests/integration/level_flow.tscn` | **10/10 PASS** |
| Arranque de las 8 regiones | loop headless por escena | **8/8 exit 0** |
| QA audit | `godot --headless --path . --script res://tests/integration/qa_audit.gd` | **PASS** |

El binario exportado arranca y ejecuta el menú principal en modo headless. No se ha podido interactuar con la ventana ni probar el juego completo de forma manual en esta sesión.

## 3. Contenido de la release candidate

- Campana de inicio.
- Hub y siete regiones navegables.
- 46 salas.
- Combate Soulslike con stamina, bloqueo, parry, hitstop y esquiva.
- Enemigos terrestres, voladores y a distancia.
- Siete jefes con fases.
- Progresión de atributos, inventario, equipo, consumibles y materiales.
- Checkpoint, muerte, recuperación de Nombres y guardado persistente.
- NPCs, misiones, diario, inscripciones y dos finales.
- HUD, menú principal, pausa, ajustes, accesibilidad y remapeo.
- Audio procedural: SFX, ambientes por región y música de jefe.

## 4. Limitaciones de la release

- **El arte definitivo no está terminado:** quedan 33 placeholders identificados.
- No hay playtest humano ni validación con mando físico.
- La mezcla de audio no está escuchada ni masterizada.
- El rendimiento gráfico no se ha medido con ventana.
- Persiste el warning de recursos al cerrar.
- El build no está firmado digitalmente.
- No hay instalador; se distribuye como ejecutable + PCK.
- El juego no alcanza el criterio de terminación 1.0 por las limitaciones artísticas y de playtest.

## 5. Cómo ejecutar

```powershell
build/windows/AshenVeil.exe
```

## 6. Estado por categoría

| Categoría | Estado |
|---|---|
| Export preset | **Verificado** |
| Build de Windows | **Generado** |
| Arranque del binario | **Verificado en headless** |
| Instalador | **Pendiente** |
| Firma de código | **Pendiente** |
| Playtest manual | **Pendiente** |
| Arte definitivo | **Pendiente** |
| Mezcla final de audio | **Pendiente** |
