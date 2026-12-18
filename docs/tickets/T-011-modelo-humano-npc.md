# T-011: Modelo humano base para NPCs

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-011-modelo-humano-npc`

## Qué
Reemplazar el cuerpo de formas simples del `Npc` por un modelo humano low-poly con esqueleto (Quaternius, Universal Base Characters, CC0), manteniendo la cabeza con la cara estilo PES de T-006.

## Para qué / Cuándo
Que los NPCs tengan forma humana como en Fear to Fathom. Base para animaciones futuras (caminar, perseguir en el boliche).

## Cómo
- Importar un modelo masculino "Regular" en `.glTF` a `assets/models/personajes/base/`.
- `npc.tscn` instancia el modelo como cuerpo; se borran las formas simples.
- La cabeza con `face_texture` se mantiene: reemplaza o se pega a la cabeza del modelo (según su UV), alineada al hueso del cuello.
- Ropa de Pablo con colores/materiales simples sobre el modelo (remera de River, pantalón negro, zapatillas blancas y verdes).
- La colisión (capa 4 `npc`) se ajusta a la altura del modelo.

## Criterios de aceptación
- [ ] Pablo en el hall tiene proporciones humanas (hombros, brazos, manos, piernas) como el modelo base.
- [ ] Su cara estilo PES se ve sobre la cabeza, sin huecos ni costuras con el cuello.
- [ ] Colores de ropa reconocibles como los de Pablo.
- [ ] El jugador sigue chocando con él sin atravesarlo.

## Fuera de alcance
- Animaciones (ni siquiera idle), pelo 3D, ropa modelada, el resto de los amigos.
