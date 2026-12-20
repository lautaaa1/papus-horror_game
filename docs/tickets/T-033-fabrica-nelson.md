# T-033: Fábrica de Nelson (Metalúrgica Avellaneda)

**Estado:** Hecho
**Tipo:** feature
**Rama:** `feature/T-033-fabrica-nelson`

## Qué
Zona de Mauri: la fábrica de su papá, Nelson, hecha como la Metalúrgica Avellaneda real (Av. Crisólogo Larralde 1697, Sarandí, Street View de agosto 2025), con el mural del Che en la fachada.

## Para qué / Cuándo
Zona de Mauri (su padre, Nelson).

## Cómo
- Nivel `src/levels/fabrica_nelson/fabrica_nelson.tscn` con su `WorldEnvironment`, niebla y luces de galpón (campanas colgantes).
- Fachada de revoque gris con zócalo de cerámicos y juntas, cornisa, portón beige de chapa con rombos abierto hacia adentro, ventana con reja, portón chico gris, cámara, cartel blanco y verde ("MA METALURGICA AVELLANEDA / TRABAJOS EN INOXIDABLE / CILINDRADO DE CHAPAS") y grafitis (`Label3D`).
- Mural del Che en la fachada: `QuadMesh` con `assets/textures/murales/che.png` en su proporción original, con recorte de transparencia y separado 2 cm de la pared.
- Nave (24 × 30 m, 7 m): columnas, cerchas y chapa del techo, puente grúa naranja con aparejo y gancho; cilindradora de tres rodillos, guillotina, plegadora, torno, mesa de soldadura con soldadora, chapas y tubos de inoxidable, cilindros terminados, banco con morsa, manchas de aceite.
- Oficina de Nelson en el fondo: escritorio, silla, computadora, archivero, biblioratos, calendario y ventana a la nave.
- Esquina: avenida con línea central y doble amarilla, calle lateral con senda peatonal, cordón y rampa amarillos, postes de madera inclinados con cables, farola; enfrente el galpón de ladrillo de "Planchuelas y Tubos", vecinos a la derecha, árboles y un auto estacionado. Bordes cerrados.
- `Spawns/Parada` en la vereda frente al portón; auto de Tomi en la avenida. `src/systems/travel/zonas/fabrica_nelson.tres` agregado a `main.zones`.

## Criterios de aceptación
- [x] Con `start_zone` en esta zona, F5 arranca en su `Parada`.
- [x] Se recorre la nave y se entra a la oficina.
- [x] El mural del Che se ve entero en la fachada, sin estirarse ni parpadear.
- [x] No se atraviesan máquinas ni columnas.
- [x] Aparece como destino al hablar con Tomi.

## Fuera de alcance
- Máquinas que funcionen, sonido industrial.
- Mauri en la zona (T-036).
