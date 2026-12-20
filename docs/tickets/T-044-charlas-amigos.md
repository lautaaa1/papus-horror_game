# T-044: Charlas de cada amigo en su zona

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-044-charlas-amigos`

## Qué
Moya, Tavo, Mauri, Sosa y Supra tienen una charla larga la primera vez que les hablás (con tu nombre y una elección que no mueve medidores) y 7 charlas cortas al azar para las siguientes, con sus muletillas y temas.

## Cómo
- `src/systems/dialogue/charlas_npc.gd`: `id`, `primera`, `randoms`; `random_line()` no repite la anterior.
- `assets/dialogos/<amigo>/charlas.tres` para moya, tavo, mauri, sosa y supra.
- `Npc.charlas` + señal `chat_requested`; `main._on_npc_chat()` elige la primera o una random.
- `SaveData.conocidos`: a quién ya conociste.

## Criterios de aceptación
- [ ] La primera vez cada amigo dice su charla larga, con tu nombre.
- [ ] Las siguientes veces dice una corta al azar, sin repetir dos veces seguidas la misma.
- [ ] Después de guardar y continuar, no repite la charla larga.

## Fuera de alcance
- Charlas distintas por día (más adelante).
