# T-033: Blockout de la fábrica de Nelson con el mural del Che

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-033-fabrica-nelson`

## Qué
Nave industrial de unos 30 × 20 m y 8 m de alto, con columnas, máquinas como cajas, la oficina de Nelson y el mural del Che en una pared larga.

## Para qué / Cuándo
Zona de Mauri (su padre, Nelson).

## Cómo
- Nivel nuevo `src/levels/fabrica_nelson/fabrica_nelson.tscn` con su `WorldEnvironment` y luces.
- Nave con `CSGCombiner3D` sustractivo; oficina como ambiente con abertura.
- Mural: `QuadMesh` (o `Decal`) con `assets/textures/murales/che.png`, material sin brillo, apenas separado de la pared para que no parpadee.
- Luces altas tenues tipo galpón.
- `Spawns/Parada` en la entrada.
- `src/systems/travel/zonas/fabrica_nelson.tres` apuntando al nivel.
- Reglas de blockout de `docs/design/mapa.md` (capa 1, sin texturas salvo que se indique).

## Criterios de aceptación
- [ ] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [ ] Se recorre la nave y se entra a la oficina.
- [ ] El mural del Che se ve entero, sin estirarse ni parpadear.
- [ ] No se atraviesan máquinas ni columnas.
- [ ] Aparece como destino en el celular.

## Fuera de alcance
- Máquinas que funcionen, sonido industrial.
- Mauri en la zona (T-036).
