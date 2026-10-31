# Código Lua en archivos y recarga por sala

Todos los módulos se leen exclusivamente de `minigames/<moduleName>.lua`. Los archivos se descubren automáticamente, sin registro manual. MongoDB solo aporta metadatos opcionales de propietario/visibilidad, sin `luaCode`. Un archivo existente nunca se sustituye al arrancar. Un registro antiguo puede importar una sola vez su archivo anterior si falta el canónico; no se reconstruye código desde MongoDB.

## Uso

1. Editar y guardar `minigames/nombre.lua`. Es la única ruta para todos los módulos.
2. Entrar en la sala que se quiere actualizar y ejecutar `/reloadlua` con una cuenta de rango 10.
3. El servidor comunica el resultado y la ruta utilizada. Solo se recarga esa sala. Otras salas que ya ejecuten el mismo archivo continúan con su versión actual; las nuevas ejecuciones leen el archivo actualizado.

No hace falta reiniciar el servidor ni cerrar el cliente después de instalar esta actualización de Java. No hay un observador que recargue automáticamente mientras se escribe un archivo.

## Transición

Se compila primero el archivo con LuaC, sin ejecutar su código ni alterar la sala. El prototipo validado se utiliza directamente en el nuevo intérprete; no se vuelve a leer el archivo entre validar y ejecutar. Los archivos deben ser `.lua`, estar directamente en `minigames/` y no superar 8 MiB. Los enlaces que salgan de ese directorio se rechazan.

Si hay un error de sintaxis, lectura o archivo ausente, se informa del archivo y, cuando lo proporciona el compilador, la línea; la ejecución anterior sigue activa.

Después de validar, se interrumpe cooperativamente la ejecución anterior y se espera su finalización antes de iniciar otra. Si no se detiene en dos segundos, no se inicia una segunda ejecución. Se cancelan las colas y temporizadores del módulo y los temporizadores de sala asociados. Se retiran sus imágenes, textareas, controles de teclado/ratón y los objetos físicos y de chamán registrados. La nueva ejecución vuelve a inicializar el módulo y su ronda, como al cargarlo inicialmente.

Las variables Lua en memoria y la partida de esa sala se reinician. Los datos ya guardados de jugadores, mapas y módulos se conservan. Los scripts cargados directamente en memoria por el editor/eventos (`LUA_THREAD2`) no se recargan desde una ruta antigua.

La validación previa garantiza la compilación, no la corrección del comportamiento del programa. Si el código compila pero falla durante su inicialización, se muestra el error y se limpia esa ejecución fallida; no se promete recuperar automáticamente el estado del módulo anterior. Después de corregir el archivo se puede repetir `/reloadlua` en la misma sala. Un módulo pesado puede comunicar que sigue inicializándose tras veinte segundos; el limitador y los registros existentes siguen activos.

## Pruebas

`VerifyLuaReload` prueba la prioridad del archivo sobre MongoDB, la migración única de un archivo anterior, el cambio de generación sin desconectar jugadores, los errores de sintaxis y lectura que conservan la ejecución anterior, la retirada de recursos, la detención de un callback Lua ocupado, el aislamiento entre dos salas, la restricción de permisos y la recuperación tras un fallo de inicialización. Usa archivos temporales y una colección Mongo simulada, sin modificar cuentas reales. Se pasa además la regresión de la API con Parkour, Powers y Deathmatch.

Los eventos se guardan aparte en `events/` y requieren activación: ver [EVENTOS_LUA.md](EVENTOS_LUA.md).
