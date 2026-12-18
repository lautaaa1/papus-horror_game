# T-021: Moldes de ropa comunes

**Estado:** En revisión
**Tipo:** refactor
**Rama:** `feature/T-021-moldes-ropa-comunes`

## Qué
Pasar a `tools/pintado/comun.py` la forma de la remera (torso + mangas) y del cuello que hoy está copiada igual en `ropa/pablo.py` y `ropa/mauri.py`. Cada personaje sigue eligiendo sus colores y lo que pinta encima (banda de River, puños, estampa). Las texturas de Pablo y Mauri tienen que salir idénticas.

## Para qué / Cuándo
Que T-015 a T-019 (Tavo, Moya, Supra, Fran) usen el mismo molde de remera sin copiar y pegar las máscaras. Es una herramienta externa: no cambia nada dentro de Godot.

## Cómo
- `comun.py`: dos funciones nuevas que solo calculan máscaras, sin colores:
  - `molde_remera(lz)` → devuelve `torso` y `remera` (torso + mangas cortas). Los cortes del maniquí (`Y` del borde de abajo, altura y ancho de las mangas, radio del cuello) pasan a constantes con nombre.
  - `molde_cuello(lz, torso, remera)` → devuelve la franja del cuello (borde de la remera a menos de 12 mm de la piel del cuello).
- `ropa/pablo.py` y `ropa/mauri.py`: `_remera` usa los moldes y pinta con sus colores. `lz.shirt` se sigue asignando porque pantalón y short lo usan para no pisar la remera. La banda roja y los puños de Pablo siguen en `pablo.py` (los puños se marcan sobre `remera & ~torso`, que son las mangas).
- Verificación: generar `pablo.png` y `mauri.png` antes y después del cambio con la misma foto y posmap, y comparar píxel a píxel.

## Criterios de aceptación
- [x] `pintar.py pablo ...` y `pintar.py mauri ...` dan 0 píxeles distintos respecto de las texturas de antes del cambio. Verificado con posmap 2048: el código viejo reproduce exacto los `.png` del proyecto y el nuevo da 0 píxeles distintos.
- [x] La lógica de las máscaras de remera y cuello está una sola vez, en `comun.py`; ni `pablo.py` ni `mauri.py` la repiten.
- [x] `comun.py` sigue sin datos propios de un personaje (ni colores ni detalles como banda, puños o estampa).
- [x] `pablo.png` y `mauri.png` en `assets/textures/personajes/` no cambian.

## Fuera de alcance
- Moldes de pantalón, short y zapatillas (también se repiten, pero no entran en este ticket).
- Tipos de remera nuevos (musculosa, manga larga, cuero), que se harán con los personajes que los necesiten.
- Cambios al maniquí, a `posmap.py` o a Godot.
