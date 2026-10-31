# Auditoría de seguridad y recursos Lua — 26/10/2026

Se revisaron el entorno que carga JsePlatform, las superficies tfm.exec/tfm.get/ui/system/mf, bibliotecas primitivas, carga de scripts y mapas, almacenamiento SQL, entradas del cliente, hilos, supervisor y cierre/recarga. Esta revisión identifica y prueba fallos concretos; no es una garantía de ausencia de vulnerabilidades ni una certificación de compatibilidad de cada función con TFM.

## Correcciones

- **Aislamiento entre salas:** el metatable de cadenas de LuaJ referenciaba la tabla `string` del primer entorno. Ahora cada entorno utiliza su tabla durante la ejecución; modificar `string.upper` o agregar métodos con `cadena:metodo()` solo afecta a ese entorno. El contexto de ejecución se restaura al salir, incluso por error. Las tablas de `tfm.get.room.objectList` también son instantáneas: escribirlas no modifica el estado Java.
- **Memoria y cálculos nativos:** `string.rep` comprueba el tamaño con aritmética de 64 bits, acepta repeticiones negativas como cadena vacía y soporta separador. Concatenaciones/buffers de cadenas están limitados a 8 MiB. `table.unpack` y `string.byte` admiten hasta 65.536 resultados. `table.concat` valida rangos de hasta un millón de entradas y evita desbordar el índice final. Patrones tienen presupuesto de un millón de pasos y profundidad 128; búsquedas literales, 16 millones de comparaciones. La profundidad de llamadas Lua está limitada a 256.
- **Interrupción:** `pcall`, `xpcall` y el intérprete ya no convierten la orden de cierre del servidor en un error Lua recuperable. Los patrones y búsquedas comprueban interrupciones dentro del trabajo nativo. Se conserva el supervisor de tiempo y llamadas existente.
- **Eventos entrantes:** cada intérprete dispone de una cola no bloqueante de 1.024 eventos. Al saturarse rechaza los nuevos y registra una advertencia limitada en frecuencia; la cola no crece sin control ni desconecta al cliente por una excepción de capacidad. No es una garantía de entrega bajo saturación. La cola global de tareas SQL ya tenía límite de 256 y se mantiene.
- **Cierre y errores:** el cierre interrumpe el hilo, lo retira del supervisor y limpia colas/timers/UI. Tanto el ejecutor de archivos como el interactivo limpian ejecuciones que terminan con errores. Una parada explícita para `/reloadlua` conserva la limpieza a cargo del recargador después de `join`, evitando una carrera. El supervisor tolera entradas finalizadas o sin sala.
- **Seguimiento de objetos:** las imágenes se retiran del registro al eliminarlas; identificadores compartidos entre destinatarios se conservan hasta retirar el último. También se retiran joints y grounds eliminados globalmente. Se limita a 4.096 imágenes, textareas, grounds, joints u objetos de chamán vivos por categoría, 256 NPC modernos, 4.096 nombres de comandos y teclas en 0..255. Se liberan registros de controles/jugador al salir.
- **Paquetes:** se comprueba el tamaño UTF modificado de Java antes de reservar buffers de paquetes con texto. Los valores nulos, caracteres NUL y Unicode no eluden el máximo de 65.535 bytes. Las transformaciones de imágenes rechazan NaN e infinito antes del envío.
- **Persistencia:** se valida nombre de jugador, tamaño de datos y capacidad UTF-8 de la columna TEXT. Los archivos compartidos validan propietario/número/tamaño también en la capa SQL. Los ResultSet se cierran explícitamente. Un evento utiliza su espacio de datos desde su inicialización, antes de cambiar el indicador de sala.
- **Progreso repetido:** la tabla local `minigames` no tiene clave única. El anterior INSERT con ON DUPLICATE KEY creaba nuevas filas en cada guardado. Ahora se consulta y actualiza dentro de una transacción, serializando escritores de este proceso; si no existe el jugador en ese módulo se inserta. Todas las copias históricas coincidentes se actualizan al próximo guardado. No se eliminó ninguna fila real ni se eligió un progreso antiguo como ganador. Instalaciones con varios procesos escribiendo simultáneamente siguen necesitando una migración de clave única: esta revisión no la aplica automáticamente.
- **Inventario/títulos:** no se aceptan cantidades negativas o cero para otorgar/eliminar consumibles, ni sumas que desborden int32. Las restricciones para títulos normales se aplican también a cuentas desconectadas; un nombre inexistente no produce NullPointerException.
- **XML y compresión:** se prohíben DOCTYPE, entidades externas, DTD externos, XInclude y acceso a esquemas externos. `newGame` valida XML y códigos numéricos antes de modificar el mapa. Máximo de XML: 1.048.576 caracteres. El compresor Deflater se libera en `finally`, también si falla el envío.
- **Carga interactiva:** se aplica un intervalo de dos segundos por cuenta; el código de tribu utilizaba dos milisegundos. También se acota la longitud de código a 8 MiB de caracteres. Los permisos de cargar Lua y la separación de scripts administrativos se conservan.

