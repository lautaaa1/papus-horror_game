# T-022: Moldes de pantalón y zapatillas

**Estado:** En revisión
**Tipo:** refactor
**Rama:** `feature/T-022-moldes-pantalon-zapatillas`

## Qué
Pasar a `tools/pintado/comun.py` el corte del pantalón/short (cintura y largo) y de las zapatillas (caña y suela) que hoy está repetido en `ropa/pablo.py` y `ropa/mauri.py`. Cada personaje sigue eligiendo sus colores y sus detalles (las rayas del pantalón de Pablo). Las texturas de Pablo y Mauri tienen que salir idénticas.

## Para qué / Cuándo
Que T-015 a T-019 (Tavo, Moya, Supra, Fran) usen los mismos moldes de pantalón, short y zapatillas sin copiar las máscaras. Es una herramienta externa: no cambia nada dentro de Godot.

## Cómo
- `comun.py`: constantes con nombre para los cortes del maniquí (`CINTURA` = borde de abajo de la remera, `PANTALON_ABAJO` = arriba de la zapatilla, `SHORT_ABAJO`, `ZAPATILLA_ARRIBA`, `SUELA_ARRIBA`) y dos funciones que solo calculan máscaras, sin colores:
  - `molde_pantalon(lz, abajo)` → piel cubierta entre `abajo` y la cintura, sin pisar `lz.shirt`. Sirve para pantalón largo (`PANTALON_ABAJO`) y short (`SHORT_ABAJO`).
  - `molde_zapatillas(lz)` → devuelve `zapatilla` y `suela`.
- `ropa/pablo.py` y `ropa/mauri.py`: `_pantalon`, `_short` y `_zapatillas` usan los moldes y pintan con sus colores. Las rayas de Pablo siguen en `pablo.py`.
- Verificación: generar `pablo.png` y `mauri.png` con el código viejo y el nuevo (misma foto y posmap 2048) y comparar píxel a píxel contra los `.png` del proyecto.

## Criterios de aceptación
- [x] `pintar.py pablo ...` y `pintar.py mauri ...` dan 0 píxeles distintos respecto de las texturas de antes del cambio. Verificado con posmap 2048: el código viejo reproduce exacto los `.png` del proyecto y el nuevo da 0 píxeles distintos.
- [x] Los cortes de pantalón/short y zapatillas están una sola vez, en `comun.py`; ni `pablo.py` ni `mauri.py` repiten los valores de cintura, largo, caña o suela.
- [x] `comun.py` sigue sin datos propios de un personaje (ni colores ni detalles como las rayas).
- [x] `pablo.png` y `mauri.png` en `assets/textures/personajes/` no cambian.

## Fuera de alcance
- Tipos de pantalón nuevos (baggy, chupín, roturas), que se harán con los personajes que los necesiten.
- Cambios al maniquí, a `posmap.py` o a Godot.
