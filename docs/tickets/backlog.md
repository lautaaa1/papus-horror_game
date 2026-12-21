# Backlog — Etapa 1

| Ticket | Descripción | Estado |
|---|---|---|
| T-000 | Setup del proyecto (Godot 4.8, Jolt, reglas) | Hecho |
| T-001 | Escena principal, rama `dev` y unificación del setup | Hecho |
| T-002 | Controlador en primera persona (caminar, mirar, colisiones) | Hecho |
| T-003 | Sistema de interacción (mirar un objeto y apretar E) | Hecho |
| T-004 | Escena de prueba de las torres (pasillo, ascensor, depto con formas simples) | Hecho |
| T-005 | Ascensor funcional (subir y bajar con E) | Hecho |
| T-006 | NPC de prueba con foto real en la cara (Pablo), estilo Fear to Fathom | Hecho |
| T-007 | Sistema de diálogos con decisiones (base para los moños) | Hecho |
| T-008 | Medidores ocultos de Resentimiento y Apego | Hecho |
| T-009 | Filtro VHS (shader de post-procesado) | Hecho |
| T-010 | Punto de aparición del jugador por nivel (`PlayerSpawn`). Hacer antes de T-005 | Hecho |
| T-011 | Modelo humano base para NPCs (Quaternius, CC0) | Cancelado (reemplazado por T-012) |
| T-012 | Modelo base propio estilo maniquí (Blender por código) con cara y ropa de Pablo | Hecho |

# Backlog — Etapa 2: el resto del grupo

| Ticket | Descripción | Estado |
|---|---|---|
| T-013 | Pintado de personajes reutilizable: separar lo común (cara, pelo, relleno de costuras) de la ropa por personaje; datos de la foto en un archivo de config. Pablo sale igual que ahora | Hecho |
| T-014 | NPC Mauri: cara, remera blanca con la cara de Kanye, short marrón, zapatillas de cuero; 1,65 m; peluca de rulos con pelotitas 3D | Hecho |
| T-015 | NPC Tavo: cara, en cuero, short de jean baggy, zapatillas negras; 1,74 m | Hecho |
| T-016 | NPC Moya: cara, remera "AMO RACING Y AXEL", chupín de jean roto, zapatillas negras; 1,68 m | Hecho |
| T-017 | Accesorios en la cabeza del `Npc` (modelo pegado al hueso `Head`): gorra y anteojos (en uso: gorra de Supra) | Hecho |
| T-018 | NPC Supra: cara, ojeras, buzo azul, jean baggy, zapatillas negras, gorra Yeezy Gap con llamas; 1,74 m | Hecho |
| T-019 | NPC Fran: cara, remera de Boca, short negro, zapatillas negras; 1,71 m | Hecho |
| T-020 | Fotos fuente de los personajes en el proyecto (`assets/textures/personajes/fotos/`) y recorte de la cara de Pablo rehecho para `pintar.py`. Hacer antes de T-014 | Hecho |
| T-021 | Moldes de ropa comunes: forma de la remera y del cuello en `comun.py`, sin cambiar las texturas de Pablo y Mauri | Hecho |
| T-022 | Moldes de pantalón/short y zapatillas en `comun.py`, sin cambiar las texturas de Pablo y Mauri | Hecho |
| T-023 | Formas del cuerpo en el maniquí (blend shapes): jean baggy largo, short baggy y gordito; `body_shapes` en `Npc` | Hecho |
| T-024 | NPC Tomi: cara (anteojos de la foto), campera negra con cierre, jean, zapatillas negras; 1,80 m y gordito | Hecho |

# Backlog — Etapa 3: el mapa por sectores

Diseño: `docs/design/mapa.md`. Orden sugerido: T-025 → torres (T-026 a T-028) → Uber (T-029, T-030) → zonas (T-031 a T-035, en cualquier orden) → T-036.
Cambio del 2026-12-20: antes de seguir con las zonas, T-037 (viaje con Tomi) y después T-038 (refactor de las torres).

