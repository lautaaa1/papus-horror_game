# T-026: Torres: pisos que faltan y tu depto en el 3°

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-026-torres-pisos`

## Qué
Torre completa con PB, 1°, 2° y 3°. El pasillo pasa a ser una subescena reutilizable y tu depto queda en el 3°.

## Para qué / Cuándo
Hub del juego: todos los días empiezan y terminan acá. Pablo vive en el 1° y te cruza en el ascensor.

## Cómo
- Nueva escena raíz `src/levels/torres/torres.tscn` (reemplaza a `torres_piso.tscn` como nivel; `torres.tres` apunta a esta).
- `piso.tscn`: pasillo + puertas de vecinos (sacado de `torres_piso.tscn`). Instancias en 3 m (1°), 6 m (2°) y 9 m (3°).
- `depto_jugador.tscn`: living, dormitorio, baño y muebles actuales, pegado al pasillo del 3°.
- PB (`planta_baja.tscn`) pasa a 0 m. Puerta del depto de Pablo en el 1° (cerrada, solo marco).
- `Spawns/Cama` en tu dormitorio; `%PlayerSpawn` en el pasillo del 3°.
- El ascensor actual queda funcionando entre PB y 3° hasta T-027.
- Borrar `torres_piso.tscn` si nada más la usa.

## Criterios de aceptación
- [x] F5 arranca en el pasillo del 3°, con tu depto como antes.
- [x] Los 4 niveles están alineados: los huecos del ascensor coinciden en todos los pisos.
- [x] Se ve la puerta de Pablo en el 1°.
- [x] El ascensor lleva de PB al 3° y vuelve.

## Fuera de alcance
- Botonera por piso (T-027).
- Entrar al depto de Pablo.
- La vereda (T-028).
- Mover a los NPCs (T-036).
