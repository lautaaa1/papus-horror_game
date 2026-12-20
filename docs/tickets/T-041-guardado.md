# T-041: Guardado

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-041-guardado`

## Qué
Una sola partida guardada con el avatar, el día y los medidores ocultos de Pablo. Se guarda sola al empezar cada día y a mano en la cama. Menú principal al arrancar con "Continuar" (si hay partida) y "Nueva partida" (pisa la anterior, con confirmación).

## Para qué / Cuándo
`docs/story/historia.md`: guardado automático al inicio de cada día y manual en la cama. Base para "La pesadilla" (volver al inicio del día al morir).

## Cómo
- `SaveData` (`src/systems/save/save_data.gd`): avatar, día, resentimiento y apego.
- `SaveSystem` (`src/systems/save/save_system.gd`, nodo en `main`): guarda y lee `user://partida.tres` con `ResourceSaver` / `ResourceLoader`.
- `MenuPrincipal` (`src/ui/menu_principal/`): "Continuar" y "Nueva partida"; si ya hay partida, pide confirmación antes de empezar otra. Solo emite señales.
- `Cama`: al usarla abre un diálogo con "Dormir" (pasa de día; no aparece el día 7), "Solo guardar" (guarda y avisa "Partida guardada.") y "Nada". Los textos son `@export` de la cama.
- `main`: menú → Continuar (carga la partida y te despierta en la cama con el cartel del día) o Nueva partida (creador de avatar → día 1). Guarda al empezar cada día. Las acciones que siguen a un diálogo (viajar, dormir, guardar) se encolan en `_after_dialogue`.
- `PabloMeters.restore()` y `DayCycle.set_day()` para cargar la partida.
- `skip_menus_for_testing` (export de `Main`, reemplaza a `show_avatar_creator`): arranca directo sin menú ni creador y no guarda, para probar zonas sin pisar la partida.

## Criterios de aceptación
- [x] Sin partida guardada, el menú muestra solo "Nueva partida".
- [x] Al empezar el día 1 se crea la partida; al reabrir el juego aparece "Continuar".
- [x] "Continuar" vuelve al día guardado, con el mismo avatar, despertando en la cama.
- [x] "Nueva partida" con una partida guardada pide confirmación y después la pisa.
- [x] En la cama, "Solo guardar" guarda sin pasar de día y "Dormir" pasa de día y guarda.

## Fuera de alcance
- Varias ranuras de guardado, borrar partida desde el menú, opciones.
- Guardar la posición exacta o el estado de los eventos del día (se vuelve al inicio del día).