| Ticket | Descripción | Estado |
|---|---|---|
| T-025 | Cambio de nivel: `ZoneData`, `LevelLoader` en `main` y spawns con nombre; `start_zone` para arrancar en cualquier zona | Hecho |
| T-026 | Torres: PB, 1°, 2° y 3° con `piso.tscn` reutilizable; tu depto en el 3° y puerta de Pablo en el 1° | Hecho |
| T-027 | Ascensor con botonera por piso, botón de llamada y puertas de hueco | Hecho |
| T-028 | Vereda de las torres con la parada del Uber y el auto de Tomi | Hecho |
| T-029 | Celular (`Tab`) con la app de Uber para elegir destino (reemplazado por T-037) | Hecho |
| T-030 | Viaje en el Uber: fundido, línea de Tomi y llegada a la `Parada` | Hecho |
| T-031 | Blockout de Plaza Racing (basada en el Parque del Fútbol) | Hecho |
| T-032 | Cuartel de bomberos de Dock Sud como el real (galpón, autobomba, guardia, torre de prácticas) | Hecho |
| T-033 | Fábrica de Nelson: la Metalúrgica Avellaneda (C. Larralde 1697) como la real, con el mural del Che en la fachada | Hecho |
| T-034 | La cueva de Sosa: cueva de piedra con el setup adentro y el Golem (Gol rojo sin una rueda, "EL GOLEM :V") afuera | Hecho |
| T-035 | FaMAF (UNC, Córdoba) como la real, con el banquito (antes UTN) | Hecho |
| T-036 | Cada amigo en su zona (Tavo en el cuartel, Mauri en la fábrica, Sosa en la cueva, Supra en la FaMAF) | Hecho |
| T-037 | Viajar con el papu tom: su auto y él en cada nivel, le hablás y elegís destino; se saca el celular | Hecho |
| T-038 | Torres como las reales: edificio de ladrillo, núcleo con ascensor y escalera, pasarelas, depto nuevo y plaza con juegos; amigos fuera del hall | Hecho |

# Backlog — Etapa 4: la historia jugable

Orden sugerido: T-039 → T-040 → T-041 → T-046 → T-047 → T-042 (incluye T-045) → T-043 → T-044.

| Ticket | Descripción | Estado |
|---|---|---|
| T-039 | Creador de avatar al arrancar: nombre, piel, pelo (estilo y color), ojos, ropa de arriba y de abajo con color, zapatillas, contextura; vista previa 3D | Hecho |
| T-040 | Sistema de días (1 a 7): qué día es y qué está habilitado (Tomi desde el día 2); se pasa de día durmiendo en la cama y aparece el cartel del día | Hecho |
| T-045 | Tareas del día: no se puede dormir hasta terminar lo que hay que hacer ese día | Hecho |
| T-041 | Guardado: una sola partida (avatar, día, medidores de Pablo), automático al empezar cada día y manual en la cama ("Dormir" / "Solo guardar"); menú principal con Continuar y Nueva partida | Hecho |
| T-046 | Animaciones por código de los NPCs: respiración, mirar al jugador y caminar (`walk_to`) | Hecho |
| T-047 | Cinemática de llegada: Tomi te trae en su auto hasta las torres charlando (por qué te mudás, Tomi y el auto de la Celia) | Hecho |
| T-042 | Día 1, la mudanza: cajas al lado de la parada para llevar una por una; Pablo en el palier, charla y te ayuda; no se duerme hasta dejar todas (incluye T-045) | Hecho |
| T-043 | Llamada de Discord a la noche: presentación y primer moño | Hecho |
| T-044 | Diálogos de cada amigo en su zona, usando el nombre del avatar | Hecho |
| T-048 | Música del menú (OST-MENUPAPUS): suena en el menú y el creador de avatar, se apaga antes de la primera cinemática | Hecho |
| T-049 | Sonidos: ambiente de calle y de adentro, pasos de piso y de pasto, auto de Tomi (viajes y cinemática), Discord (llamada entrante y unirse) e interruptores | Hecho |

# Backlog — Etapa 5: los días del grupo

