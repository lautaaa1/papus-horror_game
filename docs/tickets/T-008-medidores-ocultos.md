# T-008: Medidores ocultos de Resentimiento y Apego

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-008-medidores-ocultos`

## Qué
Dos valores ocultos sobre la relación con Pablo, **Resentimiento** y **Apego**, que cambian cada vez que el jugador elige una opción de moño. El jugador no los ve; quedan guardados en memoria mientras dura la partida.

## Para qué / Cuándo
Son la base de los tres caminos (Burlón / Neutral / Defensor), de la reacción de Pablo y de los finales. Aplica desde el primer moño (Día 1, Discord) en adelante. Este ticket solo los hace subir y bajar; nada los lee todavía.

## Cómo
- **Datos en `Resource`** (`src/systems/meters/`):
  - `choice_effect.gd` (`ChoiceEffect`): `tag: StringName`, `resentment_delta: int`, `attachment_delta: int`.
  - `meter_rules.gd` (`MeterRules`): `effects: Array[ChoiceEffect]`, `min_value: int`, `max_value: int`, `start_resentment: int`, `start_attachment: int`.
  - `meter_rules.tres` con los valores iniciales propuestos (todos tuneables desde el inspector):

    | Tag | Resentimiento | Apego |
    |---|---|---|
    | `reir` | +10 | 0 |
    | `callar` | 0 | 0 |
    | `defender` | −10 | +10 |

    Rango 0–100, arrancan en 0. Los valores se limitan al rango.
- **Lógica** `src/systems/meters/pablo_meters.gd` (`PabloMeters`, `Node`, sin autoload, instancia única en `main.tscn` como `DialogueRunner`):
  - `@export var rules: MeterRules`.
  - `resentment: int` y `attachment: int` públicos (solo lectura por convención; se ven en el inspector remoto).
  - `apply_choice(tag: StringName) -> void`: busca el efecto del tag y aplica los deltas. Un tag sin efecto no hace nada.
  - Señal `meters_changed(resentment: int, attachment: int)`.
- **Cableado** en `main.gd`: `DialogueRunner.choice_made` → `PabloMeters.apply_choice`. El sistema de diálogos no se toca.

## Criterios de aceptación
- [x] Con el juego corriendo, en **Remote** del árbol de escenas, el nodo `PabloMeters` muestra Resentimiento y Apego en 0.
- [x] Elegir "Reírte" en el moño de Pablo sube Resentimiento en 10; Apego no cambia.
- [x] Elegir "Quedarte callado" no cambia ninguno.
- [x] Elegir "Defenderlo" baja Resentimiento en 10 (sin pasar de 0) y sube Apego en 10.
- [x] Repetir el diálogo acumula los cambios y nunca se pasa de 0–100.
- [x] Cambiar los números en `meter_rules.tres` cambia el efecto sin tocar código.
- [x] Ninguna UI muestra los medidores.

## Fuera de alcance
- Calcular el camino (Burlón / Neutral / Defensor) o "marcar como Neutral" a partir de los valores.
- Cualquier reacción de Pablo, diálogos condicionados o finales que dependan de los medidores.
- Guardar los medidores entre sesiones (sistema de guardado / "La pesadilla").
- Pablo mirando fijo antes de elegir.
- Medidores con otros amigos.
- Panel de debug visible en el juego.
