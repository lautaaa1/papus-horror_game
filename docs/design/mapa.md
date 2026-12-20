# Mapa por sectores (Etapa 3)

## Estructura general
El mapa **no es un mundo abierto continuo**: cada zona es un nivel propio (`src/levels/<zona>/<zona>.tscn`) y se viaja entre ellas con el **Uber de Tomi**. Las Torres son el hub: todos los viajes salen y vuelven a la vereda de las torres o van directo entre zonas.

```
                 Plaza Racing (Moya)
                        |
 FaMAF (Supra) - [ TORRES DE DOCK SUD ] ---- Cuartel de bomberos (Tavo)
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
| Torres de Dock Sud | Pablo (1°), Tomi (calle) | Interior + plaza + vereda | Edificio 17 × 12 m y 36 m de alto (se juegan 4 niveles) + núcleo 6 × 6 m | Edificio de ladrillo, núcleo con ascensor y escalera, pasarelas, tu depto en el 3°, plaza con juegos, vereda con la parada y el auto de Tomi |
| Plaza Racing | Moya | Exterior, noche | 40 × 40 m | Basada en el Parque del Fútbol (Avellaneda): bulevar desde Colón y sendero de vías viejas en cruz, juegos a los dos lados de la entrada, locomotora, galpón de ladrillo, báscula, skatepark, bancos, faroles LED, rejas; estacionamiento con `LugarMoto` para la 110; el Cilindro de fondo |
| Cuartel de bomberos | Tavo | Exterior + interior | Galpón 17 × 15 m + anexo 8 × 5,5 m + vereda y calle | Como el real (Facundo Quiroga 1364): almenas rojas y cartel, nave "BV DS", portón abierto, autobomba y unidad liviana, guardia, torre de prácticas atrás |
| Fábrica de Nelson | Mauri | Interior industrial + esquina | Nave 24 × 30 m y 7 m de alto + avenida y calle lateral | Metalúrgica Avellaneda (C. Larralde 1697, Sarandí): fachada de revoque con zócalo de cerámicos, portón beige abierto, cartel, mural del Che en la fachada (`assets/textures/murales/che.png`); adentro cilindradora, guillotina, plegadora, torno, soldadura, puente grúa, chapas y tubos de inoxidable y la oficina de Nelson |
| Cueva | Sosa | Interior oscuro + exterior | Cámara de ~9 × 8 m + claro de 48 × 40 m con camino de tierra | Cueva de piedra con rocas puntiagudas y arbustos, adentro escombros y el setup (mueble, monitor, gaseosa, silla) con una sola bombita; afuera el Golem (Gol rojo sin la rueda delantera derecha, sobre ladrillos, "EL GOLEM :V" en la puerta derecha) |
| FaMAF (UNC, Córdoba) | Supra | Exterior | 52 × 28 m + avenida | Como la real (Av. Medina Allende): edificio crema de 3 pisos (sin entrar), bosquecito de algarrobos, senderos, cartel verde, motos, bancos y el banquito |

Bordes de las zonas exteriores: cerrados con paredes, rejas o edificios como cajas (capa 1 `mundo`) y niebla del `WorldEnvironment` para que no se vea el final. Nada de paredes invisibles en el medio del recorrido.

## Torres por dentro
Basadas en las torres reales de Leandro N. Alem 1900-2200: bloque de ladrillo con fajas de hormigón y una torre aparte para el ascensor y la escalera, unida por pasarelas.

| Nivel | Altura del piso | Contenido |
|---|---|---|
| PB | 0 m | Hall desde la plaza, pasillo, pasarela de abajo al núcleo |
| 1° | 3 m | Pasarela, pasillo, depto de Pablo (puerta cerrada), Pablo frente a su puerta |
| 2° | 6 m | Pasarela, pasillo con puertas de vecinos |
| 3° | 9 m | Pasarela, pasillo y **tu depto** (living con balcón, cocina, lavadero, 2 dormitorios, baño) |

- Escenas en `src/levels/torres/`: `fachada` (cáscara y decoración), `planta_baja`, `piso` (mitad oeste de 1°-3°), `depto_vecino` / `depto_jugador` (mitad este), `nucleo` (ascensor + escalera), `escalera_tramo`, `pasarela`, `plaza`, `exterior`.
- Recorrido: plaza → hall → pasillo → pasarela → núcleo → ascensor o escalera → pasarela del piso → pasillo. El núcleo también tiene entrada directa desde la plaza.
- Ascensor con botonera (PB, 1, 2, 3) y botón de llamada en cada palier del núcleo; puertas de hueco que solo se abren con la cabina ahí.
- Escalera de tramos con descanso; los escalones son visuales y se camina sobre una rampa invisible.

## Reglas de blockout (igual que las torres)
- Interiores: `CSGCombiner3D` sustractivo (bloque sólido menos ambientes y aberturas).
- Exteriores: piso `CSGBox3D` grande + cajas para edificios, muros y props.
- Todo en capa 1 `mundo`; sin capas nuevas.
- Un `WorldEnvironment` y luces propias por nivel. Sin texturas salvo el mural del Che.
- Escala de referencia: puertas 0,9 × 2,1 m, techos de interior 2,6 m, el jugador mide ~1,75 m.

## Fuera de esta etapa
Sistema de días y desbloqueos, eventos de la historia en cada zona, misiones, guardado, sonido ambiente, el boliche 264, el encuentro con Sebas.
