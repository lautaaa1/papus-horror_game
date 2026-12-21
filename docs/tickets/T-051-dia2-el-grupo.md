# T-051: Día 2, "El grupo"

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-050-T-051-dia2`

## Qué
- Al empezar el día te llega un mensaje de Pablo: juntada en Plaza Racing, Tomi te lleva.
- En Plaza Racing está el grupo en ronda (Pablo, Tavo, Supra, Moya, Mauri, Sosa). Al acercarte arranca la charla con dos moños: la banana del licuado y el Rob Run "re en el orto". Antes de cada elección Pablo te mira fijo.
- Al terminar: "Se hace de noche..." y el grupo se va. Nueva tarea: volver a tu depto. Apenas entrás al depto arranca la llamada de Discord con el moño de la leche en la cama.
- La charla arranca cuando estás cerca de la ronda (1,5 m del centro, con la ronda de 1,7 m de radio), para verles las caras.

## Cómo
- `src/levels/plaza_racing/juntada.gd` (`Juntada`, tarea `juntada`) y el nodo `Juntada` en `plaza_racing.tscn`.
- `assets/dialogos/pablo/dia2_juntada.tres`, `dia2_mensaje.tres`; `assets/dialogos/discord/dia2_llamada*.tres`.
- `dia_2.tres`: tareas (juntada y volver al depto), mensaje y llamada.
- `src/systems/tasks/llegar_a.gd` (`LlegarA`): tarea de llegar a un lugar; en `torres.tscn` el nodo `VolverAlDepto`.
- Las tareas del día van en orden: solo está activa la primera que falta.

## Criterios de aceptación
- [ ] El mensaje de Pablo aparece al empezar el día 2.
- [ ] El grupo solo está en la plaza el día 2 y hasta terminar la juntada; el Moya de siempre se esconde mientras.
- [ ] Los moños mueven los medidores de Pablo.
- [ ] Después de la juntada arranca la llamada y luego se puede dormir.

## Cámara de charla en grupo
- En las charlas de una tarea con `speakers()` (la juntada), la vista gira y hace zoom a la cara del que habla (FOV 30); con tu línea o narración vuelve a mostrar al grupo. Al terminar vuelve el FOV normal.
- `Player.focus_on()` / `clear_focus()`; `TareaNivel.speakers()`; `main._focus_speaker()`.

