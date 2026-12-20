# T-031: Blockout de Plaza Racing

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-031-plaza-racing`

## Qué
Plaza de noche de unos 40 × 40 m: caminos en cruz, bancos, faroles, algunos juegos y rejas en el borde; lugar para la 110 negra de Moya.

## Para qué / Cuándo
Zona de Moya; día 3 (noche en Racing, Moya se va solo en la 110).

## Cómo
- Nivel nuevo `src/levels/plaza_racing/plaza_racing.tscn` con su `WorldEnvironment` y luces.
- Piso grande, caminos como cajas finas, bancos/juegos/faroles como cajas.
- Rejas y edificios alrededor cierran el borde; niebla.
- `Spawns/Parada` en la vereda de la plaza.
- `src/systems/travel/zonas/plaza_racing.tres` apuntando al nivel.
- Reglas de blockout de `docs/design/mapa.md` (capa 1, sin texturas salvo que se indique).

## Referencia
Basada en el **Parque del Fútbol** de Avellaneda (Colón 950, entre las canchas de Racing e Independiente): bulevar de entrada desde Colón con juegos a los dos lados, vías viejas, locomotora, galpones de ladrillo, caseta de la báscula, skatepark y puestos de agua solares. De fondo, el Cilindro y el Roca.

## Criterios de aceptación
- [x] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [x] Se recorre toda la plaza sin trabarse.
- [x] No se puede salir del área.
- [x] Se lee como plaza de noche con faroles.
- [x] Aparece como destino en el celular.

## Fuera de alcance
- La moto como modelo, eventos del día 3.
- Moya en la zona (T-036).
