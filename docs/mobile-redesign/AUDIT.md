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

## Rutas de entrada y datos comprobadas

1. init.lua fuerza layout mobile cuando isMobile es verdadero. game_interface/interface.otmod carga los módulos de juego. client_mobile se encarga del mando superpuesto. El modo -mobile del ejecutable de escritorio activa la interfaz pero conserva el backend de escritorio.
2. En la base, androidwindow.cpp sintetiza botón izquierdo para toque breve, derecho tras 500 ms y arrastre tras más de ocho unidades. uimanager.cpp conserva widgets pulsados por botón. La pulsación secundaria dispara onClick sobre el widget pulsado, mientras actionbar.lua ejecutaba desde onMouseRelease izquierdo. Esto justificó usar el click del ítem virtual.
3. game_console usa pestañas persistentes durante la partida y un UITextEdit con text-auto-submit. En Android, uitextedit.cpp reemplaza el contenido y genera Enter al recibir commitText. Se conserva esa ruta de envío. El callback adicional restaura texto sin enviar.
4. game_battle limita la lista a 30 botones. checkCreatures comprueba piso, vida, alcance, visibilidad y filtros. La navegación añadida conserva su orden y descarta NPC identificados. En servidores antiguos la clasificación de criaturas depende del dato recibido.
5. El protocolo de estadísticas de src/client/protocolgameparse.cpp condiciona stamina a GamePlayerStamina. El valor de capacidad procede de LocalPlayer. Item:getCount() devuelve la pila o una unidad. No es un contador de cargas. Los eventos de equipos y contenedores se agrupan durante 100 ms para refrescar contadores.
6. game_inventory conserva los slots de cabeza, cuerpo, piernas, pies, manos, mochila, cuello, anillo y munición. game_containers crea widgets por slot y maneja sustitución de ventana al navegar. UIItem:onDrop usa la posición real y delega los stacks a game_interface.moveStackableItem.
7. game_npctrade ya recibía dinero, precio, peso y capacidad. El límite usa cantidad negociable, precio y capacidad con las preferencias originales. NPCs usa palabras entre llaves y una pestaña propia en 860. Se mantiene la presentación clásica para mensajes ordinarios.
8. Los perfiles de client_profiles ya se asignaban por personaje y cambiaban varios módulos. game_actionbar guarda slots en actionbar_v2.json. El archivo contiene texto, parámetros y referencias de recursos, por lo que solo se intercambia un subconjunto permitido. Los recursos de juego y las pruebas se mantienen separados del paquete.
