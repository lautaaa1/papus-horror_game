# T-034: Blockout de la cueva y el Golem

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-034-cueva-golem`

## Qué
Terreno chico afuera con el Golem (Gol sin una rueda, cartel "EL GOLEM") y la cueva de unos 8 × 6 m con una sola luz y una mesa con la compu.

## Para qué / Cuándo
Zona de Sosa.

## Cómo
- Nivel nuevo `src/levels/cueva/cueva.tscn` con su `WorldEnvironment` y luces.
- Exterior: piso + cajas/rocas de borde y niebla. Golem: cajas, con una rueda menos y apoyado de ese lado; cartel con `Label3D`.
- Cueva: `CSGCombiner3D` sustractivo con entrada angosta; única luz `OmniLight3D` sobre la mesa; compu como cajas (monitor con material emisivo).
- `Spawns/Parada` en el terreno, mirando al Golem.
- `src/systems/travel/zonas/cueva.tres` apuntando al nivel.
- Reglas de blockout de `docs/design/mapa.md` (capa 1, sin texturas salvo que se indique).

## Criterios de aceptación
- [ ] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [ ] Se ve el Golem torcido con su cartel.
- [ ] Adentro de la cueva solo ilumina una luz.
- [ ] Se entra y se sale de la cueva sin trabarse.
- [ ] Aparece como destino en el celular.

## Fuera de alcance
- Interactuar con la compu, el Golem del boliche.
- Sosa en la zona (T-036).
