# T-037: Viajar con el papu tom

**Estado:** Pendiente
**Tipo:** feature
**Rama:** `feature/T-037-viaje-con-tomi`

## Qué
Reemplazar el celular: en cada nivel están el auto de Tomi (el de la Celia) y Tomi parado al lado. Le hablás con E, te tira un saludo al azar y te ofrece llevarte; las opciones del diálogo son los destinos. Elegís uno y arranca el viaje que ya existe (T-030).

## Para qué / Cuándo
Es la forma de moverse entre zonas (historia: Tomi hace Uber porque la Celia lo mandó). Más personaje que un menú en el celular.

## Cómo
- **Subescena reutilizable** `src/entities/auto_tomi/auto_tomi.tscn` (+ `auto_tomi.gd`): el auto de cajas que hoy está en `src/levels/torres/exterior.tscn` (`AutoTomi`) + la instancia del `Npc` de Tomi (la que hoy está en `planta_baja.tscn`, con su textura, altura 1,80, gordito y anteojos) parado al lado de la puerta del conductor.
- **Un auto por nivel**, cerca de `Spawns/Parada`: torres (reemplaza el `AutoTomi` de `exterior.tscn` y saca a Tomi del hall), Plaza Racing (sobre Colón, al lado de la parada) y nivel de prueba. Las zonas nuevas (T-032 a T-035) lo instancian igual.
- **Diálogo armado en código** porque los destinos cambian según la zona:
  - Saludos en un `Resource` editable (`src/entities/auto_tomi/tomi_frases.tres`): lista de saludos, texto de la opción para no viajar y la frase de "no disponible". Se elige un saludo al azar cada vez.
  - Opciones: una por zona de `main.zones` menos la actual (mismo filtro que `_destinations()`), más "No, todo bien papu" que cierra el diálogo.
  - Tomi no usa el `dialogue` fijo del `Npc`: `AutoTomi` escucha la interacción con Tomi y emite `ride_requested`; `main` conecta los autos del nivel (grupo) igual que conecta los NPCs, arma la `DialogueLine` y la pasa al `DialogueRunner` de siempre.
  - Para saber qué destino se eligió, reusar `DialogueChoice.tag` (ej. `&"viaje_plaza_racing"`) y que `main` lo traduzca a la `ZoneData`; verificar que `PabloMeters` ignore tags que no conoce. Al terminar el diálogo con un destino elegido, `main._travel(zona)`.
- **`uber_unlocked = false`**: Tomi dice la frase de no disponible y no hay destinos.
- **Sacar el celular**: borrar `src/ui/celular/`, el nodo `Celular` de `main.tscn`, `_connect_celular` / `_on_celular_open_requested` y la acción de input `abrir_celular` (`Tab`).
- Llegada sin cambios: fundido, "Tomi te lleva a ...", aparecés en la `Parada` (al lado del auto).
- Docs: actualizar "Cómo se pasa de una zona a otra" en `docs/design/mapa.md`, la fila de Tomi/transición en `docs/story/historia.md` y una línea en `decisions.md`.

## Saludos iniciales (se pueden editar en el `.tres`)
- "Qué pasa pa, todo bien? ¿Te llevo en el auto de la Celia?"
- "Soy el papu tom, ¿te llevo a algún lado papu?"
- "Subí papu, que si no hago viajes la Celia me saca el auto."
- "¿A dónde vamos, papu? Dale que no tengo todo el día."
- "Ey papu, ¿pinta un viajecito?"

Opción para no viajar: "No, todo bien papu". No disponible: "Hoy no laburo papu, la Celia me sacó las llaves."

## Criterios de aceptación
- [ ] En torres, Plaza Racing y el nivel de prueba están el auto y Tomi al lado; en el hall de la PB ya no está Tomi.
- [ ] Hablarle a Tomi con E muestra un saludo al azar y los destinos (sin la zona actual) + "No, todo bien papu".
- [ ] Elegir un destino hace el fundido y te deja en la `Parada` de esa zona, al lado del auto.
- [ ] "No, todo bien papu" cierra el diálogo y devuelve el control.
- [ ] Con `uber_unlocked = false` Tomi dice la frase de no disponible y no lleva a ningún lado.
- [ ] `Tab` ya no hace nada y no queda código del celular.

## Fuera de alcance
- Que el auto se mueva o se vea el viaje adentro del auto.
- Voces de Tomi, saludos distintos por día o según la zona.
- Sistema de días (el desbloqueo sigue con `uber_unlocked`).
- El resto de los amigos en su zona (T-036).
