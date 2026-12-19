# T-035: Blockout de la UTN con el banquito

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-035-utn-banquito`

## Qué
Exterior de la UTN de unos 30 × 25 m: fachada del edificio (no se entra), vereda, árboles y el banquito de Supra.

## Para qué / Cuándo
Zona de Supra.

## Cómo
- Nivel nuevo `src/levels/utn/utn.tscn` con su `WorldEnvironment` y luces.
- Fachada como caja grande con ventanas apenas marcadas y la entrada cerrada.
- Vereda, árboles (cilindro + esfera), el banquito destacado bajo un farol.
- `Spawns/Parada` en la vereda.
- `src/systems/travel/zonas/utn.tres` apuntando al nivel.
- Reglas de blockout de `docs/design/mapa.md` (capa 1, sin texturas salvo que se indique).

## Criterios de aceptación
- [ ] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [ ] Se llega al banquito desde la parada.
- [ ] No se puede entrar al edificio ni salir del área.
- [ ] El banquito se distingue del resto.
- [ ] Aparece como destino en el celular.

## Fuera de alcance
- Interior de la UTN.
- Supra en la zona (T-036).
