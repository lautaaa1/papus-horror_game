# T-036: Cada amigo en su zona

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-036-amigos-en-su-zona`

## Qué
Mover a cada NPC del hall de la PB a su sector.

## Para qué / Cuándo
Cierra la Etapa 3: el mapa queda poblado según `docs/historia.md`.

## Cómo
- Pablo (pasillo del 1°) y Moya (Plaza Racing) ya quedaron en su lugar con T-038. Mauri, Tavo, Supra y Fran están por ahora en la plaza de las torres (`torres.tscn`, nodo `Personajes`): moverlos a Tavo → cuartel; Mauri → fábrica (frente al mural del Che, en la vereda); Sosa → cueva (en la compu); Supra → el banquito de la FaMAF (`Bancos/Banquito` en `famaf.tscn`).
- Mover también sus accesorios (peluca de Mauri, gorra de Supra, anteojos) con el mismo `BoneAttachment3D`.
- Cada uno mirando hacia la `Parada` o hacia donde llega el jugador.

## Criterios de aceptación
- [ ] Cada amigo está en su zona y ninguno queda en el hall.
- [ ] Los accesorios siguen pegados a la cabeza.
- [ ] Se puede hablar con cada uno después de viajar a su zona.

## Fuera de alcance
- Tomi: ya queda al lado de su auto en cada nivel con T-037.
- Diálogos nuevos, animaciones, rutinas por día.
