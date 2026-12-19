# T-019: NPC Fran

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo` (lote de personajes)

## Qué
Fran en el hall: cara de su foto, remera de Boca, short negro, zapatillas negras, 1,71 m (sin anteojos).

## Cómo
- `personajes/fran.json` (cara estilo PES con `recorte`) y `ropa/fran.py`: remera azul con la banda amarilla dando la vuelta y el frente de `assets/textures/personajes/estampas/boca.png` proyectado en el pecho; short negro con `molde_pantalon(SHORT_ABAJO)`.
- Textura: `assets/textures/personajes/fran.png`. Instancia `Fran`, `height_m = 1.71`.

## Criterios de aceptación
- [x] `pintar.py fran` corre sin errores.
- [x] En Godot: 1,71 m, camiseta de Boca derecha y sin espejar, short negro.

## Fuera de alcance
- El Golem, diálogos.
