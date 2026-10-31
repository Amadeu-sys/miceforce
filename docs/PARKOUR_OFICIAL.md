# Parkour oficial: compilación para pruebas

Poderes de objetos (24/10): ExecLib.addShamanObject trataba el octavo argumento como un nombre de jugador, aunque parkour pasa una tabla de opciones. El binding ahora acepta la tabla y transmite contactListener al primer Boolean del packet 5,20; la SWF usa ese flag para asignar el ID de contacto al cuerpo físico después de crearlo. Las firmas Java anteriores y el destino String privado se conservan. VerifyLuaApi reproduce la llamada de la caja con opciones y valida el packet completo; VerifyShamanObjects también pasa. El icono inferior de parkour es un indicador de cooldown generado antes de ejecutar el efecto. La caja pequeña dura 3000 ms y tiene 10000 ms de cooldown. Sigue pendiente implementar las velocidades fijas fixedXSpeed/fixedYSpeed de opciones; aceptar la tabla y contactListener no implica que todas sus propiedades estén cubiertas. Contrato de tabla: https://atelier801.com/topic?f=6&t=896486.

Inicio de jugadores (24/10): Room.addClient ya no encola un segundo eventNewPlayer en el callback de create_lua para el primer jugador. El módulo ya inicializa a quienes están en room.playerList al cargar, como parkour al final de su script. Las entradas a un Lua que ya está funcionando conservan su eventNewPlayer habitual. Se elimina la causa compartida de dobles bienvenidas en módulos con inicialización propia, sin filtrar mensajes repetidos. VerifyLuaApi comprueba una sola bienvenida del parkour real durante la carga aislada; la confirmación del flujo de entrada con cliente real queda pendiente.

Repositorio: https://github.com/a801-luadev/parkour

Commit descargado: `43845b6ec2c9dd84b516f70d90e906e467235346`.
Fecha de preparación: 24/10/2026.

La source está en `tools/lua/upstream/parkour`, partiendo del commit indicado. Se ejecuta su builder.py sin polyfill; la adaptación local posterior permite el permiso P50 además del P41 en modes/parkour/maps.lua. Usa exclusivamente la biblioteca estándar de Python; no se instaló aiotfm ni otra dependencia. El requirements.txt del repositorio no es necesario para ese ensamblado.

El resultado builds/latest.lua se copia únicamente sobre minigames/parkour.lua. Tras la adaptación P50, las tres copias contienen los mismos 928147 bytes, SHA256 `118f21c375bd987c9429903b7e6010121f56c3a6c23ca1a979d4f41b89def136`. El registro MongoDB solo conserva metadatos, sin código.

El registro existente `oyun.minioyun`, moduleName=parkour, ahora usa `path=minigames/parkour.lua` y contiene el código oficial actualizado en luaCode. Se conserva el resto de sus metadatos. También se actualiza registrar-minijuegos.py para que parkour siga apuntando a la ruta principal al reparar módulos. Las versiones anteriores y el documento previo están respaldados en `build/parkour-backup`, sin copiar cuentas ni otras colecciones.

## Verificación

El Lua completo compila con el compilador real del servidor: 821 prototipos de función. Las primeras entradas reales revelaron fallos de arranque en la API, corregidos en los bloques 17 y 18 de docs/LUA_API.md. La segunda corrección normaliza el prefijo interno EN/ES a en/es en la API. La prueba ahora reproduce ese nombre y usa el mismo cargador InputStream del servidor: con jugador simulado muestra bienvenida, procesa datos y pide el P50 4895. Falta confirmar visualmente la nueva entrada y completar una partida.

La primera compilación reveló dos fallos del compilador incluido en Miceforce:

- LexState contaba las variables activas de funciones externas dentro del límite de la función actual. Se resta firstlocal, manteniendo 200 locales por función. Base: parser oficial Lua 5.2.4, https://www.lua.org/source/5.2/lparser.c.html (new_localvar).
- FuncState generaba el error de límite usando un campo L sin inicializar; ahora usa ls.L, como la implementación de LuaJ: https://github.com/luaj/luaj/blob/master/src/core/org/luaj/vm2/compiler/FuncState.java.

VerifyParkourBuild comprueba que tres ámbitos con 80 locales cada uno compilan y que una función con 201 locales falla mediante LuaError, no NullPointerException. También pasan VerifyLuaApi y VerifyShamanObjects. Las correcciones están integradas en los archivos de producción existentes y en el JAR seleccionado para el siguiente arranque; no se reinició Miceforce durante esta preparación.

