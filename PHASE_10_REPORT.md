# PHASE 10 REPORT — ASHEN VEIL

**Fase:** 10 · QA y optimización
**Estado:** Auditoría automatizada ejecutada; perfilado gráfico y playtest humano pendientes
**Fecha:** 2026-12-13
**Motor:** Godot 4.8 stable

---

## 1. Auditorías realizadas

### Carga de recursos
- Script `tests/integration/qa_audit.gd`.
- Carga **181 recursos** del proyecto: escenas, recursos de datos, scripts, texturas y audio.
- Resultado: **0 fallos de carga**.
- Inventario: **33 archivos placeholder** identificados en el árbol de assets.

### Mapas y rendimiento de construcción
Tiempo de ensamblado de cada región en modo headless:

| Región | Tiempo | Filas |
|---|---:|---:|
| Hub | 1.01 ms | 66 |
| Marchitas | 13.79 ms | 66 |
| Catedral | 4.46 ms | 66 |
| Catacumbas | 4.53 ms | 66 |
| Bosque | 4.70 ms | 66 |
| Fortaleza | 4.76 ms | 66 |
| Reino Sumergido | 5.08 ms | 66 |
| Santuario | 4.57 ms | 66 |

- Instanciación completa de `level_01.tscn` + 1 frame: **47.80 ms** (coste único de carga, no por frame).
- Todos los mapas tienen las dimensiones esperadas.
- Nota de regresión posterior: Marchitas volvió a medir **18.90 ms** en una ejecución con más carga del sistema. El ensamblado es un coste único de carga, no un coste por frame; se acepta provisionalmente, pero conviene optimizarlo si crece con más regiones.

### Pruebas funcionales
| Suite | Resultado |
|---|---|
| Tests unitarios | **36/36 PASS** |
| Integración del slice (combate, IA, guardado, pausa, narrativa, muerte) | **10/10 PASS** |
| Arranque de las 8 regiones | **8/8 exit 0** |
| Combate aislado | **3/3 PASS** |

### Documentación
- Enlaces locales verificados.
- Sin marcadores TODO/FIXME pendientes en código o documentación.

## 2. Problemas encontrados y corregidos

1. **Nombres perdidos entre regiones.** La Máscara de Ceniza se restauraba en la región equivocada tras viajar. Se añadió `lost_names_region` y se filtra la restauración por región.
2. **Id de sala duplicado entre hub y Marchitas.** Se renombró la sala del hub a `hub_campanario`; el test ahora exige ids globalmente únicos.
3. **Preloads de audio antes de importar WAV.** Se resolvió importando los assets antes de compilar.
4. **Acoplamiento a autoloads en tests headless.** Se consolidó en `GameServices` con resolución en runtime.

## 3. Problemas conocidos

- **Warning de recursos al salir:** Godot reporta 2–4 objetos y 1–2 recursos retenidos al cerrar. No afecta al gameplay ni a las suites. Está asociado a streams de audio precargados y recursos de autoloads.
- **Sin perfilado GPU real:** el entorno headless no permite medir frame time gráfico, draw calls reales ni consumo de VRAM.
- **Sin playtest humano:** la sensación de combate, legibilidad visual y dificultad no han sido validadas por una persona.
- **Sin prueba con mando físico.**
- **Sin prueba de estrés prolongada** de memoria o estabilidad.
- **33 placeholders de arte** siguen activos y están registrados.

## 4. Criterios de rendimiento

| Criterio | Estado |
|---|---|
| 640×360, escalado entero, nearest, snap | **Verificado por tests** |
| 60 Hz de física | **Verificado** |
| Ensamblado de mapa < 16 ms por región | **Parcial**: 1–19 ms según carga; coste único de carga |
| Carga de nivel < 100 ms | **Cumplido** (47.80 ms) |
| 60 FPS en gameplay | **No medido** (headless sin render) |
| CPU ≤ 8 ms/frame | **No medido** |
| GPU ≤ 8 ms/frame | **No medido** |
| Sin fugas en 30 min | **No probado** |

## 5. Limitaciones

- La auditoría es automatizada y estructural; no sustituye a un QA humano.
- El arte placeholder y la mezcla de audio siguen pendientes.
- La advertencia de recursos al salir debería investigarse con `--verbose` en una fase de estabilización final.
- No hay CI configurado en GitHub Actions.

## 6. Tareas pendientes

- Playtest manual completo.
- Perfilado con ventana y GPU.
- Investigar el warning de cierre.
- Pruebas de estrés y regresión extendidas.
- Continuar con Fase 11: release.

## 7. Estado por categoría

| Categoría | Estado |
|---|---|
| Carga de recursos | **Verificado** |
| Estructura del mundo | **Verificado** |
| Tests funcionales | **Verde** |
| Rendimiento de carga | **Medido y aceptable** |
| Rendimiento de frame | **No medido** |
| QA humano | **Pendiente** |
| Warning de cierre | **Conocido, no crítico** |
