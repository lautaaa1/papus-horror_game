# T-029: Celular con la app de Uber

**Estado:** Hecho (reemplazado por T-037)
**Tipo:** feature
**Rama:** `feature/T-029-celular-uber`

## Qué
Con `Tab` se abre el celular; en la app de Uber aparece la lista de zonas para elegir destino.

## Para qué / Cuándo
Es la forma de viajar entre zonas (historia: se desbloquea el día 2).

## Cómo
- Acción de input `abrir_celular` (`Tab`). Mientras está abierto, el jugador no se mueve (`set_controls_enabled`).
- UI en `src/ui/celular/` (`celular.tscn`/`celular.gd`): solo muestra la lista y emite `destination_chosen(zone)`.
- Lista armada desde un `Array[ZoneData]` (`@export` en `main` o un `.tres` con todas las zonas), sin la zona actual.
- `@export var uber_unlocked: bool = true` hasta que exista el sistema de días; si es `false`, la app dice "Tomi no te contesta".

## Criterios de aceptación
- [x] `Tab` abre y cierra el celular; con el celular abierto no se camina ni se mira.
- [x] La lista muestra las zonas menos la actual.
- [x] Elegir un destino emite la señal (por ahora solo cierra el celular).
- [x] Con `uber_unlocked = false` no se puede elegir destino.

## Fuera de alcance
- El viaje en sí (T-030).
- Otras apps (mensajes, Discord).
- Sistema de días.
