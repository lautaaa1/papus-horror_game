# Registro de decisiones

| Fecha | Decisión | Motivo |
|---|---|---|
| 2026-12-18 | Motor: Godot 4.8 (versión estándar) | Liviano, gratis, curva baja, escenas en texto editables vía Git. |
| 2026-12-18 | Lenguaje: GDScript con tipado estático | Simple de leer y aprender; integrado al editor. |
| 2026-12-18 | Física 3D: Jolt | Default en Godot 4.6+, estable y usado en juegos AAA. |
| 2026-12-18 | Renderer: Forward+ | Niebla volumétrica, sombras e iluminación global para atmósfera de terror. |
| 2026-12-18 | Tickets en Markdown en `docs/tickets/` | Versionados con el código, accesibles sin herramientas externas. |
| 2026-12-18 | Ramas: `main` estable, `dev` integración, `feature/`/`fix/` por ticket | Flujo simple para proyecto personal. |
| 2026-12-18 | Historial previo `TICKET-00X` se renombra a `T-00X`; T-001/T-002 se adaptan a `CLAUDE.md` | Unificar el setup de T-000 con `dev` sin duplicar estructura. |
| 2026-12-18 | Niveles separados de `main.tscn` en `src/levels/` | `main.tscn` solo arranca: instancia nivel y jugador. |
| 2026-12-18 | Interacción: componente `Interactable` (Area3D, capa 3) + `RayCast3D` en la cámara; `main.gd` conecta el rayo con el HUD | Cualquier objeto se vuelve interactuable agregando un hijo; el HUD no conoce la lógica. |
| 2026-12-18 | Blockout de niveles con un `CSGCombiner3D` sustractivo (bloque sólido menos ambientes y aberturas) | Paredes, piso y techo salen de una sola forma con colisión; mover un ambiente o una abertura es editar una caja. |
| 2026-12-18 | Ascensor: `AnimatableBody3D` movido con `Tween` en proceso de física; el botón solo responde con el jugador dentro de la cabina | Lleva al jugador sin temblar y evita dejar el hueco abierto mandando la cabina desde afuera. |
| 2026-12-18 | NPCs: escena única `Npc` con la cara como `QuadMesh` y la foto en `@export face_texture`; capa de colisión propia (4 `npc`) | Cada amigo es una instancia con otra foto; separar NPCs del mundo sirve para persecuciones y detección. |
| 2026-12-18 | NPCs con modelo base de Quaternius (Universal Base Characters, CC0; versión gratis = proporción Superhero). Cara, pelo y ropa pintados en una textura por personaje proyectando la foto sobre la UV del modelo | Forma humana y esqueleto listos para animar; un solo material por personaje, estilo Fear to Fathom/PES. |
| 2026-12-18 | Carpeta `tools/` (con `.gdignore`) para scripts Python que generan assets | Poder regenerar las texturas de personajes en otro chat sin perder el proceso. |
| 2026-12-18 | NPCs con modelo propio estilo maniquí generado por código en Blender (`tools/maniqui/crear_maniqui.py`), esqueleto con nombres del perfil humanoide de Godot; reemplaza a Quaternius | Proporciones simples y no musculosas, base única para todos; nombres estándar para reusar animaciones con retarget. |
| 2026-12-18 | Diálogos como árbol de `Resource` (`DialogueLine`/`DialogueChoice` en `.tres`), `DialogueRunner` como nodo en `main.tscn` (sin autoload) y `DialogueBox` solo de UI; las decisiones salen por la señal `choice_made(tag)` | Diálogos editables desde el inspector sin código; los medidores (T-008) se enganchan a una señal sin tocar el sistema. |
| 2026-12-18 | Medidores de Pablo: nodo `PabloMeters` en `main.tscn` (sin autoload) con los efectos por tag en `meter_rules.tres`; "callar" no mueve los medidores y el camino Neutral se calcula aparte | Mismo patrón que `DialogueRunner`; los números se tunean sin código y el cálculo de caminos queda para su propio ticket. |
| 2026-12-18 | Filtro VHS: shader `canvas_item` con `hint_screen_texture` en un `CanvasLayer` (capa 0) instanciado en `main.tscn`; valores en `vhs_material.tres` | Un solo nodo para todos los niveles y sin script; la UI (capas 1 y 2) queda fuera del filtro para que se lea bien. |
| 2026-12-18 | Pintado de personajes en `tools/pintado/`: `comun.py` (cabeza y costuras), datos de la foto en `personajes/<nombre>.json` y ropa en `ropa/<nombre>.py`; se corre con `pintar.py <nombre>` | Cada amigo nuevo es un JSON y una función de ropa, sin copiar la parte de la cara. |
| 2026-12-18 | Peluca de rulos de Mauri: `MultiMeshInstance3D` con `@tool` que reparte esferas sobre la cabeza del maniquí, pegada en la instancia con un `BoneAttachment3D` (hueso `Head`, esqueleto externo); `npc.tscn` no cambia | Los rulos se notan en 3D, se ajustan desde el inspector y siguen la cabeza; el sistema genérico de accesorios queda para T-017. |
| 2026-12-19 | Formas del cuerpo como blend shapes del mismo `maniqui.glb` (`tools/maniqui/formas.py`), elegidas por NPC con `body_shapes` | Baggy y gordito cambian la silueta sin otro modelo ni otra UV; las texturas existentes siguen valiendo. |
| 2026-12-19 | Accesorios de cabeza (gorra por código con `@tool`, anteojos con CSG) pegados con `BoneAttachment3D` en el nivel | Mismo patrón que la peluca de Mauri; cada accesorio se ajusta desde el inspector. |
| 2026-12-19 | Personajes en lote (T-015 a T-019, T-023, T-024) en una sola rama, un commit por ticket | Pedido del usuario para avanzar más rápido: revisa todos juntos y se aceptan de una. |
| 2026-12-19 | Imágenes sueltas ordenadas: estampas en `assets/textures/personajes/estampas/`, referencias en `.../referencias/`, murales en `assets/textures/murales/` | Reemplaza la carpeta `MAS COSAS`; cada imagen queda donde se usa. |
| 2026-12-19 | Caras estilo PES (campo `recorte` del JSON): fuera del óvalo de la cara la foto pasa a piel, la cara se estira a todo el frente con los ojos a 1,67 m y el pelo se pinta encima. Pablo, Mauri y Tavo siguen con el modo anterior | Cara grande que llena la cabeza sin fondo de la foto; los anteojos 3D quedan alineados solos. |
| 2026-12-19 | Mapa en zonas separadas (un nivel por zona) unidas por el Uber de Tomi, con las torres como hub; datos de cada zona en `ZoneData` (`.tres`) | La historia ya plantea viajar eligiendo destino; niveles chicos que se prueban solos con F5 y se construyen de a uno. |
| 2026-12-19 | Torres de 4 niveles (PB, 1° Pablo, 2° vecinos, 3° tu depto) con un `piso.tscn` reutilizable | Pablo abajo para cruzarte en el ascensor; agregar pisos es instanciar una subescena. |
