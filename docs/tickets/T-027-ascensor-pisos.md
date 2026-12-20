# T-027: Ascensor con botonera y llamada por piso

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-027-ascensor-pisos`

## Qué
Botonera adentro de la cabina (PB, 1, 2, 3), botón de llamada en cada piso y puertas de hueco que solo se abren con la cabina ahí.

## Para qué / Cuándo
Con 4 niveles y la llegada en Uber a la PB, la cabina puede estar en otro piso: hay que poder llamarla sin dejar el hueco abierto.

## Cómo
- `ascensor.gd`: `@export var floor_heights: Array[float]` en vez de `top_height`/`bottom_height`; `go_to(index)`.
- Botones con `Interactable` (T-003): uno por piso adentro (solo con el jugador dentro, como hoy) y uno de llamada afuera en cada piso.
- Puerta de hueco por piso (`StaticBody3D` + caja): colisión activa salvo cuando la cabina está quieta en ese piso.
- Mientras viaja, ningún botón responde.

## Criterios de aceptación
- [x] Desde adentro, cada botón lleva a su piso.
- [x] Desde cualquier pasillo, el botón de llamada trae la cabina.
- [x] No hay forma de caerse por el hueco en ningún piso.
- [x] E durante el viaje no hace nada.

## Fuera de alcance
- Sonido, display de piso, animación de puertas.
