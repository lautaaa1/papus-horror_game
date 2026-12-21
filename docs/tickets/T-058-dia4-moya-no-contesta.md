# T-058: Día 4, "Moya no contesta"

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-058-dia4`

## Qué
- Mensaje del grupo: nadie sabe nada del Moya; "estará con el Valen"; Pablo "seguro está durmiendo" (a las tres de la tarde).
- Tarea: preguntar por el Moya a 3 de los 4 amigos (Tavo, Sosa, Supra, Mauri), cada uno con su charla del día y una pista (el Moya sigue conectado desde las 3:12, el viejo de Mauri vio a alguien caminando atrás de la 110...).
- Avisos: en cada charla podés avisar que tengan cuidado con Pablo. 2 avisos en todo el juego; Tavo se ofende, Sosa pide pruebas, Supra te cree, Mauri se ríe.
- Evento opcional: en el pasillo del 1° hay olor a podrido que viene de la puerta de Pablo; al terminar, la vista gira de golpe y Pablo está atrás tuyo. Sabe cómo sonaba la 110.
- Volver al depto y Discord sin el Moya. Si avisaste a alguien, Pablo pregunta si alguno anda hablando de él.

## Cómo
- `CharlaDelDia` (`dia`, `charla`, `tarea`) en `Npc.del_dia`; `Npc.spoken_to`; `main._line_for()` elige charla del día → charlas → dialogue, y la cámara enfoca al NPC.
- `TareaData.requeridos` (tarea que se cumple contando) y `main._count_task()`.
- Avisos: tag `avisar:<amigo>` en la última opción; `main._available_choices()` la saca si ya avisaste o no quedan; `SaveData.avisados`.
- Eventos: `DayData.eventos`, `SaveData.eventos_hechos`; `src/levels/torres/puerta_pablo.gd` (nodo `PuertaPablo` en torres).
- `LlamadaData.dialogo_si_avisaste`.

## Criterios de aceptación
- [ ] TAB muestra "Preguntar por el Moya (n/3)" y sube con cada charla.
- [ ] La opción de avisar aparece hasta usar 2 avisos y nunca dos veces al mismo amigo.
- [ ] En el pasillo del 1°: olor, giro de golpe y Pablo atrás; después entra a su depto.
- [ ] El Discord del día 4 no tiene al Moya; con un aviso hecho, Pablo pregunta si hablan de él.
