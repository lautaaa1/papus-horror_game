# T-035: FaMAF con el banquito

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-035-famaf-banquito`

## Qué
Zona de Supra: el frente de la FaMAF (Universidad Nacional de Córdoba) sobre la Av. Medina Allende, como en el Street View de agosto 2026, con el banquito. Reemplaza a la UTN.

## Para qué / Cuándo
Zona de Supra.

## Cómo
- Nivel `src/levels/famaf/famaf.tscn` con su `WorldEnvironment`, niebla y luces.
- Edificio crema de 3 pisos (sin entrar) con fajas grises, filas de ventanas con marcos y parantes (algunas prendidas), entrada vidriada con alero y letras "FaMAF" (`Label3D`); ala de 2 pisos a la izquierda y volumen más alto a la derecha.
- Bosquecito de algarrobos (`props/algarrobo.tscn`: tronco torcido, ramas y copa ancha y chata) sobre tierra con manchas de pasto; senderos de cemento en diagonal y explanada frente al edificio.
- Cartel verde, tachos amarillos, bolardos, bancos frente al edificio, motos y bicicletero en la entrada, faroles. El banquito es `Bancos/Banquito`, en el bosque al costado del sendero.
- Av. Medina Allende con cordón rojo y amarillo, senda peatonal, vereda de enfrente con reja, seto y más algarrobos. Bordes con rejas.
- `Spawns/Parada` en la vereda de la avenida; el auto de Tomi en la calle. `src/systems/travel/zonas/famaf.tres` agregado a `main.zones`.

## Criterios de aceptación
- [x] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [x] Se llega caminando por los senderos hasta la entrada y hasta el banquito.
- [x] Bordes cerrados.
- [x] Aparece como destino al hablar con Tomi.

## Fuera de alcance
- Entrar al edificio.
- Supra en la zona (T-036).
