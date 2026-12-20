# T-048: Música del menú

**Estado:** En revisión
**Tipo:** feature
**Rama:** `feature/T-048-musica-menu`

## Qué
El tema `OST-MENUPAPUS.mp3` (Just Monika, de Doki Doki Literature Club) suena en loop en el menú principal y en el creador de avatar, y se apaga con un fundido al empezar la partida, antes del cartel del día y de la primera cinemática.

## Cómo
- `assets/audio/music/OST-MENUPAPUS.mp3`.
- `main.tscn`: nodo `MusicaMenu` (`AudioStreamPlayer`, -6 dB).
- `main.gd`: `_play_menu_music()` al abrir el menú y `_stop_menu_music()` en Continuar y al confirmar el avatar.

## Criterios de aceptación
- [ ] Suena al abrir el juego y sigue en el creador de avatar.
- [ ] Se apaga suave al empezar (nueva partida o continuar) y no vuelve a sonar en el juego.
- [ ] Con `skip_menus_for_testing` no suena.
