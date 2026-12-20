# T-038: Refactor de las torres

**Estado:** Hecho
**Tipo:** refactor
**Rama:** `feature/T-038-refactor-torres`

## Qué
Rehacer las torres de Dock Sud parecidas a las reales (Leandro N. Alem 1900-2200): edificio de ladrillo de 12 pisos (se juegan PB a 3°), torre aparte con ascensor y escalera unida por pasarelas caminables, depto del jugador nuevo y plaza con juegos al frente. Sacar a los amigos del hall de la PB porque tapan el paso.

## Para qué / Cuándo
Las torres son el hub y marcan la escala y el estilo del resto de las zonas. Va después de T-037 y antes de seguir con T-032 a T-035.

## Cómo
- **Edificio** (x -8..9, z -12..0): `fachada.tscn` es la cáscara de ladrillo de 36 m con fajas de hormigón, ventanas (algunas prendidas), aires, balcones con ropa colgada y tanques en la azotea. Adentro, por nivel: `planta_baja.tscn` (hall desde la plaza y pasillo), `piso.tscn` (pasillo con puertas de vecinos, mitad oeste) y en la mitad este `depto_vecino.tscn` (1° y 2°) o `depto_jugador.tscn` (3°).
- **Núcleo** (`nucleo.tscn`, en x -16.4, z -6.7): torre de hormigón de 39 m con el ascensor (mismo `ascensor.tscn`, pisos 0/3/6/9) y una escalera de tramos (`escalera_tramo.tscn`: escalones visuales + rampa invisible para caminar). Entrada desde la plaza en PB.
- **Pasarelas** (`pasarela.tscn`): una por nivel (PB, 1°, 2°, 3°) del núcleo al pasillo del edificio, con baranda de 1 m y techo; dos más arriba solo de decoración.
- **Depto del jugador** (3°): living-comedor con puerta-ventana al balcón y ventana, cocina, lavadero, hall, 2 dormitorios y baño, con muebles en cajas como en la foto de referencia.
- **Plaza** (`plaza.tscn`): pasto, senderos al edificio y al núcleo, los juegos, bancos, árboles y faroles (props de Plaza Racing). `exterior.tscn` queda con vereda, calle, muros, edificio de enfrente y torres a rayas de fondo.
- **Amigos fuera del hall:** Pablo en el pasillo del 1° frente a su puerta; Moya en Plaza Racing al lado de la moto; Mauri, Tavo, Supra y Fran en la plaza de las torres hasta que existan sus zonas (T-036).
- Se mantienen `Spawns/Parada` (vereda), `Spawns/Cama`, `%PlayerSpawn` (living del 3°) y el auto de Tomi (en la calle). Niebla más lejana para que se vea la torre.

## Criterios de aceptación
- [x] Desde la vereda se ve el edificio de ladrillo alto, la torre del ascensor con las pasarelas y la plaza con juegos.
- [x] Se entra al edificio por la plaza y por la PB se llega al núcleo (por la pasarela de abajo o la entrada directa).
- [x] El ascensor y la escalera llevan de PB al 3°; en cada piso se cruza la pasarela al pasillo.
- [x] En el 3° está el depto nuevo (living, cocina, lavadero, 2 dormitorios, baño, balcón) y se arranca en el living.
- [x] El hall de la PB queda libre; Pablo está en el 1°, Moya en Plaza Racing y el resto en la plaza.
- [x] Viajar con Tomi a las torres te deja en la vereda al lado del auto.

## Fuera de alcance
- Entrar a otros deptos, el depto de Pablo por dentro, pisos por encima del 3°.
- Texturas reales (sigue con colores planos).
- Las zonas de Tavo, Mauri, Sosa y Supra (T-032 a T-035) y moverlos ahí (T-036).
