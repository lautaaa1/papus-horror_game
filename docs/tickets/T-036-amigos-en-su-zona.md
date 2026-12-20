# T-036: Cada amigo en su zona

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-036-amigos-en-su-zona`

## Qué
Mover a cada NPC a su zona: los que quedaban en la plaza de las torres pasan al cuartel, la fábrica, la cueva y la FaMAF.

## Para qué / Cuándo
Cierra la Etapa 3: el mapa queda poblado según `docs/historia.md`.

## Cómo
- Pablo (pasillo del 1°) y Moya (Plaza Racing) ya quedaron en su lugar con T-038; Tomi está en cada nivel con su auto (T-037).
- Se sacaron Mauri, Tavo, Supra y Fran de `torres.tscn` (nodo `Personajes` queda solo con Pablo) junto con sus recursos.
- Tavo → `cuartel_bomberos.tscn`: en el galpón al lado de la autobomba, mirando al portón.
- Mauri → `fabrica_nelson.tscn`: en la vereda frente al mural del Che, mirando a la `Parada`; peluca de rulos en su `BoneAttachment3D`.
- Sosa (Fran) → `cueva.tscn`: parado al lado de la silla, mirando la compu.
- Supra → `famaf.tscn`: al lado del banquito, mirando a la `Parada`; gorra Yeezy Gap en su `BoneAttachment3D`.

## Criterios de aceptación
- [x] Cada amigo está en su zona y ninguno queda en el hall ni en la plaza de las torres.
- [x] Los accesorios siguen pegados a la cabeza.
- [x] Se puede interactuar con cada uno después de viajar a su zona (solo Pablo tiene diálogo por ahora; los demás, en el ticket de sus diálogos).

## Fuera de alcance
- Tomi: ya queda al lado de su auto en cada nivel con T-037.
- Diálogos nuevos, animaciones, rutinas por día.