## Mapas y datos iniciales

Consulta de solo lectura a `game.maps WHERE perm=50`: 24 mapas. IDs exportados en `data/parkour/maps-p50.json`: 4873..4897, excepto 4888. No se modificó ningún mapa ni se asignó dificultad a estos mapas sin datos que la justifiquen. Se inició únicamente MySQL local para hacer la consulta.

El repositorio sí incluye plantillas scripts/file_*.lua, que su polyfill de desarrollo carga automáticamente. El build normal no incluye ese polyfill ni crea esos archivos por sí solo. La afirmación inicial de que no existían plantillas en GitHub era incorrecta.

Se prepararon y almacenaron los cinco archivos en game.lua_files mediante el FileManager original del módulo:

- 17: los 24 P50 en maps (rotación base de pruebas); maps2..maps5 y map_polls vacíos, sin inventar una clasificación por dificultad. Administradores: Idekas y su representación Idekas#0000; no se importan rangos del equipo de TFM.
- 54: tienda de la plantilla oficial: 218 skins del módulo, last_id=231. No es la tienda general de Transformice.
- 77: clasificaciones vacías y marca temporal semanal inicial, sin jugadores de ejemplo.
- 63: sanciones vacías, sin las sanciones ficticias de desarrollo.
- 51: NPC de la plantilla oficial; su prueba requiere el modo village del módulo.

El propietario de parkour es Idekas, por indicación del usuario, y su ámbito de archivos es author:idekas. Los cinco archivos se copiaron y verificaron desde el ámbito anterior author:sevenops sin alterar su contenido. Los originales se conservan para no afectar otros módulos que todavía compartan ese propietario. registrar-minijuegos.py conserva Idekas para parkour en futuras reparaciones. El preparador consulta el propietario registrado en cada ejecución. data/parkour/initial-files.json contiene la configuración inicial portable. LuaData.initializeFile solo crea slots ausentes o vacíos; no reinicia archivos con datos.

Cada archivo guardado se volvió a leer de la base real y se validó con el lector y esquema originales. Se corrigieron eventFileLoaded/eventFileSaved para emitir IDs String ("17"), que requiere la tabla filemanagers del módulo. VerifyLuaApi comprueba el tipo exacto. Compilación y pruebas Lua/chamán correctas; sigue pendiente una partida completa con cliente real y los contratos adicionales que revele.

