# T-002: Controlador en primera persona

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-002-controlador-fps`

## Qué
Jugador en primera persona que camina con WASD, mira con el mouse y choca con el escenario.

## Para qué / Cuándo
Base de todo el juego: el jugador recorre cada zona en primera persona.

## Cómo
- `src/entities/player/player.tscn` + `player.gd`: `CharacterBody3D`, cápsula 1,8 m, cámara en `%Head` a 1,65 m.
- Acciones `move_forward/back/left/right` por tecla física.
- Capas: jugador en capa 2, choca con capa 1 (ver `docs/design/collision_layers.md`).
- Nivel de prueba en `src/levels/prueba/nivel_prueba.tscn` (piso, pared, caja), temporal hasta T-004.

## Criterios de aceptación
- [x] Mouse capturado; la cámara no da la vuelta en vertical (±89°).
- [x] WASD mueve al jugador a 3 m/s con gravedad.
- [x] No atraviesa piso, pared ni caja.
- [x] Esc libera el mouse; clic lo vuelve a capturar.

## Fuera de alcance
- Correr, saltar, agacharse, head bob, sonido de pasos.
