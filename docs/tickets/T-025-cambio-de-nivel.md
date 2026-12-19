# T-025: Cambio de nivel y spawns con nombre

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-025-cambio-de-nivel`

## Qué
`main` deja de tener el nivel fijo: carga una zona a partir de un `ZoneData` y ubica al jugador en un spawn por nombre.

## Para qué / Cuándo
Base de toda la Etapa 3: sin esto no se puede pasar de las torres a otra zona ni probar una zona sola. Ver `docs/design/mapa.md`.

## Cómo
- `ZoneData` (`Resource`, `src/systems/travel/zone_data.gd`): `id`, `nombre`, `escena` (`PackedScene`), `spawn` (`StringName`, por defecto `Parada`).
- Un `.tres` por zona en `src/systems/travel/zonas/`. En este ticket solo `torres.tres`.
- `LevelLoader` (nodo en `main.tscn`, sin autoload, mismo patrón que `DialogueRunner`): `load_zone(zone, spawn_name)` saca el nivel actual, instancia el nuevo y emite `level_loaded(level)`.
- Búsqueda del spawn: `Spawns/<nombre>`; si no está, `%PlayerSpawn` (T-010); si tampoco, origen + `push_warning`.
- `main.gd`: saca `$TorresPiso` y usa `@export var start_zone: ZoneData`. Al recibir `level_loaded`, ubica al jugador y vuelve a conectar los diálogos de los `Npc` del nivel nuevo (hoy se conectan solo en `_ready`).

## Criterios de aceptación
- [x] Al dar F5 con `start_zone = torres.tres` todo funciona igual que hoy.
- [x] Cambiar `start_zone` en el inspector cambia el nivel con el que arranca.
- [x] Llamar `load_zone` dos veces seguidas no deja dos niveles cargados ni conexiones duplicadas.
- [x] Hablar con un NPC sigue funcionando después de un cambio de nivel.
- [x] Registrar la decisión en `decisions.md`.

## Fuera de alcance
- El celular, el Uber y el fundido (T-029, T-030).
- Guardado de la zona actual.
