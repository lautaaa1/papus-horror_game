# T-024: NPC Tomi

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo` (lote de personajes)

## Qué
Tomi (Tomás Gómez, el del Uber) en el hall: cara de su foto nueva estilo PES (los anteojos son los de la foto), campera negra con cierre y cuello alto como en la foto, jean oscuro, zapatillas negras, 1,80 m (el más alto) y más gordito.

## Cómo
- `personajes/tomi.json` (foto `fotos/tomi.png`, `recorte`, `pelo_color`); y `ropa/tomi.py`: campera con `molde_remera(MANGA_LARGA_LARGO)`, cuello alto, puños, cierre y tirador; `pintar_jean` hasta la zapatilla.
- Textura: `assets/textures/personajes/tomi.png`. Instancia `Tomi` con `body_shapes = {Gordito: 1}` y `height_m = 1.8`.
- La ropa no estaba definida en `historia.md`: se tomó de la foto (jean y zapatillas negras son supuestos).

## Criterios de aceptación
- [x] `pintar.py tomi` corre sin errores.
- [x] En Godot: 1,80 m, más ancho de torso que el resto, campera negra con cierre, jean.

## Fuera de alcance
- El auto del Uber y el llamado desde el celular.
