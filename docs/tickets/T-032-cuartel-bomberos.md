# T-032: Blockout del cuartel de bomberos

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-032-cuartel-bomberos`

## Qué
Galpón de unos 20 × 15 m con portón grande abierto a la vereda, autobomba como cajas y sala de guardia con mesa.

## Para qué / Cuándo
Zona de Tavo.

## Cómo
- Nivel nuevo `src/levels/cuartel_bomberos/cuartel_bomberos.tscn` con su `WorldEnvironment` y luces.
- Galpón con `CSGCombiner3D` sustractivo; portón como abertura grande.
- Autobomba: cajas (cabina, caja, escalera).
- Sala de guardia: ambiente chico con mesa y sillas.
- `Spawns/Parada` en la vereda frente al portón.
- `src/systems/travel/zonas/cuartel_bomberos.tres` apuntando al nivel.
- Reglas de blockout de `docs/design/mapa.md` (capa 1, sin texturas salvo que se indique).

## Criterios de aceptación
- [ ] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [ ] Se entra al galpón por el portón y se llega a la sala de guardia.
- [ ] No se atraviesa la autobomba.
- [ ] Bordes de la vereda cerrados.
- [ ] Aparece como destino en el celular.

## Fuera de alcance
- Sirena, luces que giran, eventos.
- Tavo en la zona (T-036).
