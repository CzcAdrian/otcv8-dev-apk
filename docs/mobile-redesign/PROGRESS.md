Fase 00 completada en 7aefba6. Auditoría estática y especificación en docs/mobile-redesign. Siguiente bloque: contactos y HUD. Sin pruebas físicas.

Fase 02 anticipada sobre 470b7fc. androidwindow.cpp/.h, androidcontacts.h y client_mobile/mobile.lua separan joystick y puntero. ci/tests/android_contacts.cpp pasa con g++ C++17. Sintaxis Lua correcta. Pendiente NDK y cancelación en dispositivo. Sigue HUD y navegación.

Fases 01–03 sobre 3fbec59. game_mobilehud + interface.otmod, game_console, game_actionbar, game_battle. HUD, selección, bloqueo, privados y chat compacto. ci/tests/mobile.lua pasó en Linux -mobile con grabación 860. Se vio la interfaz en Xvfb. Pendiente IME Android y validar entradas físicas.

Fase 03 sobre 5abb39e. Android OTClientV8.java, androidwindow.cpp y game_console/game_mobilehud usan editor inferior dedicado y restauran borrador al cancelar. Versión Gradle 1.1.0-alpha.1. Falta validar IME y envío en Android real. Siguiente acción: CI android.

Fase 04 sobre 013a365. game_mobilehud/storage, game_npctrade y game_console. Dos vistas paginadas de contenedores, controles de cantidad y respuestas manuales. El replay abrió y cerró storage. Ajustado margen temporal del runner (esperas absolutas). Pendiente comercio y transferencias reales. Sigue configuración de perfiles.

Fase 05 sobre 1171105. game_actionbar/mobileprofiles.lua, actionbar.lua, actionbar.otmod, game_mobilehud/hud.lua y ci/tests/mobile.lua. Creación, selección, edición, copia, renombrado, eliminación e intercambio JSON. Replay local pasó creación, colisión, recarga, privacidad y validación de objetos y acciones. Falta validar uso físico del editor y varios personajes. Siguiente bloque: contadores visibles, protección de entradas y verificación CI.

Integración sobre 7fab08f. Primera candidata Android 013a365 verificada por CI 50252665750. Alpha.2 añade márgenes de recorte, paginación táctil, opacidad, contadores de elementos visibles, palabras NPC, protección de teclado y prueba de estado de chat. Archivos en android-modern, OTClientV8.java, client_mobile, game_actionbar, game_hotkeys, game_battle, game_console, game_mobilehud y ci/tests. Replay -mobile pasó con lógica de IME simulada. Pendientes Android físico y Windows.

Ajuste compacto sobre 1afe904. Android alpha.2 completó el job de GitHub 50253775203. En la captura, el contenedor derecho cerraba el inventario al reducir la altura. Alpha.3 reserva espacio según altura, alterna minimapa y equipo, añade iconos y limpia arrastre en cancelación. Evita que un NPC cambie la pestaña durante escritura. Replay 860 pasó con geometría y pestaña simuladas.

Pruebas ampliadas en ci/tests y comandos en TEST_PLAN.md. Pendiente validar artefactos de la candidata compacta y documentar resultados finales.
