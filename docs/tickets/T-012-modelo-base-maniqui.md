# T-012: Modelo base propio estilo maniquí

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-012-modelo-base-maniqui`

## Qué
Un modelo humano propio, simple, de cabeza grande y redonda y cuerpo/extremidades finas (estilo maniquí), generado por código en Blender, con esqueleto humanoide. Reemplaza al modelo de Quaternius en el `Npc`, con la cara y la ropa de Pablo.

## Para qué / Cuándo
Base única para todos los amigos: mismo cuerpo, cara estilo PES y ropa pintada por personaje. El esqueleto con nombres estándar permite usar animaciones de bibliotecas externas más adelante.

## Cómo
- `tools/maniqui/crear_maniqui.py` (Blender en modo script): arma el cuerpo con el modificador Skin, la cabeza como elipsoide, UVs (cabeza arriba en equirectangular con la cara al frente, cuerpo abajo), esqueleto con nombres del perfil humanoide de Godot (`Hips`, `Spine`, `Head`, `LeftUpperArm`...) en pose T y pesos de piel. Exporta `assets/models/personajes/base/maniqui.glb`.
- Textura de Pablo con `tools/posmap.py` + script de pintado: cara de la foto proyectada en la cabeza, pelo, remera de River, pantalón con dos rayas y zapatillas → `assets/textures/personajes/pablo.png`.
- `npc.tscn` usa `maniqui.glb`; brazos bajados con rotación de huesos (sin animación).
- `npc.gd` expone `height_m`: escala el modelo de forma uniforme (base 1,80 m) y ajusta la cápsula de colisión. Pablo: 1,60 m.
- Se borran `humano_base.glb` de Quaternius, su licencia y `tools/clean_glb.py`.

## Criterios de aceptación
- [x] Pablo tiene forma de maniquí: cabeza grande y redonda, cuerpo y extremidades finos, proporciones no musculosas.
- [x] Su cara se ve sobre la cabeza estilo PES, derecha, sin espejar, sin costuras al frente.
- [x] Ropa reconocible de Pablo (River, pantalón negro con rayas, zapatillas blancas y verdes).
- [x] Brazos al costado del cuerpo, sin deformaciones raras en hombros ni codos.
- [x] El jugador choca con él y no lo atraviesa.
- [x] Pablo mide 1,60 m (`height_m` en el inspector), el más bajo del grupo; la colisión se ajusta a esa altura.

## Fuera de alcance
- Animaciones (idle, caminar), retarget de bibliotecas, accesorios (anteojos, gorras), el resto de los amigos, variantes de físico.
