# T-005: Ascensor funcional

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-005-ascensor`

## Qué
La cabina del ascensor viaja entre la planta baja y el piso del depto cuando el jugador aprieta E en el botón de adentro.

## Para qué / Cuándo
Día 1: Pablo te encara en el ascensor. Lo usás todos los días para entrar y salir de las torres.

## Cómo
- Reutilizar `Interactable` (T-003) en un botón dentro de la cabina.
- Cabina como `AnimatableBody3D` que se desplaza con `Tween` entre dos alturas (`@export`), llevando al jugador.
- Planta baja simple con formas CSG (hall de entrada) debajo de `torres_piso.tscn`.
- Mientras viaja, el botón no responde.

## Criterios de aceptación
- [ ] Con E en el botón, la cabina sube o baja según dónde esté.
- [ ] El jugador viaja dentro sin atravesar el piso ni temblar.
- [ ] Al llegar, puede salir al piso correspondiente.
- [ ] E durante el viaje no hace nada.

## Fuera de alcance
- Puertas automáticas, botones por piso, sonido, la escena con Pablo.
