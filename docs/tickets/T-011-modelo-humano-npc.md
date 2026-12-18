# T-011: Modelo humano base para NPCs

**Estado:** Cancelado — reemplazado por T-012 (el cuerpo "Superhero" queda demasiado musculoso; se hace un modelo propio)
**Tipo:** feature
**Rama:** `feature/T-011-modelo-humano-npc`

## Qué
Reemplazar el cuerpo de formas simples del `Npc` por un modelo humano low-poly con esqueleto (Quaternius, Universal Base Characters, CC0), manteniendo la cabeza con la cara estilo PES de T-006.

## Para qué / Cuándo
Que los NPCs tengan forma humana como en Fear to Fathom. Base para animaciones futuras (caminar, perseguir en el boliche).

## Cómo
- Modelo `Superhero_Male` (la versión gratis solo trae proporción Superhero) limpio con `tools/clean_glb.py`: sin ojos/cejas 3D ni materiales → `assets/models/personajes/base/humano_base.glb` (+ `LICENSE.txt`).
- `npc.tscn` instancia el modelo; brazos bajados con rotaciones de hueso (`upperarm_l/r`) guardadas en la escena, sin animación.
- Textura por personaje estilo PES: `tools/posmap.py` calcula la posición 3D de cada píxel de la UV; `tools/paint_pablo.py` proyecta el rostro de la foto sobre la cara del modelo y pinta pelo, remera de River, pantalón con dos rayas y zapatillas → `assets/textures/personajes/pablo.png` (1024×1024).
- `npc.gd`: `@export character_texture` y `@export body_mesh`; aplica la textura al material del cuerpo.
- Colisión (capa 4 `npc`) ajustada a 1,81 m.

## Criterios de aceptación
- [ ] Pablo en el hall tiene proporciones humanas (hombros, brazos, manos, piernas) como el modelo base.
- [ ] Su cara estilo PES se ve sobre la cabeza, sin huecos ni costuras con el cuello.
- [ ] Colores de ropa reconocibles como los de Pablo.
- [ ] El jugador sigue chocando con él sin atravesarlo.

## Fuera de alcance
- Animaciones (ni siquiera idle), pelo 3D, ropa modelada, el resto de los amigos.
