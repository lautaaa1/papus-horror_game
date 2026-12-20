# T-034: La cueva de Sosa y el Golem

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-034-cueva-golem`

## Qué
Zona de Sosa según las referencias del usuario: cueva de piedra en un claro con espacio afuera, el Golem (VW Gol rojo sin una rueda y con "EL GOLEM :V" en blanco en la puerta derecha) estacionado afuera, y adentro un setup improvisado sobre escombros.

## Para qué / Cuándo
Zona de Sosa.

## Cómo
- Nivel `src/levels/cueva/cueva.tscn` con su `WorldEnvironment`, niebla y una sola luz adentro (bombita colgando) más el brillo del monitor.
- Cueva en un `CSGCombiner3D`: monte de roca (esferas aplastadas) menos la cámara interior y el arco de la entrada. Rocas puntiagudas a los costados, piedras sueltas, arbustos arriba y helechos amarillos; tierra clara frente a la entrada como en la referencia.
- Setup: mueble de madera con tablero, monitor con pantalla prendida, teclado, mouse, gaseosa, lata, gabinete, router y cable; silla de madera; escombros y montones en el piso.
- `props/golem.tscn`: Gol rojo 5 puertas en cajas (parabrisas y luneta inclinados, espejos, parrilla con logo, faros, patentes, antena). Le falta la rueda delantera derecha: queda el disco oxidado, el auto inclinado sobre una pila de ladrillos y la rueda tirada al lado. "EL GOLEM :V" es un `Label3D` en la puerta derecha.
- Afuera: claro de pasto, huella de tierra hasta el camino, camino de tierra con el auto de Tomi y `Spawns/Parada`; árboles y un paredón de rocas como borde.
- `src/systems/travel/zonas/cueva.tres` agregado a `main.zones`.

## Criterios de aceptación
- [x] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [x] Se entra a la cueva por el arco y se llega al setup.
- [x] El Golem está afuera, sin una rueda, con "EL GOLEM :V" en la puerta derecha, y no se atraviesa.
- [x] Bordes cerrados.
- [x] Aparece como destino al hablar con Tomi.

## Fuera de alcance
- Usar la compu, prender el auto, eventos.
- Sosa en la zona (T-036).
