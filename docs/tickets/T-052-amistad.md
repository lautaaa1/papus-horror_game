# T-052: Amistad con cada amigo

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-052-amistad`

## Qué
- Cada amigo (Tavo, Sosa, Supra, Mauri, Tomi) tiene un nivel de amistad de 0 a 100 (arranca en 10).
- Con **F** se abre el menú de amistad: cada amigo en un circulito con su modelo 3D (mini cámara), su barra y su nivel (Conocido, Compañero, Amigo, Mejor amigo). F o Esc lo cierran.
- Sube hablando: primera charla +5, charla del día +5, charla al azar +1. Los minijuegos (T-053) van a sumar más.

## Cómo
- `src/systems/amistad/`: `AmigoData` (modelo del circulito) y `Amigos` (lista, inicial, niveles); `amigos.tres`.
- `src/ui/amistad/`: `MenuAmistad` arma un `SubViewport` por amigo con su NPC, cámara y luz; `circulo.gdshader` lo recorta en círculo.
- `main`: acción `amistad` (F), `_amistad` (se guarda en `SaveData.amistad`), `_add_friendship()`.

## Criterios de aceptación
- [ ] F abre el menú con los 5 amigos, cada uno con su cara en el circulito.
- [ ] Después de hablar con alguien, su barra sube.
- [ ] Se guarda al guardar la partida.
