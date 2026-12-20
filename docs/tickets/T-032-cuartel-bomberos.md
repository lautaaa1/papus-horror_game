# T-032: Cuartel de bomberos de Dock Sud

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-032-cuartel-bomberos`

## Qué
Blockout del cuartel real de Bomberos Voluntarios de Dock Sud (Facundo Quiroga 1364, Street View de agosto 2025): nave central con almenas rojas y el cartel "BOMBEROS VOLUNTARIOS DE DOCK SUD", nave "BV DS" a la izquierda, anexo con la sala de guardia a la derecha y la torre de prácticas atrás.

## Para qué / Cuándo
Zona de Tavo.

## Cómo
- Nivel `src/levels/cuartel_bomberos/cuartel_bomberos.tscn` con su `WorldEnvironment`, niebla y luces (tubos en el galpón).
- Edificio en un `CSGCombiner3D` sustractivo: galpón de dos naves unidas por pilares (17 × 15 m), anexo de 8 × 5,5 m con la guardia.
- Fachada: almenas y banda roja con letras (`Label3D`), torreta con punta roja, alero rojo en la nave "BV DS", escudos, portón izquierdo cerrado y portón central abierto con las hojas giradas hacia adentro (ventanas y marcos), puerta chica roja, ventanas del anexo con marco rojo, murito con baranda roja, tanques de agua y aire.
- Props propios en `props/`: `autobomba.tscn` (cabina, caja con persianas, escalera, balizas, banda reflectiva; también usada al 75 % como unidad liviana en la nave izquierda) y `torre_practicas.tscn` (torre reticulada con plataforma roja).
- Adentro: perchero con equipos, botas y cascos, rack de mangueras, estantería, mesa de trabajo, matafuegos. Guardia: mesa con sillas, escritorio con la radio, sillón, tele, heladera, mesada y cartelera.
- Afuera: vereda con rayas amarillas frente a los portones, calle, casas de enfrente, árboles, faroles, postes con cables, auto estacionado y el auto de Tomi. Bordes cerrados con muros y casas.
- `Spawns/Parada` en la vereda frente a la nave "BV DS"; `src/systems/travel/zonas/cuartel_bomberos.tres` agregado a `main.zones`.

## Criterios de aceptación
- [x] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [x] Se entra al galpón por el portón y se llega a la sala de guardia.
- [x] No se atraviesa la autobomba.
- [x] Bordes de la vereda cerrados.
- [x] Aparece como destino al hablar con Tomi.

## Fuera de alcance
- Sirena, balizas que giran, eventos.
- Subir a la torre de prácticas o entrar al patio de atrás.
- Tavo en la zona (T-036).
