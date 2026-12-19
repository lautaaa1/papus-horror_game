# T-018: NPC Supra

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo` (lote de personajes)

## Qué
Supra en el hall: cara de su foto con ojeras marcadas, buzo azul con capucha (como en la foto), jean baggy largo con las piernas anchas, zapatillas negras, gorra Yeezy Gap con llamas, 1,74 m.

## Cómo
- `personajes/supra.json` (foto nueva `fotos/supra.jpg`, cara estilo PES con `recorte`) y `ropa/supra.py`: ojeras suaves debajo de cada ojo, buzo con `molde_remera(MANGA_LARGA_LARGO)` (puños, borde, capucha atrás, cordones y bolsillo canguro pintados), `pintar_jean` hasta la zapatilla.
- Textura: `assets/textures/personajes/supra.png`. Instancia `Supra` con `body_shapes = {Baggy: 1}`, `height_m = 1.74` y la gorra de T-017.

## Criterios de aceptación
- [x] `pintar.py supra` corre sin errores.
- [x] En Godot: 1,74 m, ojeras visibles sin parecer golpes, buzo azul de manga larga, jean ancho, gorra puesta.

## Fuera de alcance
- Capucha en 3D, apuntes, ":v".
