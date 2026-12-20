# T-046: Animaciones por código de los NPCs

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-046-animaciones-npc`

## Qué
Que los personajes no estén quietos: respiración y balanceo leve en reposo, girar la cabeza para mirar al jugador cuando está cerca y caminar (piernas, rodillas y brazos) cuando se mueven. Los NPCs pueden caminar hasta un punto con `walk_to()`.

## Para qué / Cuándo
Base para la historia: en el día 1 Pablo camina y te mira mientras charlan (T-042).

## Cómo
- `NpcAnimator` (`src/entities/npc/npc_animator.gd`): nodo `Animador` dentro de `npc.tscn` que cada frame rota huesos del maniquí (Spine, Chest, Neck, Head, piernas y brazos). Los ángulos se calculan en el espacio del modelo y se pasan al espacio de cada hueso sobre la pose base (con los brazos abajo). Todo ajustable con `@export` por grupos (Respiración, Mirar, Caminar).
- Mirar: si la cámara está a menos de `look_distance` y adelante, gira cuello y cabeza (con límite) de forma suave.
- Caminar: la fase del paso sale de la velocidad del cuerpo; se mezcla con el reposo al arrancar y frenar.
- `Npc`: gravedad, `move_and_slide()`, `walk_to(punto)` (gira hacia donde va) y señal `arrived`.
- El avatar de la vista previa del creador también respira (sin mirar ni caminar).
- Nivel de prueba: un NPC que camina entre tres puntos (`paseo_prueba.gd`) y otro quieto para ver la respiración y la mirada.

## Criterios de aceptación
- [x] Los NPCs respiran y se balancean un poco, cada uno a su ritmo.
- [x] Al acercarte, giran la cabeza para mirarte y la vuelven al alejarte.
- [x] Un NPC con `walk_to()` camina moviendo piernas y brazos y frena al llegar.
- [x] El avatar del creador respira.

## Fuera de alcance
- Correr, sentarse, gestos al hablar, animaciones de la boca.
- Animaciones de verdad con retarget (mejora futura).
