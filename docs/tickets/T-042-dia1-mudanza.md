# T-042: Día 1, la mudanza (incluye T-045)

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-042-dia1-mudanza`

## Qué
Al bajar del auto de Tomi hay 5 cajas al lado de la parada. Se llevan de a una al living del depto. En el palier de PB del núcleo te encara Pablo: se presenta, te cuenta de sus amigos, te invita al Discord y a juntarse, y te ayuda con una caja. Suben en el ascensor, Pablo deja su caja adentro y se baja en el 1° ("tengo que ir a jugar al Rob Run..."). No se puede dormir hasta dejar las 5 cajas.

## Cómo
- `src/entities/caja/`: caja con `Interactable` ("Agarrar caja").
- `Player`: `set_carrying()` muestra la caja en las manos y baja la velocidad a `carry_speed`.
- `src/levels/torres/mudanza.gd` (nodo `Mudanza` en `torres.tscn`): pila, zona "Dejar caja" en el living, cajas apiladas, disparador del palier y marcadores del corte del ascensor.
- Diálogos en `assets/dialogos/pablo/dia1_palier.tres`, `dia1_ascensor.tres` y `dia1_espera.tres`.
- `main`: conecta las tareas (grupo `tareas_dia`), hace el corte (`_cut`) y la cama no deja dormir mientras `pending_text()` no esté vacío (T-045).
- `Ascensor.place_at()`, `Interactable.set_enabled()`, `Transicion.cover(zona, texto)`.
- `SaveData`: `cajas_entregadas` y `pablo_ayudo`.

## Criterios de aceptación
- [ ] 5 cajas en la parada; con E agarrás una, la ves en las manos y caminás más lento.
- [ ] En el palier de PB, con una caja, Pablo te habla; al terminar, fundido y aparecés en el ascensor en el 1° con Pablo.
- [ ] Pablo se despide, sale caminando y desaparece; su caja queda en la cabina.
- [ ] En el living, "Dejar caja" suma una caja a la pila de adentro.
- [ ] Con cajas pendientes la cama solo deja guardar; con las 5, se puede dormir.
- [ ] Desde el día 2 las 5 cajas quedan en el living y Pablo vuelve al 1°.

## Fuera de alcance
- La llamada de Discord (T-043).
