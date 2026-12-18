# CLAUDE.md — Papus Horror Game

Juego de terror 3D indie en **Godot 4.8** con **GDScript**. Física: **Jolt** (`project.godot`). Renderer: **Forward+**.
Rol de Claude: desarrollador senior. El usuario prueba en el editor de Godot (Windows 11) y aprende en el proceso.

## 1. Flujo de trabajo por ticket

- Se trabaja **solo** en el ticket indicado. Nada de mecánicas, sistemas ni código "para después" (YAGNI).
- Si algo útil queda fuera del alcance, se propone como ticket nuevo al final; no se implementa.
- Cada ticket vive en `docs/tickets/T-XXX-nombre-corto.md` (plantilla: `docs/tickets/_TEMPLATE.md`).
- Al empezar: leer el ticket. Al terminar: marcar los criterios cumplidos y pasar el estado a `En revisión`.
- Si el ticket es ambiguo o contradice este archivo, preguntar antes de codear.
- **Un chat nuevo por ticket.** El contexto vive en este archivo, el ticket y `docs/`, no en el historial del chat.
- **Tickets chicos:** una mecánica por ticket, testeable en ~5 minutos. Si un ticket crece, se divide.

## 2. Ramas y commits

- `main`: versiones estables y jugables. Nunca se commitea directo.
- `dev`: integración. Toda rama nueva sale de `dev` y vuelve a `dev`.
- `feature/T-XXX-descripcion-corta` para tickets nuevos; `fix/T-XXX-descripcion-corta` para bugs.
- `dev` → `main` solo cuando hay una versión estable; se etiqueta (`v0.1`, `v0.2`...).
- Commits en español con formato: `tipo(T-XXX): descripción en imperativo`.
  Tipos: `feat`, `fix`, `refactor`, `docs`, `chore`, `assets`.
  Ejemplo: `feat(T-001): agregar movimiento del jugador`.
- Commits chicos y con un solo propósito.

## 3. Estructura de carpetas

```
src/
  core/       arranque, game manager, estados del juego, autoloads
  entities/   jugador, enemigos, objetos interactuables (escena + script juntos)
  systems/    input, audio, guardado, IA, iluminación, interacción
  ui/         menús, HUD, pantallas
  levels/     escenas de niveles
assets/
  models/ textures/ materials/ shaders/ fonts/
  audio/sfx/ audio/music/ audio/ambience/
tools/        scripts externos que generan assets (Python); Godot los ignora
docs/
  tickets/    un .md por ticket
  design/     diseño del juego, mecánicas
  story/      historia, personajes, lore
```

- Nada suelto en la raíz salvo configuración (`project.godot`, `.gitignore`, `CLAUDE.md`, `README.md`...).
- **Lógica separada de la interfaz**: `src/ui/` solo muestra datos y emite señales; nunca contiene reglas del juego.
- Cada entidad en su carpeta: `src/entities/player/player.tscn` + `player.gd`.
- Assets compartidos en `assets/`; assets usados por una sola entidad pueden ir en su carpeta.

## 4. Arquitectura

- **Reutilizar antes de crear**: antes de escribir algo nuevo, buscar (`grep`) si ya existe algo similar en `src/`.
- **Composición sobre herencia**: comportamientos como nodos/componentes reutilizables (ej. `HealthComponent`), no jerarquías profundas.
- **Señales para desacoplar**: los hijos avisan con señales; los padres llaman métodos. Nunca `get_parent().get_parent()`.
- **Autoloads (singletons)** solo para lo global de verdad (ej. `GameManager`, `AudioManager`), en `src/core/` o `src/systems/`. Requieren justificación en el ticket.
- **Datos en `Resource` (`.tres`)**, no hardcodeados: stats, configuraciones, valores ajustables.
- Valores ajustables con `@export` para tunearlos desde el editor.
- Rutas de nodos con `%NombreUnico` o `@onready`, no strings largos repetidos.
- Física: `CharacterBody3D` para personajes, `RigidBody3D` para objetos físicos, `Area3D` para detección. Capas de colisión con nombre (Project Settings) y documentadas cuando se creen.

## 5. Documentos de referencia

- `docs/design/gdd.md`: documento de diseño corto (1-2 páginas) con lo esencial del juego. Se crea en la charla de diseño. Leerlo cuando el ticket toque mecánicas o contenido.
- `docs/design/collision_layers.md`: tabla de capas y máscaras de colisión. Se crea con el primer ticket que use física. Toda capa nueva se registra ahí antes de usarla.
- `docs/design/decisions.md`: registro de decisiones importantes, una línea cada una (fecha, decisión, motivo). Consultarlo antes de proponer cambios de tecnología o arquitectura; agregar una línea cada vez que se tome una decisión nueva.

## 6. Estilo de código (GDScript)

Sigue la guía oficial de estilo de GDScript:

- **Tipado estático siempre**: `var speed: float = 5.0`, `func move(dir: Vector3) -> void:`.
- Nombres: archivos y carpetas `snake_case`; `class_name` y nodos `PascalCase`; variables y funciones `snake_case`; constantes `UPPER_SNAKE_CASE`; señales en pasado (`door_opened`).
- Privado con `_` al inicio: `_update_state()`.
- Indentación con tabs.
- Orden del script: `class_name` → `extends` → señales → enums → constantes → `@export` → variables públicas → privadas → `@onready` → métodos de Godot (`_ready`, `_process`...) → públicos → privados.
- Sin números mágicos: constantes o `@export`.
- Funciones cortas, una responsabilidad.
- Comentarios solo cuando el *por qué* no es obvio. Nada de comentarios que repiten el código.
- Sin código muerto ni `print()` de debug en los commits.

## 7. Formato de respuesta al cerrar un ticket

- **Qué se hizo:** resumen concreto de los cambios.
- **Cómo funciona:** lógica y archivos creados/modificados.
- **Cómo testearlo:** pasos exactos en Godot y resultado esperado.
- En tickets de arte (texturas, ropa, pintado): no se verifican imágenes ni se incluye "Cómo testearlo".

## 8. Eficiencia (ahorro de tokens)

- No leer archivos enteros si alcanza con `grep` o con un rango de líneas.
- No abrir ni modificar `.godot/`, `*.import` ni binarios (modelos, audio, texturas).
- No reescribir archivos completos para cambios chicos: editar solo las líneas necesarias.
- En las respuestas, no pegar archivos enteros: indicar archivo y función/líneas cambiadas.
- Leer solo los docs relevantes al ticket, no toda la carpeta `docs/`.
- Respuestas directas, sin repetir contexto que ya está en el ticket.
- Escenas `.tscn` simples: si una escena crece mucho, dividirla en subescenas.
