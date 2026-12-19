# T-023: Formas del cuerpo en el maniquí (baggy y gordito)

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo` (lote de personajes)

## Qué
Moldes de forma 3D para el maniquí base: piernas anchas para jean baggy (largo y short) y torso más ancho para Tomi. Son blend shapes del mismo `maniqui.glb`, así que la UV, el esqueleto y las texturas de Pablo y Mauri no cambian.

## Para qué / Cuándo
Que el baggy de Tavo y Supra se vea en la silueta y no solo pintado, y que Tomi sea "más gordito". Cualquier NPC futuro puede usar las mismas formas.

## Cómo
- `tools/maniqui/formas.py`: lee `maniqui.glb` y le agrega tres formas: `Baggy` (pierna ancha hasta la zapatilla), `BaggyShort` (ancha hasta abajo de la rodilla, después vuelve a la pantorrilla) y `Gordito` (panza y torso). Se corre una vez después de `crear_maniqui.py`.
- `npc.gd`: `@export var body_shapes: Dictionary[StringName, float]`; en `_ready` aplica cada forma con `set_blend_shape_value`. Avisa con `push_warning` si el nombre no existe.
- `comun.py`: `SHORT_BAGGY_ABAJO` (largo del short baggy, va con el dobladillo de `BaggyShort`), `molde_remera` con largo de manga y borde de abajo opcionales (buzo, campera), `sin_remera`, `proyectar_frente` (estampas de frente) y `pintar_jean` (trama, grano, desgaste, costura lateral y dobladillo).
- `ropa/mauri.py` usa `proyectar_frente` para la estampa de Kanye.

## Criterios de aceptación
- [x] `maniqui.glb` tiene las formas `Baggy`, `BaggyShort` y `Gordito`; en 0 el cuerpo es el de siempre.
- [x] `pintar.py pablo` y `pintar.py mauri` dan 0 píxeles distintos respecto de las texturas del proyecto.
- [x] En Godot, un `Npc` con `body_shapes = {Baggy: 1}` muestra las piernas anchas y sigue animándose con el mismo esqueleto.

## Fuera de alcance
- Textura de jean sacada de una foto (los sitios de texturas libres no son accesibles desde acá; es procedural).
- Formas para otras prendas (capucha 3D, campera con volumen).
