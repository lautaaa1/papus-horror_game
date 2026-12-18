# T-013: Pintado de personajes reutilizable

**Estado:** En revisión
**Tipo:** refactor
**Rama:** `feature/T-013-pintado-reutilizable`

## Qué
Dividir `tools/paint_pablo.py` en dos partes: una común a todos los personajes (cara de la foto, piel, pelo, relleno de costuras) y la ropa de cada personaje por separado. Los datos de la foto que hoy son números fijos en el código pasan a un archivo de config por personaje. La textura de Pablo tiene que salir igual que ahora.

## Para qué / Cuándo
Que T-014 a T-019 (Mauri, Tavo, Moya, Supra, Fran) se reduzcan a escribir un config y una función de ropa, sin copiar y pegar la parte de la cabeza. Es una herramienta externa: no cambia nada dentro de Godot.

## Cómo
- `tools/pintado/comun.py`: carga del posmap y de la foto, color de piel y de pelo sacados de la foto, pelo pintado en la cabeza, cara proyectada de frente, la función `paint(mask, color, alpha)` y la extensión de bordes de las islas UV. Expone las máscaras base (`cov`, `head`, coordenadas `X/Y/Z`) para que la ropa las use.
- `tools/pintado/personajes/pablo.json`: datos de la foto (centro de la cara, tope del pelo, escala foto→modelo, zona de muestreo del pelo, elipse de la piel, elipse de la cara, línea del pelo).
- `tools/pintado/ropa/pablo.py`: remera de River, pantalón con rayas y zapatillas Gola; usa lo que expone `comun.py`.
- `tools/pintado/pintar.py`: punto de entrada. Uso: `python tools/pintado/pintar.py <personaje> <posmap.npz> <foto.png> <salida.png>`; lee `personajes/<personaje>.json` y llama a `ropa/<personaje>.py`.
- Las medidas del maniquí (`HEAD_C`, `HEAD_R`, `HEAD_TOP`) son de la base, no de la foto: quedan como constantes en `comun.py`.
- Se borra `tools/paint_pablo.py` y se actualizan las referencias que lo nombren en `docs/`.

## Criterios de aceptación
- [x] `pintar.py pablo ...` genera un `pablo.png` idéntico al actual (diferencia de píxeles 0, o como mucho de ±1 por redondeo). Verificado: con la misma foto, el script viejo y el nuevo dan 0 píxeles distintos.
- [ ] En Godot, Pablo se ve igual que en T-012: cara, pelo, River, pantalón y zapatillas, sin costuras nuevas.
- [x] `comun.py` no tiene ningún dato propio de Pablo (ni colores de ropa ni coordenadas de su foto).
- [x] Los números de la foto de Pablo están todos en `pablo.json`.
- [x] `tools/paint_pablo.py` ya no existe.

## Fuera de alcance
- Los otros amigos (T-014 a T-019), accesorios (T-017), ojeras u otros retoques de cara por personaje.
- Cambios al maniquí, a `posmap.py` o a la escena `npc.tscn`.
- Una interfaz o automatización para encontrar las coordenadas de la foto.
