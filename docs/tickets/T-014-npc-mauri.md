# T-014: NPC Mauri

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-014-npc-mauri`

## Qué
Mauri como instancia de `Npc` en el hall de planta baja: cara de su foto, remera blanca con la cara de Kanye estampada, short marrón, piernas a la vista, zapatillas de cuero y 1,65 m. Además lleva una peluca de rulos hecha con pelotitas 3D sobre la cabeza, para que los rulos se noten de lejos.

## Para qué / Cuándo
Segundo amigo del grupo después de Pablo (Etapa 2). Valida que el pintado reutilizable (T-013) sirve para otro personaje con un config y una función de ropa.

## Cómo
- `tools/pintado/personajes/mauri.json`: datos de `fotos/mauri.png` (248×206 px), medidos igual que en `pablo.json`.
- `tools/pintado/ropa/mauri.py`: remera blanca con la foto de Kanye proyectada de frente en el pecho (`assets/textures/personajes/estampas/kanye.jpg`), short marrón hasta arriba de la rodilla (debajo queda piel), zapatillas de cuero blancas.
- Textura generada: `assets/textures/personajes/mauri.png` (`pintar.py mauri ...`).
- Peluca: `src/entities/npc/accesorios/peluca_rulos.tscn` + `peluca_rulos.gd` (`@tool`, `MultiMeshInstance3D`). Reparte pelotitas sobre la cabeza del maniquí (espiral de Fibonacci) por encima de la línea del pelo y no tapa la cara. Radio, cantidad, línea del pelo, variación de tamaño y semilla son `@export`, así que se ajustan desde el inspector y se ven en el editor. El color sale del pelo de la foto.
- La peluca se pega en la instancia `Mauri` de `planta_baja.tscn` con un `BoneAttachment3D` (hueso `Head`, esqueleto externo `Modelo/Esqueleto/Skeleton3D`), así sigue la cabeza y la escala de la altura. `npc.tscn` y `npc.gd` no cambian.
- Instancia `Mauri` en `src/levels/torres/planta_baja.tscn`, del lado opuesto a Pablo, mirando a la entrada, `height_m = 1.65`, sin diálogo.

## Criterios de aceptación
- [x] `python tools/pintado/pintar.py mauri <posmap.npz> assets/textures/personajes/fotos/mauri.png assets/textures/personajes/mauri.png` corre sin errores.
- [x] En Godot, Mauri aparece en el hall de planta baja, mide 1,65 m (la instancia de Pablo está en 1,60 m, así que se ve apenas más alto) y el jugador no lo atraviesa.
- [x] La cara se ve centrada, derecha, sin espejar, con ojos, nariz y boca donde corresponden y sin costuras nuevas.
- [x] La cabeza tiene una peluca de pelotitas oscuras arriba, a los costados y atrás; la cara queda libre y no hay pelotitas flotando ni metidas dentro de la cara.
- [x] Cambiar en el inspector el radio o la cantidad de rulos de `PelucaRulos` cambia la peluca en el editor.
- [x] Remera blanca con la cara de Kanye en el pecho, derecha y sin espejar, short marrón, piernas con piel debajo del short y zapatillas blancas.
- [x] Pablo se ve igual que antes (su textura no cambia). Verificado: `pintar.py pablo` da 0 píxeles distintos y `pablo.png` no se tocó.

## Fuera de alcance
- Sistema genérico de accesorios en `Npc` (gorra, anteojos, peluca como `@export`): sigue siendo T-017.
- Diálogos de Mauri, su risa en mayúsculas, animaciones, IA.
- Sacar a una función común las máscaras de remera y pantalón que se repiten entre personajes.
