# T-001: Escena principal y unificación del setup

**Estado:** En revisión
**Tipo:** chore
**Rama:** `feature/T-001-unificar-setup`

## Qué
Crear la escena principal vacía, la rama `dev` y unificar el setup de T-000 con el trabajo hecho en `dev`.

## Para qué / Cuándo
Base para cargar niveles y jugador. Antes de cualquier mecánica.

## Cómo
- `src/core/main.tscn` como escena principal en `project.godot`.
- Merge de `feature/T-000-setup-proyecto` en `dev`: se conservan Godot 4.8, Jolt, Forward+ y las reglas de `CLAUDE.md`.
- `docs/story/historia.md` y `docs/tickets/backlog.md`.

## Criterios de aceptación
- [x] F5 abre `main.tscn` sin errores.
- [x] `dev` contiene T-000 + T-001.
- [x] Historia y backlog en `docs/`.

## Fuera de alcance
- Jugador y niveles (T-002, T-004).
