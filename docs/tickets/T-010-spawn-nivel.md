# T-010: Punto de aparición del jugador por nivel

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-010-spawn-nivel`

## Qué
Cada nivel define dónde aparece el jugador con un `Marker3D` propio, y `main` lo ubica ahí al arrancar.

## Para qué / Cuándo
Hoy la posición del jugador está escrita a mano en `main.tscn`. Con niveles nuevos (planta baja en T-005, boliche) cada uno tiene que decidir su punto de entrada. Hacerlo antes de T-005.

## Cómo
- `Marker3D` llamado `PlayerSpawn` (nombre único `%PlayerSpawn`) dentro de `torres_piso.tscn`, en el inicio del pasillo y mirando hacia la cabina.
- `main.gd` toma el `global_transform` del spawn del nivel y se lo aplica al `Player` en `_ready`.
- Sacar el `transform` del `Player` en `main.tscn`.
- Si el nivel no tiene `PlayerSpawn`, el jugador queda en el origen y se muestra un `push_warning`.

## Criterios de aceptación
- [x] Al dar F5 el jugador aparece en el mismo lugar que hoy (inicio del pasillo, mirando a la cabina).
- [x] Mover o rotar `PlayerSpawn` en el editor cambia dónde aparece y hacia dónde mira el jugador.
- [x] `main.tscn` ya no guarda la posición del jugador.

## Fuera de alcance
- Varios spawns por nivel, cambio de nivel o teletransporte, guardado de posición.
