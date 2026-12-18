# Capas de colisión (3D)

| Capa | Nombre | Quién está | Máscara (con qué choca) |
|---|---|---|---|
| 1 | mundo | Piso, paredes, props estáticos | — |
| 2 | jugador | `Player` | 1 (mundo) |
| 3 | interactuable | `Interactable` (Area3D) | — (la detecta el `InteractionRay` del jugador, máscara 3) |
