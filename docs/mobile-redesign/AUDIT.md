# Auditoría en 7aefba6285afba64396fd90d59269e0257b0bffe

Checkout limpio de feature/android-mobile-redesign. El checkout inicial work estaba en ba5aa28. No mezclar esas ramas.

|Clase|Área y archivos|Hallazgo|
|---|---|---|
|1 reutilizable|init.lua, modules/*/*.otmod, layouts/mobile/styles|Carga por módulos y estilos móviles. g_settings conserva opciones.|
|2 adaptar|src/framework/platform/androidwindow.cpp, ui/uimanager.cpp|POINTER_INDEX cambia al levantar un dedo. MOVE solo consulta un índice. MouseTouch2/3 generan click pero no la liberación izquierda de actionbar. Falta CANCEL.|
|2|client_mobile/mobile, game_walking|Keypad derecho de ocho direcciones y repetición mientras se pulsa. Dependencia de MouseTouch global.|
|2|game_interface, game_topbar, game_healthinfo|Acciones Use, Attack, Follow, Look, Chat y paneles anclados. LocalPlayer expone vida, maná, nivel, porcentaje, stamina y capacidad.|
|2|game_battle/battle.lua|Lista filtrada y ordenada cada 100 ms. Resalta siempre el primero en móvil. No hay selección manual independiente.|
|2|game_actionbar, game_hotkeys|50 posiciones por barra, desplazamiento, objetos, hechizos, texto y atajos. Bloqueo no evita menú contextual.|
|2|game_console, android/otclientv8/src/com/otclientv8/OTClientV8.java|Canales, privados y NPC. showTextEdit usa AlertDialog con OK/Cancel sin informar insets.|
|1|game_inventory, game_containers, game_interface, gamelib|Equipo, cantidades de stacks, contenedores anidados, menú, arrastre y división. Cuerpo y depot son contenedores del servidor.|
|2|game_npctrade, game_playertrade|Compra, venta y comercio manual. Revisar área táctil y entrada de cantidades.|
|2|game_skills, game_questlog, game_viplist, game_minimap, game_outfit, game_interface|Ventanas y acciones de party existentes. Validar tamaño y scroll con teclado.|
|3 implementar|HUD y perfiles|Avisos privados limitados, navegación explícita, modo de organización e intercambio validado por perfil.|
|4 limitado|game_protocol y src/client/protocolgameparse.cpp|860 no garantiza duración, cargas ni contenido de bolsas cerradas. Evitar inferir existencias totales.|
|1|.github/workflows/build-on-request.yml|workflow_dispatch windows/android/both. Android moderno usa Java y recursos de android/otclientv8, Gradle 8.9, SDK 35, NDK 28.2.13676358, arm64, verificación ELF, firma y alineación. Windows usa VS. ci/package.py excluye DAT/SPR.|
