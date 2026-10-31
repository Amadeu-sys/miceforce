# Powers: integración de prueba

Fuente: https://github.com/a801-luadev/powers, commit `0099ca353640add9b744b7db780125d849114e9e`.
Código original por Bolodefchoco; se conserva dentro de tools/lua/upstream/powers/src. No se descargó el historial de builds ni se instalaron dependencias.

Archivo activo: minigames/powers.lua. MongoDB: oyun.minioyun, moduleName=powers, path=minigames/powers.lua, owner=Idekas. Solo se carga minigames/powers.lua; MongoDB no guarda ni sobrescribe código.

Reconstruir con `python tools/local/compilar-powers.py`: concatena los 125 archivos en el orden del builder.lua original y los mismos separadores, sin necesitar un intérprete Lua ni paquetes nuevos. Después de editar basta con /reloadlua en la sala. registrar-minijuegos.py conserva la ruta principal y propietario de powers.

Datos locales: game.lua_files, ámbito author:idekas, slot 7 para mapas/permisos/baneos y slot 8 para clasificación. El inicializador solo insertó slots ausentes, sin sobrescribir datos existentes. Formatos iniciales portables en data/powers/initial-files.json. La clasificación empieza vacía; no se importaron perfiles, puntuaciones ni permisos ajenos.

La rotación de prueba usa 16 mapas existentes de game.maps con perm=3 y spawn DS: son mapas locales de survivor adecuados como base de pruebas, no la lista oficial de #powers. No se cambió su XML ni permiso. En otra instalación deben revisarse esos IDs y actualizar el slot 7 si difieren. La configuración de runtime author/author_id corresponde a Idekas, ID 1 en esta base; debe ajustarse si el ID del administrador es diferente en otra instalación.

Adaptaciones en los archivos originales:

- main.lua: propietario de runtime local; se conserva atribución del autor original.
- api/transformice.lua: nombres locales sin discriminador se muestran con 0000; los comandos resuelven Nombre#0000 al Nombre existente cuando corresponde.
- enums/colors.lua: no se insertan claves nuevas durante next sobre la misma tabla; así no se procesa una cadena como color numérico en LuaJ.
- leaderboard.lua: admite clasificación vacía sin inventar un jugador de ejemplo.
- api/data.lua: arranca el índice de mapas al cargar la primera rotación; el planificador de guardados usa 60,5 s para respetar el cooldown local de saveFile. Las cargas conservan 32,5 s del módulo.

Prueba ejecutada con el motor real y fixtures aislados: carga completa, eventos de datos de jugador, slots 7 y 8, avance de temporizadores, petición de mapa local, ayuda/poderes/clasificación y ataque con espacio que genera el objeto de colisión tipo 6000. Se simulan las operaciones SQL y la carga de mapas; no equivale a una partida completa con clientes reales. VerifyLuaApi recibe la ruta de parkour y como segundo argumento la de powers. No se afirma que todos los poderes hayan sido validados.

Prueba en juego: `/sala #powers`. Esperar la carga de datos, cerrar los menús y pulsar espacio para el ataque inicial. La carga de la clasificación se programa unos 32,5 s después del primer archivo. El módulo conserva cuatro jugadores únicos para guardar estadísticas y su progreso por nivel. Puede usarse una sala `#powers1freemode` para probar poderes sin sus requisitos de nivel, según el modo libre original; no guarda estadísticas normales.

Se detectó que la tabla minigames de esta instalación no tiene una clave única y contiene versiones duplicadas de datos de parkour: se deja anotado para corregir y validar la persistencia por jugador antes de dar por completada esa parte. No se borraron filas ni se migró el esquema durante esta integración.

## Búsqueda de deathmatch

Se conservaron las copias actuales de minigames/deathmatch.lua y minigames/local/deathmatch.lua.

- Hilo oficial histórico, autores y funcionamiento: https://atelier801.com/topic?f=6&t=585217.
- Publicación con código antiguo: https://atelier801.com/topic?f=6&t=875875. No se ha confirmado que sea el código oficial actual.
- Se revisó también https://github.com/Lautenschlager-id/Transformice/tree/master/Modules; su listado no contiene Deathmatch.

No se encontró una publicación verificable de la versión actual de Deathmatch en las búsquedas realizadas. No se sustituyó el módulo existente por una copia de procedencia/versionado inciertos.

## Correcciones del arranque y gráfico del láser

La adaptación de arranque en src/api/data.lua ahora pide el primer mapa del pool local directamente, en lugar de marcar un índice activo y terminar la ronda inicial con setGameTime(0). No se modificó el guard EVT_L ni el código de los poderes. La familia invisible 6000–6099 se representa mediante una sustitución gráfica transparente nativa desde Room.java, manteniendo el cuerpo físico. Detalles y pruebas: docs/PARTICULAS_LUA.md.
