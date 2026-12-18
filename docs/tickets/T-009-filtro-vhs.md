# T-009: Filtro VHS (shader de post-procesado)

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-009-filtro-vhs`

## Qué
Un filtro de pantalla completa estilo cinta VHS sobre la imagen 3D: baja resolución, aberración cromática, scanlines, ruido, temblor horizontal, banda de tracking que baja por la pantalla, desaturación y viñeta.

## Para qué / Cuándo
Es parte del estilo visual del juego (Fear to Fathom, ver `docs/story/historia.md` → Concepto). Está activo siempre, en todos los niveles, desde que arranca el juego.

## Cómo
- **Shader** `assets/shaders/vhs.gdshader` (`canvas_item`, lee la pantalla con `hint_screen_texture`). Todos los efectos son `uniform` con `hint_range`.
- **Material** `assets/materials/vhs_material.tres` (`ShaderMaterial`) con los valores por defecto: se tunea desde el inspector sin tocar el shader.
- **Escena** `src/systems/post_process/vhs_filter.tscn`: `CanvasLayer` (`layer = 0`) con un `ColorRect` a pantalla completa que usa el material y no captura el mouse.
- Se instancia una vez en `main.tscn`. Va en la capa 0 para quedar debajo del HUD (capa 1) y del cuadro de diálogo (capa 2): el filtro afecta solo al mundo 3D y los textos se leen bien.
- Sin script: no hay lógica.

## Criterios de aceptación
- [x] Al correr el juego, la imagen 3D se ve pixelada, con scanlines, ruido, bordes de color separados y viñeta.
- [x] Una banda de distorsión baja lentamente por la pantalla, en loop.
- [x] La mira, el aviso de "E" y el cuadro de diálogo se ven nítidos, sin filtro.
- [x] El mouse y los clics de las opciones de diálogo funcionan igual que antes.
- [x] Cambiar un valor en `vhs_material.tres` cambia el efecto sin tocar código.
- [x] Ocultar el nodo `VhsFilter` (ojo en el árbol) deja la imagen limpia.

## Fuera de alcance
- Opción en un menú para prender/apagar el filtro o ajustar la intensidad.
- Efectos dinámicos según el juego (más glitch cuando aparece Pablo, en "La pesadilla", etc.).
- Sello de fecha/hora "REC" tipo cámara.
- Audio de cinta.
- Filtrar también la UI.
