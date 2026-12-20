# T-040: Sistema de días

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-040-sistema-dias`

## Qué
El juego sabe en qué día estás (1 a 7) y qué está habilitado ese día. Se pasa al día siguiente durmiendo en la cama del depto, y al empezar cada día aparece un cartel ("DÍA 2 — El grupo").

## Para qué / Cuándo
Base de la historia (`docs/story/historia.md`): cada día tiene sus eventos. Por ahora solo cambia qué está habilitado (Tomi recién desde el día 2).

## Cómo
- `DayData` (`src/systems/days/day_data.gd`): número, título y si Tomi lleva (`uber_habilitado`). Un `.tres` por día en `src/systems/days/dias/` con los títulos de la historia.
- `DayCycle` (`src/systems/days/day_cycle.gd`) en `main`: lista de días, `start_day` (export, para probar cualquier día), `current`, `has_next_day()` y `advance()`.
- `Cama` (`src/entities/cama/`): interactuable "Dormir" puesto sobre la cama del dormitorio de `depto_jugador.tscn`; avisa con `sleep_requested`.
- `CartelDia` (`src/ui/cartel_dia/`): fundido a negro con "DÍA N" y el título, y vuelta.
- `main`: al empezar (después del creador de avatar) muestra el cartel del día actual. Al dormir: avanza el día, muestra el cartel y te despierta en `Spawns/Cama`. Tomi usa `uber_habilitado` del día (se saca `uber_unlocked`). En el día 7 la cama no hace nada.

## Criterios de aceptación
- [x] Al empezar aparece "DÍA 1 — La mudanza" y después se juega.
- [x] Al dormir en la cama pasa al día siguiente con su cartel y te despertás en la cama.
- [x] El día 1 Tomi no te lleva; desde el día 2 sí.
- [x] Con `start_day` en el `DayCycle` se arranca en cualquier día.

## Fuera de alcance
- Tener que terminar las cosas del día para poder dormir (T-045).
- Guardado (T-041) y eventos de cada día (T-042 en adelante).
