# T-016: NPC Moya

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-015-npc-tavo` (lote de personajes)

## Qué
Moya en el hall de planta baja: cara de su foto, remera negra con "I LOVE RACING / AND VALEN" en celeste, chupín de jean roto, zapatillas negras, 1,68 m.

## Cómo
- `personajes/moya.json` (foto nueva `fotos/moya.png`, cara estilo PES con `recorte`, pelo con `pelo_color`) y `ropa/moya.py`: remera con `molde_remera`, texto armado por código y proyectado con `proyectar_frente`, jean con `pintar_jean` y roturas en muslos y rodillas (piel con hilos blancos).
- Textura: `assets/textures/personajes/moya.png`. Instancia `Moya`, `height_m = 1.68`, sin formas (chupín = pierna base).

## Criterios de aceptación
- [x] `pintar.py moya` corre sin errores.
- [x] En Godot: 1,68 m, texto legible y sin espejar, roturas en el jean, zapatillas negras.

## Fuera de alcance
- La moto 110, diálogos, risa.
