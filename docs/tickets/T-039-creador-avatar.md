# T-039: Creador de avatar

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-039-creador-avatar`

## Qué
Pantalla al arrancar el juego para crear el personaje del jugador: nombre, piel, pelo (estilo y color), color de ojos, prenda de arriba (remera o buzo) y su color, prenda de abajo (jogging, jean baggy o short) y su color, zapatillas y contextura (flaco o gordito). Vista previa 3D girando que cambia en vivo, botón "Al azar" y "Empezar".

## Para qué / Cuándo
Es lo primero que ve el jugador. El nombre se va a usar en los diálogos (T-044) y el avatar se guarda con T-041.

## Cómo
- `tools/pintado/avatar.py` genera sobre el `posmap` del maniquí dos mapas: `avatar_regiones.png` (cada parte con un número: piel, pelo corto/largo, ojos, iris, pupila, cejas, boca, remera, manga, antebrazo, pantalón arriba/abajo, zapatilla, suela) y `avatar_detalle.png` (sombras y trama de jean). Importados sin compresión ni mipmaps para no mezclar los números.
- `src/entities/avatar/avatar.gdshader` pinta cada región con el color elegido: rapado = pelo mezclado con piel, buzo = antebrazos de color, short = piernas de piel, jean = trama.
- `AvatarData` (`Resource`) guarda las elecciones; `AvatarOpciones` (`avatar_opciones.tres`) tiene las paletas de colores.
- `Avatar` (`avatar.tscn`): maniquí con el shader, brazos abajo como los NPCs, peluca de rulos y gorra en la cabeza; `apply(data)` actualiza colores, accesorios y formas (Baggy para el jean, Gordito).
- `CreadorAvatar` (`src/ui/creador_avatar/`): `CanvasLayer` con la vista previa en un `SubViewport` y un `SelectorOpcion` reutilizable por opción. Solo muestra y emite `avatar_confirmed(data)`.
- `main`: al arrancar muestra el creador con los controles del jugador apagados; al confirmar guarda `avatar` y devuelve el control. `show_avatar_creator` (export) permite saltearlo para probar zonas.

## Criterios de aceptación
- [x] Al dar F5 aparece el creador con el maniquí girando.
- [x] Cada opción cambia la vista previa en el momento.
- [x] "Empezar" está deshabilitado hasta escribir un nombre.
- [x] Al confirmar desaparece la pantalla y se puede jugar normalmente.
- [x] Con `show_avatar_creator` en falso, el juego arranca directo.

## Fuera de alcance
- Usar el nombre en los diálogos (T-044) y guardar el avatar (T-041).
- Ver el avatar en primera persona o en espejos.
- Altura del avatar, más peinados o estampas.
