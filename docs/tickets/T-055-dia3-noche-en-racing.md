# T-055: Día 3, "Noche en Racing"

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-055-dia3`

## Qué
- A la mañana llega un mensaje del Moya al grupo: esta noche Racing, lleva la 110.
- En Plaza Racing está el grupo junto a la 110. Moño de Pablo ("entonces voy a tener que ir a Independiente"), el Moya lo descansa con todo (la banana, la leche) y Pablo deja de reírse y lo mira. Pablo te mira fijo y elegís.
- El Moya se va solo en la 110; Pablo "también se va". Fundido.
- Volver al depto. Llamada de Discord: el Moya aparece conectado, su cuadro titila como si hablara, pero no dice nada. Pablo sabe a qué hora se fue el Moya.

## Cómo
- `dia_3.tres`: tareas `racing` y `volver_depto`, mensaje y llamada.
- `plaza_racing.tscn`: nodo `JuntadaRacing` (misma `Juntada`, tarea `racing`) con el grupo y la 110 (`props/moto_110.tscn`) como extra.
- `Juntada.extras`: cosas que solo se ven durante la juntada.
- `LlamadaData.fantasma` y `LlamadaDiscord`: el cuadro del fantasma titila solo.
- Las tareas hechas se reinician al pasar de día (cada día tiene las suyas).

## Criterios de aceptación
- [ ] Mensaje del Moya al empezar el día 3; con TAB, "Ir a Racing con los pibes".
- [ ] En la plaza está el grupo y la 110; la cámara enfoca al que habla.
- [ ] El moño mueve los medidores de Pablo.
- [ ] En la llamada, el cuadro del Moya titila todo el tiempo y nunca habla.

## Fuera de alcance
- Audio de la risa del Moya en loop (falta el audio).
- Que el Moya deje de aparecer desde el día 4 (ticket del día 4).
