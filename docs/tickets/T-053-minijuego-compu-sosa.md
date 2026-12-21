# T-053: Minijuego — armar la compu con el Sosa

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-053-minijuego-compu`

## Qué
- En la cueva, al lado del mueble, hay un gabinete abierto con piezas tiradas: "Armar la compu con el Sosa".
- Solo de noche (con las tareas del día hechas) y una vez por día. De día el Sosa dice que se arma de noche; si ya jugaste, que mañana otra.
- Arrastrás con el mouse cada pieza (procesador, 2 RAM, placa de video, fuente, disco, cooler) a su lugar en la placa. 60 segundos. El cooler va después del procesador.
- Error: la pieza vuelve, −5 segundos y el Sosa te putea. Cada 15 segundos tira un dato dudoso.
- "Encender" cuando está todo: sin errores +15 de amistad, con errores +10; si se acaba el tiempo, +5.

## Cómo
- `src/minijuegos/minijuego.gd` (`Minijuego`, señal `finished(amount)`) y `punto_minijuego.gd` (`PuntoMinijuego`: escena, amigo, diálogos).
- `src/minijuegos/compu/`: `minijuego_compu.gd/.tscn` (UI armada por código, arrastrar y soltar) y `gabinete_abierto.tscn` (en la cueva).
- `main`: `_on_minigame_requested()`, `_start_minigame()`, `_end_minigame()`; `SaveData.minijuegos_hoy`.
- Diálogos en `assets/dialogos/sosa/minijuego_*.tres`.

## Criterios de aceptación
- [ ] De día el gabinete no arranca el minijuego; de noche sí, una vez.
- [ ] Las piezas se arrastran; mal puesta vuelve y resta tiempo; el cooler pide el procesador antes.
- [ ] Al terminar sube la amistad del Sosa (se ve con F).
