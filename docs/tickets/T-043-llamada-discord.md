# T-043: Llamada de Discord de la primera noche

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-043-llamada-discord`

## Qué
Al dejar la quinta caja te suena el celular: Pablo te llama por Discord. Se abre una pantalla estilo Discord con Pablo, Mauri, Moya, Tavo, Sosa, Supra y vos. Te presentan, cada uno saluda a su manera y aparece el primer moño ("Yo siempre la doy... una mano"), con la elección reírte / callarte / defenderlo. Al cortar: "Ahora sí, a dormir".

## Cómo
- `src/systems/llamada/`: `LlamadaData` (participantes, diálogo, aviso, cierre) y `ParticipanteLlamada` (nombre + foto).
- `src/ui/llamada_discord/`: pantalla con un cuadro por participante; el que habla se ilumina en verde según el `speaker` de la línea.
- `DayData.llamada`: la llamada de esa noche (`dia_1.tres` → `assets/dialogos/discord/dia1_llamada.tres`).
- `main`: `_start_call()` al terminar la mudanza o al usar la cama si todavía no hubo llamada; `SaveData.llamada_hecha`.
- Los tags `reir` / `callar` / `defender` mueven los medidores de Pablo.

## Criterios de aceptación
- [ ] Al dejar la última caja aparece el aviso del celular con "Atender".
- [ ] La pantalla muestra a los 6 amigos con foto y tu cuadro con tu inicial.
- [ ] El que habla se ilumina; tu cuadro se ilumina cuando hablás vos.
- [ ] El moño ofrece las tres elecciones y después sigue la llamada.
- [ ] Después de la llamada la cama deja dormir; si cargás una partida sin la llamada hecha, la cama la arranca.

## Fuera de alcance
- Voces y sonidos de Discord.
