# T-028: Vereda de las torres con la parada del Uber

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-028-torres-vereda`

## Qué
Salida de la PB a una vereda exterior chica, con la parada del Uber y el auto de Tomi estacionado.

## Para qué / Cuándo
Es donde llegás y de donde salís en cada viaje (`Spawns/Parada` de las torres).

## Cómo
- Abertura de la PB a la calle + vereda y calle como `CSGBox3D`; fachada de la torre como caja alta; edificios vecinos y niebla cierran el borde.
- Auto de Tomi: cajas simples (cuerpo, cabina, ruedas), estático, capa 1.
- `Spawns/Parada` al lado del auto, mirando a la entrada.
- Luz de farol (`OmniLight3D` o `SpotLight3D`) y cielo de noche en el `WorldEnvironment`.

## Criterios de aceptación
- [x] Se puede salir del hall a la vereda y volver a entrar.
- [x] No se puede salir de la vereda (bordes cerrados).
- [x] Con `torres.tres` y spawn `Parada`, el jugador aparece al lado del auto.

## Fuera de alcance
- Que el auto se mueva o se pueda subir.
- Tomi en la vereda (T-036).
