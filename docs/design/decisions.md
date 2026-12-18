# Registro de decisiones

| Fecha | Decisión | Motivo |
|---|---|---|
| 2026-12-18 | Motor: Godot 4.8 (versión estándar) | Liviano, gratis, curva baja, escenas en texto editables vía Git. |
| 2026-12-18 | Lenguaje: GDScript con tipado estático | Simple de leer y aprender; integrado al editor. |
| 2026-12-18 | Física 3D: Jolt | Default en Godot 4.6+, estable y usado en juegos AAA. |
| 2026-12-18 | Renderer: Forward+ | Niebla volumétrica, sombras e iluminación global para atmósfera de terror. |
| 2026-12-18 | Tickets en Markdown en `docs/tickets/` | Versionados con el código, accesibles sin herramientas externas. |
| 2026-12-18 | Ramas: `main` estable, `dev` integración, `feature/`/`fix/` por ticket | Flujo simple para proyecto personal. |
| 2026-12-18 | Historial previo `TICKET-00X` se renombra a `T-00X`; T-001/T-002 se adaptan a `CLAUDE.md` | Unificar el setup de T-000 con `dev` sin duplicar estructura. |
| 2026-12-18 | Niveles separados de `main.tscn` en `src/levels/` | `main.tscn` solo arranca: instancia nivel y jugador. |
| 2026-12-18 | Interacción: componente `Interactable` (Area3D, capa 3) + `RayCast3D` en la cámara; `main.gd` conecta el rayo con el HUD | Cualquier objeto se vuelve interactuable agregando un hijo; el HUD no conoce la lógica. |
| 2026-12-18 | Blockout de niveles con un `CSGCombiner3D` sustractivo (bloque sólido menos ambientes y aberturas) | Paredes, piso y techo salen de una sola forma con colisión; mover un ambiente o una abertura es editar una caja. |
| 2026-12-18 | Ascensor: `AnimatableBody3D` movido con `Tween` en proceso de física; el botón solo responde con el jugador dentro de la cabina | Lleva al jugador sin temblar y evita dejar el hueco abierto mandando la cabina desde afuera. |
| 2026-12-18 | NPCs: escena única `Npc` con la cara como `QuadMesh` y la foto en `@export face_texture`; capa de colisión propia (4 `npc`) | Cada amigo es una instancia con otra foto; separar NPCs del mundo sirve para persecuciones y detección. |
