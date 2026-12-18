# T-007: Sistema de diálogos con decisiones

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-007-dialogos`

## Qué
Hablar con un NPC mirándolo y apretando E: se abre una caja de diálogo con el nombre de quien habla y su línea; se avanza con E/clic. Algunas líneas terminan en opciones (hasta 3) que el jugador elige con el mouse, y cada opción lleva a una rama distinta. Diálogo de prueba: el primer moño de Pablo.

## Para qué / Cuándo
Base de todas las charlas del juego y de los momentos de decisión de los moños (Reírte / Quedarte callado / Defenderlo). Día 1 en adelante. Los medidores de Resentimiento y Apego (T-008) se van a enganchar a la señal de la decisión elegida.

## Cómo
- **Datos en `Resource`** (`src/systems/dialogue/`):
  - `dialogue_line.gd` (`DialogueLine`): `speaker: String`, `text: String` (multilínea), `voice: AudioStream` (opcional, todavía no se reproduce), `next: DialogueLine`, `choices: Array[DialogueChoice]`. Si tiene opciones, se ignora `next`; si no tiene ni opciones ni `next`, el diálogo termina.
  - `dialogue_choice.gd` (`DialogueChoice`): `text: String`, `tag: StringName` (ej. `&"reir"`, `&"callar"`, `&"defender"`; vacío si no es moño), `next: DialogueLine`.
  - Los diálogos se arman como `.tres` con sub-recursos anidados, editables desde el inspector.
- **Lógica** `src/systems/dialogue/dialogue_runner.gd` (`DialogueRunner`, `Node`, sin autoload): `start(line)`, `advance()`, `choose(index)`. Señales: `line_shown(line: DialogueLine)`, `choice_made(tag: StringName)`, `dialogue_started`, `dialogue_finished`. Instancia única en `main.tscn`.
- **UI** `src/ui/dialogue/dialogue_box.tscn` + `.gd` (`DialogueBox`): panel abajo con nombre + texto y botones de opción. Solo muestra datos y emite `advance_requested` y `choice_selected(index)`; no conoce reglas.
- **NPC:** `npc.tscn` suma un hijo `Interactable` (prompt "Hablar"); `npc.gd` expone `@export var dialogue: DialogueLine` y emite `talk_requested(dialogue)` al interactuar. Los NPC entran al grupo `npcs`.
- **Jugador:** `player.gd` suma `set_controls_enabled(enabled: bool)`: durante el diálogo no camina, no mira ni interactúa, y el mouse queda visible para elegir.
- **Cableado** en `main.gd`: NPCs del grupo `npcs` → `DialogueRunner.start`; runner ↔ `DialogueBox`; `dialogue_started/finished` → controles del jugador y prompt del HUD.
- **Contenido de prueba:** `assets/dialogos/pablo/dia1_primer_mono.tres` asignado a Pablo en `planta_baja.tscn`: saludo → moño → silencio → Mauri "JAJAJAJA" → 3 opciones → una respuesta de Pablo distinta por opción.

## Criterios de aceptación
- [x] Mirando a Pablo aparece "[E] Hablar"; con E se abre la caja de diálogo con su nombre y la primera línea.
- [x] Mientras dura el diálogo el jugador no se mueve ni gira la cámara, y no aparece el prompt de interacción.
- [x] E o clic izquierdo pasan a la línea siguiente; en las líneas con opciones solo se avanza eligiendo una.
- [x] Las 3 opciones del moño llevan cada una a una respuesta distinta de Pablo.
- [x] Al elegir, `DialogueRunner` emite `choice_made` con el tag de la opción (`reir`, `callar` o `defender`).
- [x] Al terminar, la caja se cierra, el mouse vuelve a estar capturado y el jugador recupera el control; se puede volver a hablar con Pablo.
- [x] Cambiar el `.tres` asignado al NPC cambia el diálogo sin tocar código.

## Fuera de alcance
- Medidores de Resentimiento y Apego y cualquier efecto de la decisión (T-008).
- Reproducir las voces (el campo `voice` queda cargable pero sin uso), efecto máquina de escribir, retratos de cara en la caja.
- Nombre del avatar dentro del texto (no existe creación de avatar todavía).
- Animaciones: Pablo mirando fijo antes de elegir, girar hacia el jugador, cámara que se acerca.
- Guardar qué diálogos ya se vieron, condiciones o variables dentro del diálogo.
- Discord / llamadas, celular, otros NPCs.