Para inicializar otra instalación, compilar src/test/java/protocol948/VerifyParkourBuild.java con el JAR y lib/* y ejecutar protocol948.VerifyParkourBuild con `minigames/parkour.lua data/parkour/maps-p50.json --prepare-data` desde la raíz de la source. Requiere las bases locales configuradas; no instala dependencias. Lee los P50 locales y conserva los archivos existentes.

Para reconstruir: ejecutar `python builder.py` desde `tools/lua/upstream/parkour`, validar el resultado y copiarlo a las rutas registradas. La licencia MIT y sus avisos se conservan dentro del código y en el repositorio descargado.

## Tienda e imágenes pulsables (24/10)

L_Room.addImage reconoce ahora `~` como tipo 10 (capa de interfaz), igual que Room.addImage de la fuente de referencia. La tienda usa `~20`; antes producía NumberFormatException y el apagado de emergencia del módulo. VerifyLuaApi abre la tienda oficial mediante eventTextAreaCallback y comprueba que emite imágenes de tipo 10, además de recorrer los 24 P50. La prueba fija os.time para aislar los resultados del tiempo de calentamiento de la JVM; no cambia el limitador del módulo de producción.

Se retiró el cambio de zonas de clic de la SWF tras el reporte del usuario: impedía abrir menús. Se restauró el manejo original de enlaces, conservando la corrección de ~20 en el servidor y los controles nativos anteriores. tools/update-client-local-assets.py permite retirar únicamente esa modificación con --remove-image-hitboxes y ya no la vuelve a agregar. La dificultad original al pulsar imágenes sigue pendiente de una solución validada en Flash.

## Esperas de arranque (24/10)

## Capas de textareas e imágenes (24/10)

UILib.addTextArea enviaba fixedPos directamente como flag de capa. La SWF interpreta true como la capa que sigue al mapa; false selecciona la capa fija que también usa addImage con destino ~. La API Lua expone el significado contrario: fixedPos=true debe enviar false. Corregido en el binding existente, igual que LA_addTextArea de la fuente de referencia hypeforce-master (último argumento !fixedPos). El serializador packAddTextArea conserva su contrato de flag nativo para las interfaces internas del servidor.

VerifyLuaApi comprueba fixedPos true/false/nil, coordenadas codificadas con signo, tamaño, alpha fraccional, colores, HTML del callback sin modificar, actualización y eliminación. Comprueba también tipo/capa, posición, transformación y anclaje de una imagen ~10. Esto corrige el desacoplamiento entre ventanas/enlaces e imágenes al mover la cámara; no altera la SWF ni amplía artificialmente zonas de clic. Pendiente confirmación visual en mapas con scroll.

## Almacenamiento y pausas (24/10)

Las lecturas y guardados de datos de jugador ahora usan la cola acotada de LuaData, en lugar de bloquear el evento Lua durante SQL. Se captura el ámbito al aceptar la petición; el orden de escritura/lectura se conserva y la respuesta se encola exclusivamente en el hilo Lua original si sigue activo. Saturar la cola produce un error explícito. No cambia el contenido de las cuentas.

El cooldown de loadFile era un minuto global por instancia, incompatible con la rotación de archivos de files.lua cada 10,5–15,5 segundos: las peticiones intermedias se rechazaban y la carga de las tablas podía tardar minutos. Se reduce a 10 segundos; saveFile conserva un minuto. Las páginas oficiales consultadas describen la aceptación asíncrona, pero no especifican el cooldown de loadFile: https://atelier801.com/topic?f=6&t=896486 y https://atelier801.com/topic?f=890446&t=944166. Los 10 segundos son una adaptación de esta instalación al módulo, no una afirmación documental sobre todos los servidores TFM.

Se conserva sin cambios el breaker original de 30 ms por ciclo de 4100 ms. LUA_THREAD registra eventos que tardan al menos 30 ms, limitado a un mensaje cada 10 segundos por hilo, para investigar pausas restantes. VerifyLuaApi simula almacenamiento detenido mediante latches: el evento Lua devuelve sin esperar, el guardado precede a la lectura y no hay callbacks a hilos cerrados. El modo -Dparkour.profile=true mide listeners del módulo con datos aislados y reloj fijo para excluir el breaker: sirve para comparar trabajo local, no para certificar la latencia del juego real.


## Presupuesto y reanudación (24/10, posterior a la revisión de capas)

El log real registró eventTextAreaCallback de 36 ms; el límite original de 30 ms por ciclo de 4100 ms no permite siquiera ese clic normal en LuaJ. En global/event-handler.lua se adapta el presupuesto a 100 ms por ciclo, conservando el breaker, su cola y sus avisos. Es una adaptación local del módulo, no un nuevo límite declarado por TFM. El mensaje anterior que indicaba que se conservaban 30 ms describe el estado previo a este ajuste.

Además se corrigen dos fallos del scheduler: incluir el último listener cuando se pausa antes de ejecutarlo (index <= evt._count), y devolver checkingRuntime a false cuando una reanudación vuelve a agotar el presupuesto. Sin lo segundo, las siguientes llamadas pueden quedar atrapadas en la rama de ejecución anidada sin renovar el ciclo.

VerifyLuaApi ejecuta el event-handler.lua real con reloj controlado: un callback de 36 ms completa, uno de 110 ms pausa, una reanudación pesada vuelve a pausar y el último listener se ejecuta exactamente una vez en el siguiente ciclo, terminando con resumed_events. También abre la tienda y recorre los 24 mapas P50. Se reconstruyen y sincronizan las tres copias del módulo y el luaCode de MongoDB.


Mínimo de guardado (24/10): por petición del usuario se cambia min_save de 4 a 1 en modes/parkour/game.lua. La lógica de estadísticas y los mensajes usan esa misma constante. Se conservan las condiciones de sala apta, revisión y otros requisitos del módulo. Reconstruido y sincronizado en las tres copias y MongoDB.


Teletransporte de pruebas (24/10): !teleport alterna el movimiento absoluto al hacer clic y pone la velocidad a cero. Exclusivo para los nombres autenticados Idekas e Idekas#0000, comprobado en el comando y el evento Mouse; no se concede por rango ni a invitados. Estado de sesión, eliminado al salir. Mantiene la captura del ratón al reconfigurar poderes mientras está activo y restaura los bindings normales al desactivarlo. Integrado en modes/parkour/powers.lua. VerifyLuaApi prueba el módulo real con Idekas y otro jugador inicializado, coordenadas del clic, denegación y desactivación.