| Ticket | Descripción | Estado |
|---|---|---|
| T-050 | Tareas del día como datos (`TareaData` en cada `DayData`) y lista de tareas con TAB (día, tareas con progreso, llamada y "Ir a dormir") | Hecho |
| T-051 | Día 2, "El grupo": mensaje de Pablo, juntada en Plaza Racing con dos moños (Pablo te mira fijo antes de elegir) y llamada de Discord con un moño | Hecho |
| T-055 | Día 3, "Noche en Racing": mensaje del Moya, juntada con la 110, moño de Independiente, el Moya descansa a Pablo y se va solo; Pablo "se va también"; Discord con el Moya conectado pero mudo (su cuadro titila) | En revisión |
| T-058 | Día 4, "Moya no contesta": mensaje del grupo, preguntar por el Moya a 3 de los 4 amigos (charlas del día), avisos sobre Pablo (2 en todo el juego, cada uno reacciona distinto), evento del olor en la puerta de Pablo con Pablo atrás tuyo, y Discord sin el Moya (Pablo pregunta si hablan de él si avisaste) | Hecho |
| T-056 | Tareas caseras: día 1, después de la llamada, limpiar el depto (manchas marrones, agarrar el barredor); día 2, prepararte el desayuno (un sándwich, paso a paso) antes de salir | Pendiente |
| T-057 | Eventos por momento del día: cosas que pasan a ciertas horas para cruzarte e interactuar más con los personajes | Pendiente |
| T-052 | Amistad con cada amigo: una barra por amigo que sube con minijuegos y charlas; menú con una tecla que muestra a cada amigo en un circulito (mini cámara con su modelo 3D) y su nivel de amistad | Hecho |
| T-053 | Minijuegos de noche en la zona de cada amigo (fábrica con Mauri, cuartel con Tavo, FaMAF con Supra, cueva con Sosa) que suben la amistad. Hechos: armar la compu y ping pong (Sosa), globo (Tavo), cronómetro (Tomi). Ping pong: el Sosa viene corriendo a la mesa antes de invitarte. Cronómetro y globo en escena 3D (mesa con dos botones y tu mano; el Tavo va al inflador y después vos). Hechos también (en revisión): baile con el Mauri (con "Hollywood Swinging", pasos al ritmo y cámara girando como el boliche del San Andreas) y pool con el Supra (lisas y rayadas, cinemática de cada turno: el que tira camina a la blanca; en tu turno la cámara va atrás del taco); los minijuegos se juegan de día o de noche. Hecho también (en revisión): disparos con el Supra, un todos contra todos en primera persona en el sitio A del Mirage (vos, Supra, Sosa, Tavo, Tomi, Mauri, Moya y Pablo), 1 minuto, Glock/AK-47/AWP con mira, cabeza mata de una, marcador con fotos y kills, elegís arma al morir; se juega en la compu del Counter de la FaMAF. Detalle del baile y el pool: (un círculo; cuando pasa la A tocás A, igual W, S, D, como el baile del boliche del GTA San Andreas; se ve al Mauri y a tu personaje bailando) y con el Supra disparos (gana el que más atina) y pool (mesa en 3D, los dos con el taco; al apuntar y tirar se ve el golpe y cómo van las bolas). Más adelante: compu más complicada | En revisión |
| T-054 | Easter egg del depto de Pablo: olor en su puerta después de que desaparece Moya; si le contás al Sosa y tenés amistad alta, te da el Flipper Zero para entrar; puede abrir un final secreto (sabés de antemano que fue Pablo). Al terminar el diálogo del olor, la vista gira de golpe y Pablo está atrás: "Uy, primo, estaba volviendo a mi casa, ¿todo bien?" (raro, pero no dice nada). Adentro: caminás, ves al Moya en cruz con sangre y velas, unos segundos en silencio, te das vuelta solo hacia la puerta (cerrada) y se escuchan pasos sin texto; tenés 8 segundos para esconderte. Desde el escondite se ve por dónde pasa Pablo; un solo escondite sirve, en los otros Pablo te encuentra con suspenso (requiere mejorar el depto de Pablo) | Pendiente |
