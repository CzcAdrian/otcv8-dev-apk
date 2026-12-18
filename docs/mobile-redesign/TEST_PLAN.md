# Aceptación

Separar resultados de scripts locales, compilación CI y pruebas físicas. Sin credenciales en logs.

1. Android y Windows con recursos autorizados, importar, autenticar, entrar, salir y reconectar. Comparar endpoint y protocolo con la base.
2. Probar en ambas órdenes joystick y poción, hechizo o target. Levantar primero cada dedo, cambiar índices, pulsar y cancelar, perder foco, teclado, volver. Ningún paso residual ni acción duplicada.
3. Alternar filtros y objetivos muertos, desaparecidos y fuera de rango. Comprobar selección, ataque, parada y bloqueo de edición con tap, arrastre y pulsación larga.
4. Formatos 16:9 y 20:9 con recorte. Plegar y restaurar paneles. Comparar barras con estadísticas y medir FPS antes y después.
5. Abrir chat sin IME, escribir, ocultarlo, comprobar borrador e historial. Enviar una vez. Tres privados y campana apagada. Comprobar que los márgenes no interceptan toques.
6. NPC Hi/Trade/Yes/No/Bye, compra y venta parcial y límite de oro/capacidad. Organizar dos bolsas, depot, cadáver, stacks y reemplazo manual. Revisar skills, quests, VIP, party, outfit, trade y mapa.
7. Perfiles por personaje, reinicio, copia, edición, borrado y round trip. Rechazar versión desconocida, claves privadas y colisiones. Verificar ausencia de acciones automáticas.

## Ejecución local

Desde la raíz en Bash con g++, Lua 5.1, Xvfb, 7-Zip y un ejecutable de Linux compilado. Los fixtures de tests.7z solo se extraen en un directorio temporal. No se copian a artefactos. En esta máquina:

```bash
source /workspace/.otc/env.sh
g++ -std=c++17 -Wall -Wextra ci/tests/android_contacts.cpp -o /tmp/otc-contacts && /tmp/otc-contacts
lua5.1 ci/tests/joystick.lua
cmake --build "$D/linux" -j4
ci/tests/replay.sh "$D/linux/otclient" "$P/lib/7zip/7z"
python3 ci/package.py --output /tmp/otc-mobile-ui.zip
```

El test C++ cubre el asignador de contactos sin NDK. joystick.lua usa reloj y funciones de movimiento simuladas. replay.sh lanza dos procesos con HOME independientes y exige código cero e inicio y fin de cada prueba. El primer proceso usa escritorio Linux y el segundo activa -mobile. Ninguno valida la conexión Tailscale, JNI ni un teclado físico. El minimapa inicial puede avisar de archivo ausente en el HOME vacío. La suite tradicional test.lua con bot es independiente.

El replay móvil comprueba presencia del HUD, hit test del joystick, datos de vida, edición protegida, avisos, navegación sin ataque, validación JSON, recuperación local, apertura de organización, borrador y pestaña con insets simulados, precios y límites de ofertas simuladas, y separación del inventario en 640 × 360. Usa escala 2 por el mínimo de altura de X11 y vuelve a comprobar en 800 × 360. No se envía una operación de comercio.
