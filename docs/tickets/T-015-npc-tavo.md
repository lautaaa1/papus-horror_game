# T-015: NPC Tavo

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo`

## Qué
Tavo en el hall de planta baja: cara de su foto, en cuero, short de jean baggy con las piernas anchas, zapatillas negras, 1,74 m.

## Cómo
- `tools/pintado/personajes/tavo.json` y `tools/pintado/ropa/tavo.py` (`sin_remera`, `pintar_jean` hasta `SHORT_BAGGY_ABAJO`, zapatillas negras).
- Textura: `assets/textures/personajes/tavo.png`.
- Instancia `Tavo` en `planta_baja.tscn` con `body_shapes = {BaggyShort: 1}` y `height_m = 1.74`.

## Criterios de aceptación
- [x] `pintar.py tavo ... fotos/tavo.png ... tavo.png` corre sin errores.
- [x] En Godot: 1,74 m, cara centrada, torso con piel, short de jean ancho a la rodilla, zapatillas negras.

## Fuera de alcance
- Diálogos, animaciones, IA.
