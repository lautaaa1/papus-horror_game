# T-030: Viaje en el Uber de Tomi

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-030-viaje-uber`

## Qué
Al elegir un destino: fundido a negro, línea "Tomi te lleva a <zona>...", carga de la zona y aparición en su `Parada`.

## Para qué / Cuándo
Cierra el sistema de transición entre zonas.

## Cómo
- `main` conecta `destination_chosen` del celular con `LevelLoader.load_zone(zone, zone.spawn)`.
- Pantalla de transición en `src/ui/transicion/` (`ColorRect` negro + `Label`, `Tween` de opacidad), capa por encima del filtro VHS.
- Duración del fundido con `@export`. Controles bloqueados durante el viaje.

## Criterios de aceptación
- [x] Elegir un destino lleva a esa zona y el jugador aparece en su `Parada`.
- [x] Se ve el fundido y la línea con el nombre de la zona.
- [x] Se puede ir de una zona a otra sin pasar por las torres, y volver.
- [x] No se puede abrir el celular durante el viaje.

## Fuera de alcance
- Diálogo con Tomi en el auto, sonido del auto, costo del viaje.
