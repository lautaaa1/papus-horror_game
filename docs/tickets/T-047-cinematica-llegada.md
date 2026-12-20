# T-047: Cinemática de llegada con Tomi

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-047-cinematica-llegada`

## Qué
En la partida nueva, después del cartel "DÍA 1 — La mudanza", vas de acompañante en el auto de la Celia, de noche, por una avenida hacia Dock Sud. Tomi maneja y charlan: venís de Córdoba porque allá no había laburo, buscás algo tranqui (un kiosco o un local de jeans) y Tomi hace Uber en Buenos Aires con el auto que le sacó a la mamá. Al llegar hay un fundido y aparecés en la vereda de las torres.

## Para qué / Cuándo
Para presentar la historia y a Tomi. Pasa solo en la partida nueva, antes del día 1.

## Cómo
- `src/levels/llegada/`: el nivel (avenida, edificios, faroles y el interior del auto con Tomi). `llegada.gd` mueve el auto y hace traquetear la cámara.
- `assets/dialogos/tomi/llegada.tres`: la charla, con una elección que no cambia nada.
- `main.gd`: la partida nueva pasa por `_play_arrival()`. Al terminar el diálogo, o al saltearlo con Esc, `_finish_arrival()` carga las torres en el spawn `Parada` y guarda la partida.
- `main.gd`: `{nombre}` en `speaker` y `text` se reemplaza por el nombre del avatar.
- `DialogueRunner.stop()`: corta el diálogo.

## Criterios de aceptación
- [ ] Una partida nueva muestra el cartel, después el viaje y después las torres en la parada.
- [ ] Tomi maneja y mira de reojo.
- [ ] El diálogo muestra el nombre del avatar.
- [ ] Esc saltea la cinemática.
- [ ] Continuar y `skip_menus_for_testing` no pasan por la cinemática.

## Fuera de alcance
- Las cajas y Pablo (T-042).
