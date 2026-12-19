# T-017: Accesorios en la cabeza (gorra y anteojos)

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo` (lote de personajes)

## Qué
Gorra y anteojos 3D que se pegan a la cabeza de cualquier `Npc`, igual que la peluca de Mauri.

## Cómo
- `src/entities/npc/accesorios/gorra.tscn` + `gorra.gd` (`@tool`): copa sobre la cabeza del maniquí y visera, armadas por código con UV fija; `@export` de textura, tamaño, altura del borde adelante/atrás, largo, ancho e inclinación de la visera.
- `src/entities/npc/accesorios/anteojos.tscn` + `anteojos.gd` (`@tool`, `CSGCombiner3D`): marcos, puente y patillas que siguen la curva de la cabeza. Por defecto van a la altura de los ojos de las caras estilo PES; `lens_offset` (medio espacio entre ojos de la foto / escala) y `lens_size` se ajustan por personaje.
- Se pegan con un `BoneAttachment3D` (hueso `Head`, esqueleto externo) en la instancia del nivel; cada instancia ajusta sus `@export`. `npc.tscn` no cambia.
- Textura de la gorra Yeezy Gap: `tools/pintado/accesorios/gorra_gap.py` toma la foto de frente `assets/textures/personajes/referencias/gorra_gap_frente.png` y la proyecta sobre la copa y la visera → `assets/textures/personajes/accesorios/gorra_gap.png`. La visera se curva hacia abajo a los costados (`visor_curve`).

## Criterios de aceptación
- [x] Supra tiene la gorra puesta, siguiendo la cabeza; la visera mira para adelante y no tapa los ojos.
- [x] Cambiar en el inspector los valores de `Gorra` cambia la gorra en el editor.

## Fuera de alcance
- Anteojos en Fran y Tomi: se sacaron por decisión del usuario; `anteojos.tscn` queda disponible.
- Accesorios como `@export` del `Npc` (por ahora se agregan en el nivel).
