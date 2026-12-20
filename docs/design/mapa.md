# Mapa por sectores (Etapa 3)

## Estructura general
El mapa **no es un mundo abierto continuo**: cada zona es un nivel propio (`src/levels/<zona>/<zona>.tscn`) y se viaja entre ellas con el **Uber de Tomi**. Las Torres son el hub: todos los viajes salen y vuelven a la vereda de las torres o van directo entre zonas.

```
                 Plaza Racing (Moya)
                        |
 UTN (Supra) ---- [ TORRES DE DOCK SUD ] ---- Cuartel de bomberos (Tavo)
                   hub · Pablo · tu depto
                  /                     \
   Cueva + Golem (Sosa)        Fábrica de Nelson (Mauri)

   Todas las líneas = viaje en el Uber de Tomi (desde cualquier zona a cualquier otra)
```

Motivo: la historia ya plantea la transición por Uber eligiendo destino; niveles separados son más livianos, se prueban solos con F5 y se construyen de a uno.

## Cómo se pasa de una zona a otra
1. En cada nivel, al lado de la `Parada`, está el auto de la Celia con Tomi parado al lado (`src/entities/auto_tomi/auto_tomi.tscn`).
2. Le hablás con `E`: tira un saludo al azar (`tomi_frases.tres`) y las opciones son los destinos (las zonas, menos en la que está) más "No, todo bien papu".
3. Fundido a negro, línea corta ("Tomi te lleva a Plaza Racing..."), se carga el nivel.
4. Aparece en la **parada** de esa zona (`Marker3D` llamado `Parada`).

Datos de cada zona en un `Resource` `ZoneData` (`src/systems/travel/zonas/<id>.tres`): `id`, `nombre` visible, `escena`, `spawn` (por defecto `Parada`). Agregar una zona = un `.tres` nuevo, sin tocar código.

Tomi empieza a llevarte el día 2 (historia). Hasta que exista el sistema de días, se habilita con `uber_unlocked` en `main`; si está en `false`, Tomi dice que hoy no labura.

## Spawns
- Cada nivel tiene un nodo `Spawns` con `Marker3D` hijos con nombre: `Parada` (llegada en Uber) y los que haga falta (`Cama`, `Hall`...).
- `PlayerSpawn` (T-010) sigue valiendo como spawn por defecto al dar F5.
- `main` tiene `@export var start_zone: ZoneData` para arrancar en cualquier zona y probarla sola.

## Zonas

| Zona | Personaje | Tipo | Tamaño aprox. | Elementos del blockout |
|---|---|---|---|---|
| Torres de Dock Sud | Pablo (1°), Tomi (vereda) | Interior + vereda | Torre 8 × 12 m, 4 niveles | PB con hall, pisos 1°-3°, tu depto en el 3°, vereda con la parada y el auto de Tomi |
| Plaza Racing | Moya | Exterior, noche | 40 × 40 m | Basada en el Parque del Fútbol (Avellaneda): bulevar desde Colón y sendero de vías viejas en cruz, juegos a los dos lados de la entrada, locomotora, galpón de ladrillo, báscula, skatepark, bancos, faroles LED, rejas; estacionamiento con `LugarMoto` para la 110; el Cilindro de fondo |
| Cuartel de bomberos | Tavo | Exterior + interior | Galpón 20 × 15 m + vereda | Portón grande abierto, autobomba (caja), sala de guardia con mesa |
| Fábrica de Nelson | Mauri | Interior industrial | Nave 30 × 20 m, 8 m de alto | Columnas, máquinas (cajas), oficina de Nelson, pared larga con el mural del Che (`assets/textures/murales/che.png`) |
| Cueva | Sosa | Interior oscuro + exterior | Cueva 8 × 6 m + terreno 15 × 15 m | Una sola luz, mesa con la compu; afuera el Golem (Gol sin una rueda, cartel "EL GOLEM") |
| UTN | Supra | Exterior | 30 × 25 m | Fachada del edificio (sin entrar), vereda, árboles, el banquito |

Bordes de las zonas exteriores: cerrados con paredes, rejas o edificios como cajas (capa 1 `mundo`) y niebla del `WorldEnvironment` para que no se vea el final. Nada de paredes invisibles en el medio del recorrido.

## Torres por dentro
| Nivel | Altura del piso | Contenido |
|---|---|---|
| PB | 0 m | Hall, salida a la vereda |
| 1° | 3 m | Pasillo, depto de Pablo (puerta cerrada por ahora) |
| 2° | 6 m | Pasillo con puertas de vecinos |
| 3° | 9 m | Pasillo y **tu depto** (el que ya existe, con `Spawns/Cama`) |

- Los pisos 1°-3° comparten una subescena `piso.tscn` (pasillo + puertas); el depto del jugador es su propia subescena `depto_jugador.tscn`.
- Ascensor con botonera (PB, 1, 2, 3) adentro y botón de llamada en cada piso. Cada piso tiene una puerta de hueco que solo se abre con la cabina ahí, para no caerse.
- Supuesto: tu depto en el 3° (Pablo en el 1°, así te cruza en el ascensor). Se cambia moviendo la subescena.

## Reglas de blockout (igual que las torres)
- Interiores: `CSGCombiner3D` sustractivo (bloque sólido menos ambientes y aberturas).
- Exteriores: piso `CSGBox3D` grande + cajas para edificios, muros y props.
- Todo en capa 1 `mundo`; sin capas nuevas.
- Un `WorldEnvironment` y luces propias por nivel. Sin texturas salvo el mural del Che.
- Escala de referencia: puertas 0,9 × 2,1 m, techos de interior 2,6 m, el jugador mide ~1,75 m.

## Fuera de esta etapa
Sistema de días y desbloqueos, eventos de la historia en cada zona, misiones, guardado, sonido ambiente, el boliche 264, el encuentro con Sebas.