## Comprobaciones

- `VerifyLuaSafety`: superficie de sandbox, asignaciones desmesuradas, patrones costosos, recursión, XML externo, aislamiento entre dos VM, instantáneas de objetos, saturación de eventos, miles de imágenes creadas/eliminadas, cantidades negativas/desbordamientos, persistencia inválida e interrupción dentro de pcall/xpcall. Comprueba limpieza del ejecutor interactivo al fallar la inicialización.
- Con `--storage` utiliza una **tabla TEMPORARY de una conexión aislada** a MySQL: prueba guardados repetidos, duplicados históricos y separación entre módulos. La tabla real queda intacta y la temporal desaparece al cerrar la conexión.
- Regresiones existentes: `VerifyLuaApi` con Parkour, Powers y Deathmatch; `VerifyLuaReload`, `VerifyModuleDiscovery`, `VerifyLuaEvents` y `VerifySalon801`.
- Las pruebas de errores intencionados pueden emitir advertencias de cola llena, archivo ausente o sintaxis incorrecta. No se silencian los errores del protocolo de producción.

## Límites de la protección

`io`, `package`, `require`, `luajava`, `loadfile`, `dofile`, ejecución de procesos y acceso de depuración que permita cambiar hooks no están expuestos. Los scripts enviados desde el cliente usan el modo restringido; los Lua instalados en disco siguen siendo extensiones confiadas del administrador y conservan las funciones privilegiadas existentes. No se ha convertido en administrador a los scripts de tribu.

LuaJ comparte la JVM del servidor: estos límites evitan los casos probados, pero **no establecen una cuota total de memoria por VM**, ni aíslan completamente todos los fallos de JVM o el consumo acumulado de muchas salas. Para aceptar código hostil con aislamiento fuerte se necesitarían procesos separados con cuotas de memoria/CPU. No se presenta esta actualización como un sandbox infalible.

Los límites son protecciones locales documentadas; no se afirma que sean exactamente los límites oficiales de TFM. Los módulos de prueba actuales los respetan. No se editaron sus Lua para esconder errores.

## Archivos de producción editados directamente

`src/main/java/core/org/luaj/vm2/`: `Buffer.java`, `Globals.java`, `LuaClosure.java`, `LuaString.java`, `LuaTable.java`.

`src/main/java/core/org/luaj/vm2/lib/`: `BaseLib.java`, `LimiterLib.java`, `L_Room.java`, `StringLib.java`.

`src/main/java/main/`: `veritabani/LuaData.java`, `mfserver/main/MFServer.java`, `mfserver/main/Room.java`, `mfserver/net/PlayerConnection.java`, `mfserver/util/LUA_THREAD.java`, `mfserver/util/LUA_THREAD2.java`.

Las versiones previas disponibles se conservaron comprimidas en `respaldos/lua-seguridad-20261026T174017Z.zip`. La carpeta de entrega contiene las fuentes actualizadas: deben compilarse en la otra instalación.
