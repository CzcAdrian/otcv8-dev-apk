# Decisiones

Conservar el pipeline de la rama y el formato actual de actionbar hasta evaluar exportación. Sustituir únicamente la asignación de contactos Android. El índice NDK no es estable entre eventos. Separar el joystick del ratón permite que el segundo dedo utilice el flujo normal de acciones y arrastre. Mantener widgets y filtros existentes para evitar duplicar el estado de juego.

## Perfiles e intercambio

client_profiles gestiona diez perfiles numéricos y también recarga otras configuraciones. El menú Profiles mantiene el perfil Default en actionbar_v2.json. Las variantes locales viven en mobile-actions.json dentro del perfil numérico, con nombre activo por personaje. Selección explícita sin cambiar opciones de otros módulos. Los nombres son compartidos dentro del perfil numérico. Eliminar requiere confirmación y afecta a todos los personajes que usen esa variante.

Android tiene getClipboardText y setClipboardText vacíos. Se usa el editor de texto nativo para copiar o pegar JSON de hasta 16 KiB. Ejemplo de versión 1:

```json
{"version":1,"slots":{"1.1":{"action":"next"},"1.2":{"item":3031,"use":2}}}
```

Barras horizontales 1–3, posiciones 1–50. action admite previous, attack, next, stop, bag, map, chat. item es el ID del cliente en los datos 860. use vale 1 equipar, 2 usar, 3 sobre uno mismo, 4 sobre objetivo, 5 con mira. spell es el ID del catálogo local sin parámetros. No se exportan mensajes, nombres, rutas, combinaciones físicas ni parámetros. Se rechaza el documento entero si alguna asignación no es compatible. La importación pide nombre nuevo. Windows conserva su formato local. No se ha verificado intercambio con Windows ni otros clientes.
