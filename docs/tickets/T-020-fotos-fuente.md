# T-020: Fotos fuente de los personajes

**Estado:** En revisión
**Tipo:** assets
**Rama:** `feature/T-020-fotos-fuente`

## Qué
Las fotos de las caras de los personajes pasan a vivir en el proyecto, en `assets/textures/personajes/fotos/<nombre>.png`. Se rehace el recorte de la cara: se recalibra `tools/pintado/personajes/pablo.json` para la foto nueva de Pablo (`fotos/pablo.png`, 129×146 px), porque la foto con la que se midió en T-013 no está en el repo y tiene otro encuadre.

## Para qué / Cuándo
Que `pintar.py` se pueda correr de nuevo con una foto que está en el repo, sin depender de archivos sueltos fuera del proyecto. Deja armado el lugar y el procedimiento para las fotos de T-014 a T-019. Es una herramienta externa: dentro de Godot solo cambia la textura de Pablo.

## Cómo
- `assets/textures/personajes/fotos/`: una foto por personaje, `<nombre>.png`, recortada a la cabeza (pelo, cara y algo de cuello), de frente.
- `tools/pintado/personajes/pablo.json`: se verificó contra `fotos/pablo.png` (es la misma foto que se usó en T-013) y los números ya coinciden; no se cambia.
- `pintar.py`: el docstring indica que la foto va en `fotos/<personaje>.png`.
- Se regenera `assets/textures/personajes/pablo.png` con la foto nueva.

## Criterios de aceptación
- [x] `fotos/pablo.png` está en el repo.
- [x] `python tools/pintado/pintar.py pablo <posmap.npz> assets/textures/personajes/fotos/pablo.png assets/textures/personajes/pablo.png` corre sin errores.
- [x] En Godot, la cara de Pablo se ve centrada, derecha, sin espejar, a la escala de la cabeza (ojos, nariz y boca donde corresponden), con el pelo cortando bien en la frente y sin costuras nuevas.
- [x] El resto de Pablo (River, pantalón, zapatillas) queda igual que en T-013.
- [x] `comun.py`, `ropa/pablo.py` y `pablo.json` no cambian.

## Fuera de alcance
- Las fotos y configs de los otros amigos (van con T-014 a T-019).
- Una herramienta que encuentre las coordenadas de la foto sola.
- Borrar `assets/textures/caras/pablo.png` (resto de T-006): se propone como ticket aparte si ya no se usa.
