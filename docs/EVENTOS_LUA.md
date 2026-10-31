# Minijuegos automáticos y eventos activables

La referencia local Hypeforce recorre `minigames/*.lua` al construir la lista (`Client.java`, `sendRoomsList`) y busca el archivo, con coincidencia de nombre sin distinguir mayúsculas, cuando entra un jugador (`Room.java`, `findLuaMinigame` y `findLuaMinigameFile`). No necesita un registro Mongo por archivo.

Miceforce ahora descubre los Lua directamente en `minigames/` al arrancar, abrir la lista, ejecutar `/module` o entrar en una sala `#nombre`. Un archivo nuevo se puede usar sin editar MongoDB ni reiniciar. Si la sala ya existía sin módulo antes de copiar el archivo, la próxima entrada también lo detecta. Las salas que ya ejecutan código conservan su ejecución hasta `/reloadlua`. Se prefieren nombres simples sin espacios: `ejemplo.lua` se abre con `/sala #ejemplo`. Si dos nombres se solapan con sufijos numéricos, se elige la coincidencia exacta o más larga.

MongoDB solo aporta metadatos opcionales de los módulos existentes, como el propietario y visibilidad. Un archivo nuevo no necesita una fila en MongoDB; tiene un espacio de datos propio `module:minigames/nombre.lua`. La detección no cambia los datos persistentes ni el propietario de los módulos existentes. `/module nombre` conserva sus permisos actuales.

## Eventos

Los 19 scripts clasificados previamente como eventos y mapas especiales están en `events/`, fuera de la carpeta de minijuegos. No se descubren como módulos, no aparecen en `/module` ni en la lista de minijuegos y no se ejecutan solo por copiarlos. Sus antiguos registros de minijuego se retiraron, conservados en los ZIP de `respaldos/lua-eventos-*.zip`. El mapa especial 570531 se guarda como `events/@570531.lua`, compatible con la ruta de eventos de mapas. El script pendiente `merchant.lua` se conserva en `tools/lua/pending/`, sin publicarlo.

Comandos de administrador (rango 10):

- `/eventos`: lista los archivos de `events/` y su estado.
- `/eventos activar nombre`: valida la sintaxis y añade el evento a la selección activa.
- `/eventos desactivar nombre`: lo retira de la selección para próximas ejecuciones.
- `/enableevent`: conserva el interruptor global de eventos automáticos.
- `/force_event`: conserva la solicitud de un evento activo en el próximo cambio de ronda.

La selección se guarda en `data/lua-events.json`. Inicialmente está vacía: ningún evento se activó durante esta actualización. La activación no inicia inmediatamente el evento en todas las salas. La rotación usa el mecanismo que ya existía: al cambiar de ronda, con eventos globales habilitados, salas oficiales normales/Vanilla, al menos siete jugadores según el contador existente y el intervalo configurado (por defecto 40 minutos más hasta 20 aleatorios). Una solicitud forzada omite ese filtro, como antes, pero solo selecciona archivos activados. Desactivar un evento no interrumpe la ronda en curso. La rotación especial de mapas también comprueba que el evento `@ID` esté activado.

Se conserva el emisor `runEvent` con `LUA_THREAD2`, el temporizador por sala y la identidad histórica `mg17` para `vday_event`. Otros eventos utilizan su nombre como identidad y guardan archivos de datos en `event:nombre` desde el inicio. No se modificaron premios ni catálogos de cada evento; su autorización de regalos sigue siendo la configurada en la API.

## Pruebas

`VerifyModuleDiscovery` prueba un archivo nuevo sin ninguna colección Mongo, carga por `/module` y sala, recarga, nombres con mayúsculas/sufijos, listado y retirada del archivo. `VerifyLuaEvents` usa una configuración aislada para comprobar separación, inactividad inicial, activación persistente, ejecución real por `LUA_THREAD2`, aislamiento de datos y rechazo de sintaxis inválida. Las pruebas no activan eventos ni modifican cuentas en la instalación real.
