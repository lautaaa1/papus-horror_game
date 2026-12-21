# T-050: Lista de tareas con TAB

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-050-T-051-dia2`

## Qué
Mantener TAB muestra arriba a la izquierda el día, sus tareas ([x] hechas, con progreso como "3/5"), la llamada de Discord si esa noche hay, e "Ir a dormir" cuando ya está todo.

## Cómo
- `TareaData` (`id`, `texto`, `aviso_cama`) en `DayData.tareas`; `DayData.mensaje_inicio` para un diálogo al empezar el día.
- `TareaNivel` (base de `Mudanza` y `Juntada`): señales de diálogo, corte, progreso y `completed`.
- `main`: `_tareas_hechas` (se guarda), `_progreso`, la cama usa el `aviso_cama` de la primera tarea pendiente; al completar todas arranca la llamada.
- `src/ui/lista_tareas/`; la acción `tareas` (TAB) se agrega por código.

## Criterios de aceptación
- [ ] Día 1: TAB muestra "Subir las cajas al depto (n/5)" y se actualiza al dejar cada caja.
- [ ] Al terminar se marca [x], aparece la llamada y después "Ir a dormir".
- [ ] No se ve en el menú, en diálogos ni en cortes.
