# T-049: Sonidos del juego

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-049-sonidos`

## Qué
Se suman los audios de la carpeta `AUDIOSQUEQUIEROQUEAGREGUES`, recortados y ordenados en `assets/audio/`:
- `ambience/calle.ogg` y `ambience/adentro.ogg`: loops de 90 s y 56 s.
- `sfx/pasos/piso_1..6.wav` y `pasto_1..6.wav`: pasos sueltos sacados de las grabaciones.
- `sfx/auto_andando.ogg`: loop del auto, en los viajes con Tomi y en la cinemática de llegada.
- `sfx/discord/llamada_entrante.ogg` (loop mientras suena el celular) y `sfx/discord/unirse.ogg` (al atender).
- `sfx/interruptor.wav`: un solo clic, en todos los botones del ascensor.

## Cómo
- `src/systems/audio/ambiente.gd` (en `main`): rayo hacia arriba desde el jugador; con techo suena "adentro" y sin techo "calle", con fundido cruzado. Se apaga en el menú, la cinemática y los viajes.
- `src/systems/audio/pasos.gd` (en `Player`): un paso cada 0,85 m caminados; pasto si se pisa un `CSGBox3D` con material verde, si no piso. Variantes al azar con un poco de pitch.
- `Interactable.sound`: sonido al usar; el botón del ascensor usa el clic.
- `LlamadaDiscord`: `start_ringing()` / `stop_ringing()` y sonido de unirse al abrir.
- `Llegada`: nodo `Motor`.

## Criterios de aceptación
- [ ] En la vereda, la plaza y las zonas abiertas suena la calle; en el edificio, el núcleo, la cueva, el cuartel y la fábrica por dentro suena "adentro".
- [ ] Los pasos suenan a pasto sobre zonas verdes y a piso en el resto.
- [ ] El auto suena en la cinemática y en cada viaje con Tomi.
- [ ] El celular suena hasta atender y al atender suena "unirse".
- [ ] Los botones del ascensor hacen clic.
