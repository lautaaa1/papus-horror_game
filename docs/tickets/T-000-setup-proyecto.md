# T-000: Setup inicial del proyecto

**Estado:** En revisión
**Tipo:** chore
**Rama:** `feature/T-000-setup-proyecto`

## Qué
Crear el proyecto de Godot 4.8 con la estructura de carpetas, reglas de trabajo y plantilla de tickets.

## Para qué / Cuándo
Base de todo el proyecto, antes de cualquier mecánica.

## Cómo
- `project.godot` con Forward+ y Jolt Physics.
- Carpetas `src/`, `assets/`, `docs/` con `.gitkeep`.
- `CLAUDE.md` con reglas de flujo, ramas, arquitectura, estilo y eficiencia.
- `.gitignore`, `.gitattributes`, `.editorconfig`.
- `docs/design/decisions.md` con las decisiones iniciales.

## Criterios de aceptación
- [ ] El proyecto se importa en Godot 4.8 sin errores (verificar el usuario).
- [x] Física 3D configurada en Jolt.
- [ ] Estructura de carpetas visible en el FileSystem de Godot.
- [x] `CLAUDE.md` y plantilla de tickets creados.

## Fuera de alcance
- Escena principal, jugador o cualquier mecánica.
