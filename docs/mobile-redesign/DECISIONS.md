# Decisiones

Conservar el pipeline de la rama y el formato actual de actionbar hasta evaluar exportación. Sustituir únicamente la asignación de contactos Android. El índice NDK no es estable entre eventos. Separar el joystick del ratón permite que el segundo dedo utilice el flujo normal de acciones y arrastre. Mantener widgets y filtros existentes para evitar duplicar el estado de juego.

## Perfiles e intercambio

client_profiles gestiona diez perfiles numéricos y también recarga otras configuraciones. El menú Profiles mantiene el perfil Default en actionbar_v2.json. Las variantes locales viven en mobile-actions.json dentro del perfil numérico, con nombre activo por personaje. Selección explícita sin cambiar opciones de otros módulos. Los nombres son compartidos dentro del perfil numérico. Eliminar requiere confirmación y afecta a todos los personajes que usen esa variante.

Android tiene getClipboardText y setClipboardText vacíos. Se usa el editor de texto nativo para copiar o pegar JSON de hasta 16 KiB. Ejemplo de versión 1:

```json
{"version":1,"slots":{"1.1":{"action":"next"},"1.2":{"item":3031,"use":2}}}
```

Barras horizontales 1–3, posiciones 1–50. action admite previous, attack, next, stop, bag, map, chat. item es el ID del cliente en los datos 860. use vale 1 equipar, 2 usar, 3 sobre uno mismo, 4 sobre objetivo, 5 con mira. spell es el ID del catálogo local sin parámetros. No se exportan mensajes, nombres, rutas, combinaciones físicas ni parámetros. Se rechaza el documento entero si alguna asignación no es compatible. La importación pide nombre nuevo. Windows conserva su formato local. No se ha verificado intercambio con Windows ni otros clientes.

## Interacción

- El backend Android copia coordenadas antes de devolver el evento al sistema y entrega los cambios al dispatcher por ID. Hay un dueño del joystick, un puntero principal con arrastre y dos contactos de toque adicionales. El resto se ignora. No se pretende permitir dos arrastres simultáneos. La liberación del pad detiene el temporizador sin ordenar otro paso.
- La selección compacta refleja el orden de game_battle. No elige enemigos al aparecer. Si el objetivo deja de ser válido se pierde la selección. La acción de hechizo ya no ordena un giro adicional. El servidor sigue siendo la autoridad de cooldown y uso.
- El editor solo se especializa para consoleTextEdit. El indicador 2 distingue el compositor del editor normal y del multilínea. Android utiliza una franja inferior con IME sin extracción a pantalla completa. La posición se mide frente al decorado de la actividad. Desde API 30 se observa WindowInsets.Type.ime, en API 26–29 la altura visible es una aproximación. Hay que validar teclados flotantes, ocultación por gestos y retorno desde segundo plano.
- La organización usa vistas de UIItem sobre posiciones reales. Los controles respetan los contenedores abiertos por el jugador. El cierre de Back no solicita cerrar los contenedores. Las cantidades usan el flujo existente de UIItem y moveStackableItem.
- En 360 píxeles lógicos de alto no caben a la vez el equipo de 200, la cabecera de 32 y el mando de 150. La captura de la segunda candidata mostró cierre de equipo al reducir altura. La tercera reserva 120 para el mando a esa altura y alterna mapa y equipo.
- La prueba de perfiles usa una HOME temporal. La de NPC Trade inyecta ofertas en el modelo local y no llama a buyItem ni sellItem. No se añadieron cambios de red, protocolo, servidor, base de datos o MyAAC.
