# Classic Mobile · 8.60 apaisado

Mantener 100.91.204.103, login 7171, game 7172 y protocolo 860. Windows y release/v1.0.0 quedan fuera de los cambios funcionales. Una pulsación equivale a una intención manual. Sin automatización ni servicios nuevos.

- Mapa central, paneles grises plegables independientes, texturas del cliente, nivel y progreso, stamina y capacidad arriba. Vida y maná centrados. Voz deshabilitada. Menú, avisos, chat, skills y minimapa. Respetar recortes de pantalla.
- Battle izquierda con selección distinta del ataque. Anterior/siguiente solo seleccionan salvo preferencia explícita. Use, Attack, Follow y Look. Equipo y loot derechos, joystick inferior derecho y barra horizontal protegida.
- Chat cerrado, abierto sin teclado y con IME nativo sobre el borde inferior. Conservar borrador, pestaña e historial. Dos privados al 75% durante cinco segundos. Respuestas NPC manuales y comercio con cantidades, precio y confirmación.
- Modo temporal de organización con origen y destino, stacks parciales y retorno rápido. Contadores solo sobre datos observados.
- Edición explícita y protegida al salir. Perfiles por personaje con creación, selección, copia, renombrado, borrado e intercambio versionado sin secretos ni sobrescrituras silenciosas.
- Primera candidata 1.1.0-alpha.1 condicionada a compilación. Solo el propietario valida estabilidad en dispositivo.

## Guía de la candidata

El HUD se activa en Android y en el modo de pruebas -mobile. Los textos de los controles siguen el idioma inglés del cliente base. El menú principal oculta la barra clásica durante el juego y permite recuperarla con Classic toolbar. Al salir se restaura la barra de inicio.

|Zona|Uso|
|---|---|
|Arriba|Menu abre opciones secundarias. La barra dorada indica nivel y avance, STA horas y minutos de stamina, Cap la capacidad entera. Cap se marca por debajo de 50. Los dos controles grises de voz están deshabilitados. La campana dorada permite avisos privados. Chat muestra su recuento.|
|Centro|Rojo para vida y azul para maná, con valores actuales y máximos. Los privados duran cinco segundos y la pulsación abre su pestaña. La campana silencia las burbujas y mantiene el contador.|
|Izquierda|La cabecera de Battle List pliega las primeras filas. Anterior y siguiente recorren todas las criaturas elegibles según filtros y orden. Dorado señala la selección y rojo el ataque. Attack actúa sobre la selección y Stop cancela ataque. Targets cambia entre selección y ataque inmediato por pulsación. Battle filters abre la lista completa.|
|Derecha|Los botones de mapa y mochila alternan ventanas. Si quedan menos de 355 píxeles lógicos sobre el joystick tras descontar la cabecera, se alternan las dos vistas. Joystick opacity recorre 50, 75 y 100 por ciento.|
|Abajo|Flechas para avanzar por páginas. Menu → Edit hotkeys habilita el borde dorado, la asignación por toque y el arrastre. Combat / Interface asigna objetivos y ventanas. Save hotkeys vuelve a bloquear. Los números cuentan unidades visibles en equipo y contenedores abiertos, incluidos depot y cuerpos. Se resaltan de una a cinco unidades. No son una garantía de disponibilidad para usar.|
|Chat|Tocar Chat muestra historial y pestañas. Solo tocar la entrada abre el editor de Android. Send o Enter envían. Al ocultar el teclado se debe conservar el borrador. Las respuestas cortas aparecen en NPCs.|
|Objetos|Abrir las bolsas o el depot en el juego antes de Menu → Backpacks / Depot. Cada selector muestra el ID del contenedor abierto. Up sube de nivel. Las páginas muestran 24 posiciones. Arrastrar una pila utiliza el diálogo de cantidades habitual. Back cierra la vista auxiliar.|
|Perfiles|Profiles permite crear, duplicar, renombrar, borrar con confirmación, seleccionar y transferir JSON. Para editar un perfil, seleccionarlo y usar Edit hotkeys. El alcance del formato consta en DECISIONS.md.|

No hay captura de audio, conexión de voz ni sonidos nuevos. No se infieren cargas, duración o existencias de bolsas cerradas. Los datos de la grabación y las ofertas de prueba no se empaquetan.
