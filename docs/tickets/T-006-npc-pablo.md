# T-006: NPC de prueba con foto en la cara (Pablo)

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-006-npc-pablo`

## Qué
Un NPC estático de Pablo parado en el hall de planta baja: cuerpo low-poly con formas simples y su foto real como cara, estilo Fear to Fathom.

## Para qué / Cuándo
Validar el look de los personajes antes de hacer al resto del grupo. Día 1: Pablo es el primero que te habla, en el ascensor de las torres.

## Cómo
- Escena reutilizable `src/entities/npc/npc.tscn` + `npc.gd` (`CharacterBody3D`, sin movimiento).
- Cuerpo con `MeshInstance3D` primitivos (cabeza, torso, brazos, piernas). Colores de la ropa de Pablo según `docs/story/historia.md`: remera de River (blanca con banda roja), pantalón deportivo negro, zapatillas blancas y verdes. Sin texturas de ropa por ahora.
- Cabeza redonda: `SphereMesh` (elipsoide low-poly) girada 180° en Y para que la costura de la textura quede atrás. `npc.gd` expone `@export var face_texture: Texture2D` y la aplica al material al arrancar, así cada amigo es una instancia con otra textura.
- Textura de cabeza estilo PES (512×256, equirectangular): solo el rostro de la foto proyectado al frente, fundido con color piel; pelo pintado arriba y atrás. En `assets/textures/caras/pablo.png`. Filtro `Nearest`.
- Colisión: capa nueva **4 `npc`**, registrada en `docs/design/collision_layers.md`; se agrega la capa 4 a la máscara del `Player` para que no lo atraviese.
- Instancia `Pablo` en `src/levels/torres/planta_baja.tscn`, en el hall cerca del ascensor, mirando hacia la entrada.

## Criterios de aceptación
- [ ] Pablo aparece parado en el hall de planta baja con proporciones humanas creíbles (~1,75 m).
- [ ] La cabeza es redonda y el rostro se ve aplicado sobre ella (sin el fondo de la foto), derecho y sin espejar.
- [ ] De costado y de atrás se ve piel y pelo, sin cortes ni costuras visibles.
- [ ] La cara recibe la luz del hall (no brilla sola en la oscuridad).
- [ ] El jugador choca contra Pablo y no lo puede atravesar ni empujar.
- [ ] Cambiar `face_texture` en el inspector cambia la cara sin tocar el script.

## Fuera de alcance
- Diálogos e interacción con E (T-007), mirar al jugador, animaciones, caminar, IA, voces.
- Modelos 3D importados (Blender) y texturas de ropa.
- El resto de los amigos como NPC.
