# T-004: Escena de prueba de las torres

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-004-escena-torres`

## Qué
Un piso de las Torres de Dock Sud hecho con formas simples (CSG): pasillo, hueco del ascensor y el depto del jugador.

## Para qué / Cuándo
Hub del juego (día 1: mudanza). Sirve para medir escala, recorrido e iluminación antes de modelar en serio.

## Cómo
- Nivel nuevo en `src/levels/torres/torres_piso.tscn`. Si crece, dividir en subescenas (`pasillo.tscn`, `depto.tscn`).
- Pasillo de unos 1,4 m de ancho, 2,6 m de alto y 10 m de largo, con 2-3 puertas de otros deptos (cerradas, solo pared).
- Al final del pasillo, la cabina del ascensor (~1,2 × 1,2 m) con la abertura de la puerta. Estática: no se mueve.
- Depto del jugador: living-cocina, dormitorio y baño, comunicados por aberturas sin puertas. Muebles como cajas (cama, mesa, mesada).
- Todo en capa 1 (`mundo`). Iluminación tenue: luces de techo con `OmniLight3D` (pasillo y depto).
- `main.tscn` instancia `torres_piso.tscn` en vez de `nivel_prueba.tscn`. El nivel de prueba queda en el repo.

## Criterios de aceptación
- [x] Al dar F5 el jugador aparece en el pasillo.
- [x] Puede recorrer pasillo, cabina y los 3 ambientes del depto sin trabarse en las aberturas.
- [x] No atraviesa paredes, piso, techo ni muebles.
- [ ] La escala se siente creíble (puertas más altas que el jugador, pasillo angosto).

## Fuera de alcance
- Ascensor funcional (T-005), puertas que se abren, texturas, modelos, sonido, NPCs.
