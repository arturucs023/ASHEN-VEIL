# Changelog

Todos los cambios relevantes de ASHEN VEIL se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa versionado semántico cuando existan builds publicables.

## [Unreleased]

### Próximo

- Fase 1: núcleo de movimiento, combate y Combat Lab.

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
