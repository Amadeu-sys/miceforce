# Una ruta para todos los módulos

Desde el 26 de octubre de 2026 todos los módulos registrados se cargan de:

`minigames/<moduleName>.lua`

Ejemplos: `minigames/parkour.lua`, `minigames/powers.lua`, `minigames/uno.lua` y `minigames/deathmatch.lua`. El salón social usa `minigames/village.lua`. Las salas nuevas, `/module nombre` y `/reloadlua` comparten la misma ruta. El cargador rechaza archivos de subcarpetas. Los nuevos Lua se descubren automáticamente; no requieren registro manual ni reinicio. MongoDB `oyun.minioyun` solo conserva metadatos opcionales; se quitaron los campos `luaCode` y sus rutas se normalizaron.

Se consolidaron las rutas anteriores. Los 19 eventos se separaron en `events/` y sus registros se retiraron de minijuegos. El script pendiente `merchant.lua` se conserva en `tools/lua/pending/`, sin publicarlo. Se eligió el contenido de los archivos que el servidor tenía activos. Village conserva la corrección de inicialización asíncrona que utilizaba la sala social. Las copias divergentes no se mezclaron ni se eligieron por fecha.

Las carpetas `minigames/local/` y `minigames/sources/`, sus aliases redundantes y las variantes originales de `data/*.lua` se archivaron en `respaldos/lua-rutas-20261026T123416862485Z.zip`. El ZIP incluye los archivos anteriores, los registros originales y un informe con las rutas y hashes elegidos. No se modificaron datos de jugadores, mapas ni partidas guardadas.

`tools/lua/upstream/` conserva los repositorios de desarrollo y las fuentes de compilación; el servidor no ejecuta módulos desde allí. El constructor de Powers solo genera `minigames/powers.lua`. Los registradores de módulos y UNO no crean copias ni guardan código en MongoDB.

## Para actualizar otra instalación

1. Detener su servidor y copiar la actualización, incluidos `minigames/`, `src/`, los registradores y el documento presente.
2. Compilar la source Java.
3. Ejecutar desde la raíz `python tools/local/unificar-minijuegos.py --apply --prefer-root`. Esta opción conserva los Lua nuevos de la actualización en la raíz, cambia los registros de su MongoDB y archiva las copias anteriores antes de retirarlas. Requiere el pymongo que ya usan los registradores existentes.
4. Iniciar el servidor. El arranque también normaliza rutas antiguas y no sobrescribe un archivo canónico existente. Si un registro no tiene archivo disponible, se informa y no se publica; no se reconstruye desde código antiguo de MongoDB.

La herramienta valida que todas las rutas afectadas permanezcan en esta source y comprueba el contenido del ZIP antes de retirar originales. Sin `--apply` muestra el plan y no cambia archivos ni la base. Si hay un repositorio de desarrollo antiguo dentro de `minigames/upstream/`, se mueve fuera de la carpeta de ejecución; si la ubicación de herramientas ya existe, se conserva en `respaldos/`.

La herramienta de migración también separa los eventos. Su funcionamiento y activación se describen en [EVENTOS_LUA.md](EVENTOS_LUA.md).
