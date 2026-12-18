# T-003: Sistema de interacción

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-003-interaccion`

## Qué
El jugador mira un objeto interactuable y aprieta E para usarlo. Mientras lo mira, aparece un aviso en pantalla.

## Para qué / Cuándo
Base para agarrar cajas (día 1), usar el ascensor, la cama, el celular y hablar con NPCs.

## Cómo
- Acción `interact` en la tecla E (tecla física).
- `RayCast3D` en la cámara del jugador, corto (~2 m), que solo detecta la capa nueva `interactuable` (registrarla en `docs/design/collision_layers.md`).
- Componente reutilizable en `src/systems/interaction/` (ej. `Interactable`) con señal `interacted` y texto del aviso por `@export`.
- HUD en `src/ui/`: punto de mira y texto del aviso. Solo muestra lo que le manda el sistema, sin lógica.
- Objeto de prueba en `nivel_prueba.tscn` que reacciona visiblemente al interactuar (ej. cambia de color).

## Criterios de aceptación
- [x] Al mirar el objeto de prueba a menos de ~2 m aparece el aviso; al dejar de mirarlo desaparece.
- [x] Con E el objeto reacciona; fuera de rango o sin mirarlo, E no hace nada.
- [x] La pared y la caja no muestran aviso.
- [x] Capa `interactuable` documentada.

## Fuera de alcance
- Agarrar/cargar objetos, diálogos, inventario, sonidos.
