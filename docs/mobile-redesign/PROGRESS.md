# Estado actual de Classic Mobile

Rama feature/android-mobile-redesign. Base 7aefba6285afba64396fd90d59269e0257b0bffe. Fase actual de validación de la candidata v1.1.0-alpha.3. Último commit funcional 8745194. Último commit de pruebas y SHA de la compilación Android 5939e22. La actualización posterior solo contiene documentación. Consultar el último SHA con `git log -1 --oneline`. No se ha creado una release ni realizado un merge.

## Artefactos de CI

- [Alpha.3 Android ARM64 debug](https://github.com/CzcAdrian/otcv8-dev-apk/actions/runs/50254983678/artifacts/17208715629) en 5939e22. Compilación, firma y alineación de 16 KiB verificadas por CI. Descargar con una cuenta autorizada. El acceso directo al almacenamiento del artefacto devolvió 403 en la máquina cloud.
- [Windows portable](https://github.com/CzcAdrian/otcv8-dev-apk/actions/runs/50253775203/artifacts/17207813503) en 1afe904. Compilación completada, ejecución física pendiente. El mismo run conserva alpha.2. [Alpha.1](https://github.com/CzcAdrian/otcv8-dev-apk/actions/runs/50252665750/artifacts/17206288363) se conserva como referencia del primer hito. Retención configurada de 14 días.

## Próxima acción y pendientes

1. Validación del propietario en Android ARM64 con los recursos autorizados. Comprobar firma antes de actualizar sobre una instalación existente. No desinstalar ni borrar datos. Login 100.91.204.103, 7171, 7172, 860. Registrar modelo, API, resolución, teclado y resultado de TEST_PLAN, sin secretos.
2. Priorizar dos dedos en ambos órdenes, liberación y cancelación por pausa, IME y cambio de foco. Repetir comercio, movimiento en dos bolsas y pila parcial. Verificar cliente Windows con la misma configuración. No se dispuso de dispositivo, sesión de juego real ni ejecución de Windows en la máquina Linux.
3. Continuar con la ergonomía de skills, VIP, party, outfit, quest log, intercambio entre jugadores, diálogos de cantidades y menús contextuales. Conservan sus flujos existentes. Revisar el desplazamiento táctil y la geometría con más de un panel lateral. El almacenamiento adicional pagina y reutiliza las ventanas abiertas. No implementa desplazamiento inercial ni seguimiento de bolsas cerradas.
4. Comprobar teclados de terceros, retorno desde segundo plano, reconexión, administración de varios perfiles, tiempos y FPS. No se validaron sonido, importación entre plataformas, datos de duración ni voz. La prueba histórica del bot fallaba con math.mod en el checkout inicial work. No forma parte del replay nuevo ni se corrigió en este trabajo.
5. Consultar AUDIT.md y DECISIONS.md antes de cambiar el código. Para el inventario exacto de archivos ejecutar `git diff --name-only 7aefba6..HEAD`. TEST_PLAN.md contiene los comandos y el alcance de los resultados. Mantener las pruebas en directorios temporales y empaquetar con ci/package.py, que excluye DAT/SPR.

## Historial por bloque

Fase 00 completada en 7aefba6. Auditoría estática y especificación en docs/mobile-redesign. Siguiente bloque: contactos y HUD. Sin pruebas físicas.

Fase 02 anticipada sobre 470b7fc. androidwindow.cpp/.h, androidcontacts.h y client_mobile/mobile.lua separan joystick y puntero. ci/tests/android_contacts.cpp pasa con g++ C++17. Sintaxis Lua correcta. Pendiente NDK y cancelación en dispositivo. Sigue HUD y navegación.

Fases 01–03 sobre 3fbec59. game_mobilehud + interface.otmod, game_console, game_actionbar, game_battle. HUD, selección, bloqueo, privados y chat compacto. ci/tests/mobile.lua pasó en Linux -mobile con grabación 860. Se vio la interfaz en Xvfb. Pendiente IME Android y validar entradas físicas.

Fase 03 sobre 5abb39e. Android OTClientV8.java, androidwindow.cpp y game_console/game_mobilehud usan editor inferior dedicado y restauran borrador al cancelar. Versión Gradle 1.1.0-alpha.1. Falta validar IME y envío en Android real. Siguiente acción: CI android.

Fase 04 sobre 013a365. game_mobilehud/storage, game_npctrade y game_console. Dos vistas paginadas de contenedores, controles de cantidad y respuestas manuales. El replay abrió y cerró storage. Ajustado margen temporal del runner (esperas absolutas). Pendiente comercio y transferencias reales. Sigue configuración de perfiles.

Fase 05 sobre 1171105. game_actionbar/mobileprofiles.lua, actionbar.lua, actionbar.otmod, game_mobilehud/hud.lua y ci/tests/mobile.lua. Creación, selección, edición, copia, renombrado, eliminación e intercambio JSON. Replay local pasó creación, colisión, recarga, privacidad y validación de objetos y acciones. Falta validar uso físico del editor y varios personajes. Siguiente bloque: contadores visibles, protección de entradas y verificación CI.

Integración sobre 7fab08f. Primera candidata Android 013a365 verificada por CI 50252665750. Alpha.2 añade márgenes de recorte, paginación táctil, opacidad, contadores de elementos visibles, palabras NPC, protección de teclado y prueba de estado de chat. Archivos en android-modern, OTClientV8.java, client_mobile, game_actionbar, game_hotkeys, game_battle, game_console, game_mobilehud y ci/tests. Replay -mobile pasó con lógica de IME simulada. Pendientes Android físico y Windows.

Ajuste compacto sobre 1afe904. Android alpha.2 completó el job de GitHub 50253775203. En la captura, el contenedor derecho cerraba el inventario al reducir la altura. Alpha.3 reserva espacio según altura, alterna minimapa y equipo, añade iconos y limpia arrastre en cancelación. Evita que un NPC cambie la pestaña durante escritura. Replay 860 pasó con geometría y pestaña simuladas.

Pruebas ampliadas en ci/tests y comandos en TEST_PLAN.md. Pendiente validar artefactos de la candidata compacta y documentar resultados finales.
