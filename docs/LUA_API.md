# Compatibilidad de la Module API de Transformice

## Referencias y alcance

Investigación del 24/10/2026:

- [Documentación de Atelier801 en español](https://atelier801.com/topic?f=6&t=896486): firmas, valores opcionales y eventos, incluidas funciones posteriores a las listas antiguas.
- [Árbol oficial publicado por Tigrounette](https://atelier801.com/topic?f=5&t=451587): API 0.28, constantes y estructura de `tfm.get`.
- [Module FAQ & Documentation](https://atelier801.com/topic?f=6&t=781139): funcionamiento, condiciones y recursos para módulos.
- La SWF local **1.948** determina las estructuras binarias que admite este cliente. La documentación web describe la API, pero no acredita un identificador ni formato de packet.

No se declara compatibilidad completa ni se garantiza que todos los módulos funcionen todavía. Hay funciones ausentes, otras registradas con comportamiento antiguo y extensiones propias de Miceforce. Las referencias oficiales también contienen listas de distinta antigüedad: se conservan por separado el contrato de API y la evidencia del protocolo local.

El informe reproducible es [LUA_API_COVERAGE.md](LUA_API_COVERAGE.md), con datos detallados en `LUA_API_COVERAGE.json`. El conteo es de registros Java; no es un porcentaje de comportamiento compatible. El análisis estático de los scripts no resuelve alias ni distingue todas las funciones añadidas por el propio script.

## Primer bloque integrado directamente en la source

- `tfm.enum`: tablas `bonus`, `emote`, `ground`, `particle` y `shamanObject` según el árbol oficial, independientes para cada entorno Lua.
- Biblioteca base: habilitados `getmetatable`, `setmetatable`, `rawequal`, `rawget`, `rawset` y `rawlen`. Se protege la metatable primitiva de strings que LuaJ comparte entre VMs; las metatables de las tablas del módulo siguen funcionando normalmente.
- `print`: argumentos separados por tabulaciones; respeta `tostring` y `__tostring` en lugar de mostrar la representación de diagnóstico de Varargs.
- `tfm.get.room`: las consultas de mapa y XML ya no quedan fijadas al cargar el script. Se añaden `maxPlayers`, `isTribeHouse`, `mirroredMap`, `passwordProtected` y `uniquePlayers`, conservando `unique` como extensión existente. `currentMap` mantiene un tipo string consistente; falta auditar la representación de códigos normales, personalizados y XML contra TFM.
- `playerList`: direcciones tomadas del movimiento real, no de hacia dónde mira el ratón; `movingLeft`, `isInvoking`, `isVampire`, `id`, `gender`, `language`, `community`, `shamanMode`, `tribeId` y `spouseId`. Se conserva el mecanismo de refresco existente. Quedan por verificar otros campos y las unidades de velocidad.
- `eventColorPicked`: argumentos `(colorPickerId, playerName, color)`.
- `system.newTimer`: repetición opcional por defecto, mínimo de 500 ms, 40 timers, ID como primer argumento del callback y conservación de los argumentos adicionales. Ya no exige el rango de staff para la función estándar. Las callbacks pueden crear/cancelar timers sin invalidar la iteración. Se conserva por ahora la política anterior de cambio de ronda, pendiente de contraste específico.
- `system.exit`: detiene la ejecución y limpia timers; se unifica el flag de interrupción heredado de los dos ejecutores.
- `tfm.exec.removeJoint`: utiliza el packet real `29,31`.
- `tfm.exec.giveConsumables`: expone la función existente en el namespace nativo y aplica cantidad por defecto 1; se conserva el control de acceso y persistencia del backend.
- `tfm.exec.removeImage(id, fadeOut)`: transmite el Boolean; sigue aceptando la extensión antigua `(id, targetPlayer)` para scripts existentes.

## Packets contrastados con la SWF

| Dirección | Packet | Estructura |
|---|---|---|
| Cliente → servidor | `29,2` teclado | cuerpo cifrado msg/XOR; tras descifrar: tecla encoded, Boolean down, x/y/vx/vy encoded |
| Servidor → cliente | `29,23` popup | int32 ID, byte tipo, UTF texto, x/y/ancho encoded, Boolean scrolling (inverso de fixedPos) |
| Servidor → cliente | `29,18` quitar imagen | int32 ID, Boolean fadeOut |
| Servidor → cliente | `29,31` quitar joint | int16 ID |
| Servidor → cliente | `29,20` textarea | int32 ID, UTF texto, cuatro encoded de geometría, dos int32 de colores, byte opacidad en porcentaje, Boolean fixedPos |

`ui.addTextArea` aplica alpha por defecto 1 y convierte fracciones a porcentaje con redondeo y límites 0..100; no reutiliza la conversión de números empleada para partículas.

Evidencia en `build/client-local-assets/assets-0/`:

- Dispatcher `02-05-01-04-02-06-03-02-06-04`, familia 29.
- Writer teclado `02-03-02-05-02-05-08-03-07-07-06-01-07`: encabezado 29,2; cuatro escrituras encoded adicionales a la tecla y Boolean.
- Ese writer activa la propiedad de cifrado msg. El transporte `08-04-05-03-01-07-05-05-02-07` consulta esa propiedad antes de enviar. Por tanto `Packet.usesMsgCipher(29,2)` debe ser true; el lector de campos se invoca después de descifrar.
- Writer base `01-03-03-04-03-08-01-04-06-02`: implementación de encoded y Boolean.
- Reader wrapper `08-03-08-06-06-03-07-03-07-04-07-08-03`: lectura int32/byte/UTF/encoded/Boolean usada por popup.
- Popup `01-04-06-02-06-08-06-08-02-04-07-04-07`: conserva la distinción entre capa de juego y capa fija.

## Verificación realizada

`src/test/java/protocol948/VerifyLuaApi.java` ejecuta scripts con las bibliotecas reales. Comprueba constantes y aislamiento, `print`, actualización de mapa/XML, movimiento recibido, argumentos de eventos, timers con cancelación propia/cruzada, creación durante callback, límite de 40, packets completos y salida del módulo. Incluye una trama cifrada de teclado independiente que atraviesa `PlayerConnection.handle`, verifica la selección del cipher y la llegada de `eventKeyboard` con tecla/coordenadas correctas, conservando el buffer original. No abre un socket de juego ni modifica la base de datos. También pasaron `VerifyImages` y `VerifyTasksPanel`.

Compilación con `tools/local/compilar.ps1`. Para ejecutar la prueba después de compilar:

```powershell
$apiJar = Get-Content build/miceforce/current-jar.txt
& 'C:/Program Files/Eclipse Adoptium/jdk-8.0.504.1-hotspot/bin/javac.exe' -encoding UTF-8 -cp "build/miceforce/$apiJar;lib/*" -d build/packet-tests src/test/java/protocol948/VerifyLuaApi.java
$apiRoot = (Get-Location).Path
New-Item -ItemType Directory -Force -Path build/lua-api/test-runtime/logs | Out-Null
Push-Location build/lua-api/test-runtime
try {
    & 'C:/Program Files/Eclipse Adoptium/jdk-8.0.504.1-hotspot/bin/java.exe' -cp "$apiRoot/build/packet-tests;$apiRoot/build/miceforce/$apiJar;$apiRoot/lib/*" org.luaj.vm2.lib.VerifyLuaApi
} finally { Pop-Location }
```

El usuario probó el primer bloque con un cliente conectado y confirmó su funcionamiento después de corregir el cifrado del teclado. Se conserva `src/test/resources/lua/api-core.lua` para pegar en `/lua` dentro de una sala de prueba: espacio, clic, popup, selector de color, timer y salida. Usa la API nativa directamente y no cambia el mapa ni escribe en la base de datos. Cierra con el enlace de la ventana para retirar los bindings y detener el script.

## Segundo bloque: física y movimiento de objetos

Integrado en `ExecLib.java` y `L_Room.java`, sin clases de protocolo alternativas:

- `freezePlayer(name, freeze=true, displayIce=true)`: `5,34`, int32 código del jugador, Boolean freeze y Boolean displayIce. Se envía a toda la sala.
- `changePlayerSize(name, size=1)`: `5,31`, int32 código, uint16 tamaño multiplicado por 100 y Boolean false. Limita el tamaño a 0.1..5. La extensión antigua `changeSize` conserva sus unidades y controles de acceso.
- `setWorldGravity(x=0, y=10)`: `5,28`, int32 duración 0, int32 viento e int32 gravedad multiplicados por 1000. El receptor aplica ambos componentes al vector de gravedad del mundo. No confundir con `5,22`, que controla una duración de otro efecto.
- `moveObject` y `movePhysicObject`: `4,7`, Boolean suelo, ID/x/y encoded, Boolean positionOffset, vx/vy encoded multiplicados por 100, Boolean speedOffset, ángulo en grados encoded y Boolean angleOffset. Sus argumentos opcionales coinciden con la documentación. El receptor divide posiciones entre 30 para Box2D, por lo que el servidor envía píxeles sin multiplicar. Los IDs de suelos y objetos son independientes.
- El movimiento actualiza la tabla Lua del objeto de chamán. Respeta los offsets y el comportamiento del receptor de conservar una componente de posición/velocidad cuando se envía cero. No crea entradas ficticias para IDs inexistentes ni modifica objetos de chamán al mover un suelo con el mismo ID.

Evidencia: dispatcher local, tramos `L972..L1230` (4,7), `L2344..L2394` (5,28), `L2484..L2542` (5,31) y `L2679..L2755` (5,34). Reader de movimiento `02-05-08-08-08-06-08-07-01-06-07-04`; método del mundo `02-06-02-08-05-01-03-06-02-04-06` construye el vector con ambos argumentos.

Verificación: compilación completa, `VerifyLuaApi` con las cinco funciones y `VerifyShamanObjects` para descartar regresiones en invocación/cifrado. Se comprueban valores predeterminados, tamaños fraccionarios y límites, coordenadas/IDs fuera de int16, negativos, offsets, separación de IDs y rechazo de valores no finitos antes de construir packets. Falta validación visual de este segundo bloque. Tampoco se ha añadido reproducción de estos cambios a clientes que entren tarde; no se declara resuelta esa sincronización ni la paridad completa de física.

## Tercer bloque: suelos, joints y contacto

Se sustituyen los serializadores existentes de `Room.addPhysicObject/addJoint`; no se incorpora un backend alternativo.

- Suelos `29,28`: ID, geometría, fricción, restitución, ángulo, masa y amortiguaciones usan signed encoded. Fricción/restitución/damping usan x100; ángulo y masa conservan sus unidades. La cola incluye Boolean, UTF vacío y Boolean de `contactListener`, como el reader `08-08-01-06-02-02-01-05-07-07-08-03` de la SWF local.
- Defaults: dimensiones 10x10, fricción 0.3, restitución 0.2, colisiones con ratones y objetos activadas. `angularDamping` es independiente de `linearDamping`. Se conserva el quinto argumento de destino como extensión existente y no se crea un buffer si ese jugador no está en la sala.
- Eliminar suelo `29,29` también usa ID encoded: crear y eliminar un ID mayor que 32767 ya no aplica representaciones distintas.
- Joints `29,30`: el dispatcher lee 36 campos en orden fijo; usa int16 para IDs/anclajes y varios valores x100. Se elimina el Boolean extra antes del color. Se leen realmente `damping` y `line`, se admite `point4` y los pares con signos/espacios. La ausencia de ángulo/límites/motores se distingue de un cero explícito. Las propiedades visuales activan un único flag y un joint sin ellas permanece invisible.
- Los valores de joint que no caben en su campo int16 se rechazan con error Lua antes de construir el packet, en lugar de truncar el ID o desalinear el cuerpo. Los valores no finitos y pares mal formados tampoco envían packets parciales.
- `eventContactListener(playerName, groundId, contactInfos)` recibe `149,19`: siete encoded con ID, playerX/Y, contactX/Y y speedX/Y x100. Se genera la tabla nativa con esas seis propiedades. El constructor del mensaje `38163` en `03-01-04-01-06-02-01-01-03-04-04` escribe los siete campos y no activa el cifrado msg. El listener de contacto `03-06-01-05-08-03-08-01-01-07-04` confirma que las coordenadas de contacto se convierten a píxeles antes del envío.

Pruebas: `VerifyLuaApi` ejecuta las funciones mediante Lua, comprueba los packets completos, defaults, destino individual, campos negativos, anclajes, propiedades opcionales y errores sin envío; una trama de contacto atraviesa el receptor real y llega al evento Lua. También pasa `VerifyShamanObjects`. La validación visual de este bloque y la sincronización de suelos/joints para quienes entren tarde siguen pendientes. No se implementan aquí decoraciones de suelo ni nuevas funciones de la lista de ausentes.

## Cuarto bloque: parejas, globos y transformaciones

- `linkMice(name1, name2, linked=true)` utiliza el mecanismo existente de parejas. `5,48` lleva Boolean true + dos int32 al enlazar, y Boolean false + un solo int32 al desenlazar. No se envía un segundo ID sobrante ni se enlaza un jugador consigo mismo. Se conserva la extensión `setSoulmate`.
- `giveTransformations(name, canTransform=true)` envía `27,10` con un Boolean únicamente al destinatario y actualiza el permiso `transformice` del servidor. El método antiguo `giveTransformice()` reutiliza el mismo setter. Al revocarlo, el receptor de `27,11` deja de retransmitir transformaciones; la autorización sigue reiniciándose con la ronda como antes.
- `attachBalloon(name, isAttached=true, colorType=1, ghost=false, speed=1)` crea un objeto con el asignador de IDs de la sala y lo ancla mediante `144,20`: tres int32 con código de jugador, ID de objeto y fuerza x1000. `144,21` lo desancla con un int32 y no crea otro globo. Los tipos 28..31 comparten física de globo en la SWF; se seleccionan según colorType limitado a 1..4. El tipo 28 conserva la elección visual nativa, que el cliente puede aleatorizar. No se introduce 1..4 en el array de personalización: ese array se interpreta como RGB.

Evidencia local: dispatcher `L3771..L3909` para parejas y `L9091..L9201` para transformaciones. El dispatcher de mensajes 144 registra IDs 36884/36885 con callbacks inline #37/#36; leen tres int32 (último /1000) y un int32 respectivamente. El packet `144,9` del código de referencia solo reproduce un sonido de invocación; no es necesario para el anclaje. La fábrica `02-07-06-08-08-06-02-03-05-05-01-05` normaliza los tipos 28..31 al cuerpo de globo y el helper `08-07-01-04-03-08-06-06-03-04` aplica los colores RGB a los assets.

`VerifyLuaApi` comprueba firmas y defaults, enlace/desenlace completos, destinatarios, permisos de transformación mediante el receptor real, spawn seguido de anclaje con el mismo ID, velocidad fraccionaria, ghost, variantes de color y ausencia de spawn al desanclar o recibir parámetros inválidos. `VerifyShamanObjects` también pasa. El usuario probó globos, enlaces y transformaciones en el juego y confirmó que funcionaron. Sigue pendiente sincronización de estos efectos al entrar tarde; no se declara paridad completa de todos los módulos.

## Quinto bloque: bonus y recogida

- `addBonus(type=1, x=0, y=0, id=0, angle=0, visible=true, targetPlayer=nil)` utiliza el packet existente `5,14`. Se amplía el builder de Room para aceptar ID/visibilidad, conservando el overload que utilizan las habilidades de chamán. Orden: cinco signed encoded con x, y, tipo, ángulo e ID, y Boolean visible. Tipos admitidos por la SWF: 0..6.
- `removeBonus(id=0, targetPlayer=nil)` usa `5,15` con ID int32. Ambas funciones aceptan destino individual; un jugador ausente no causa un envío global ni deja un buffer sin destinatario.
- `eventPlayerBonusGrabbed(playerName, bonusId)` se alimenta de `5,25`, cuyo cuerpo es int32 y no encoded. Se conserva el contador de puntos de defilante. El ID cero representa las fichas del mapa. Las solicitudes de jugadores muertos no incrementan el contador ni generan eventos.

Evidencia: dispatcher `L1899..L1949`, constructor de ficha `03-05-08-02-03-03-05-06-04-01-02-06-06` y writer de recogida `05-05-04-06-06-03-05-01-05-04-02-03-04`. La ficha solo envía ese writer en su rama tipo 0; el writer base utiliza writeInt y conserva el flag msg desactivado.

`VerifyLuaApi` cubre defaults, coordenadas e IDs grandes, ángulos negativos, visibilidad, destino individual y eliminación int32. Tramas completas de recogida atraviesan el receptor real y verifican argumentos, ID cero, contador de defilante y jugador muerto. `VerifyShamanObjects` descarta regresiones en el builder compartido con habilidades. Falta prueba visual de bonus y sincronización para quienes entren tarde. Como el protocolo no incluye la ronda en la recogida, no se afirma validación de ronda ni deduplicación autoritativa de fichas mediante este cambio.

## Sexto bloque: gravedad individual, oscuridad y fondo

Integrado directamente en `ExecLib.java`, `UILib.java` y `L_Room.java`:

- `tfm.exec.setPlayerGravityScale(name, gravityScale=1)` usa `144,32` con tres signed encoded: código del jugador, escala de gravedad x1000 y escala de viento x1000. El tercer argumento opcional `windScale=1` se conserva como extensión admitida por el protocolo; no cambia el contrato documentado de dos argumentos. Se transmite a toda la sala porque cada cliente simula el cuerpo del jugador indicado. Admite cero y valores negativos, y rechaza no finitos/desbordamientos antes de crear el buffer.
- `tfm.exec.setPlayerNightMode(nightMode=true, playerName=nil)` usa `144,33` con un Boolean. Sin destinatario se envía a los jugadores presentes; un destinatario inexistente no convierte la petición en broadcast.
- `ui.setBackgroundColor(color="#6A7495")` valida el formato `#RRGGBB` y transmite `144,25` con un int32 RGB. El reader de la SWF actual no lee UTF. Se aplica a los clientes presentes; como indica la documentación, no se aplica retroactivamente a quienes entren después.

Evidencia: el dispatcher `03-01-04-01-06-02-01-01-03-04-04` registra opcodes 36896, 36897 y 36889 con callbacks inline #24, #23 y #32. Respectivamente leen tres encoded (dos escalas /1000), un Boolean mediante el wrapper y un int32 que se pasa al método del fondo. Se usó `tools/code.py` para contrastar la conversión de opcode a los dos bytes.

`VerifyLuaApi` incluye fixtures binarios independientes de los packets por defecto, lectura completa de gravedad negativa/fraccionaria y viento opcional, diferenciación de broadcast/destino individual, color de fondo int32, valores por defecto y errores sin envío. También pasa `VerifyShamanObjects`. El usuario confirmó el cambio del fondo en un mapa sencillo; en el mapa anterior el escenario/degradado ocultaba el cambio. Falta validar visualmente gravedad y oscuridad y comprobar específicamente la continuidad de la escala al morir/reaparecer; no se añade persistencia ni reenvío automático de esos efectos al entrar tarde.

## Séptimo bloque: controles de módulo y mapas invertidos

- `disableMortCommand(disabled=true)` controla `/mort`, `/die` y `/kill` en el manejador de comandos. La restricción anterior bloqueaba siempre esos comandos en los módulos; ahora un módulo puede habilitarlos con false. Se conservan las restricciones de salas de minijuego sin entorno Lua. Este flag no bloquea el packet de muerte por física `4,5`: hacerlo impediría morir al caer fuera del mapa.
- `disablePrespawnPreview(disabled=true)` usa `144,8` + Boolean. El callback inline #49 del dispatcher 144 cambia visible a !disabled para los clips existentes y guarda el flag para los futuros; el parser de mapa `01-05-05-07-01-03-01-03-05-01-01` consulta ese mismo flag. El servidor conserva la opción del módulo y la reenvía tras cargar mapa y al entrar un jugador; al cerrar el módulo envía false y limpia el estado.
- `setAutoMapFlipMode(flipped=nil)` conserva tres estados: true fuerza inversión en próximos mapas, false la impide, nil restaura la rotación del módulo (aleatoria en racing/bootcamp o cuando la sala pide randomAyna; sin inversión por defecto en las demás). Se mantiene el comportamiento anterior de rotación para salas sin Lua.
- Se corrige además `newGame(mapCode, flipped=nil)`: el segundo argumento ya no es el flag privado de carga inmediata. False carga sin invertir y true carga invertido, con prioridad sobre la política automática solo para ese mapa. Omitirlo sigue la política automática. Los argumentos adicionales de permiso/nombre se conservan como extensiones. Scripts privados que utilizaban false para preparar un mapa sin cargarlo deben adaptarse al contrato nativo. El límite de tres segundos se comprueba antes de guardar el override de inversión.

Los flags se limpian en `Room.closeLua`. `VerifyLuaApi` ejecuta los bindings y los comandos reales, verifica el packet de previsualización, su reenvío, las políticas persistentes y overrides de un mapa, la carga inmediata con false, el bit de inversión de `MapData`, el límite entre cargas y la limpieza al cerrar. Las pruebas de controles sustituyen únicamente la carga de mapas/muerte por contadores para no abrir DB ni programar rondas reales. También pasa `VerifyShamanObjects`. Falta validación visual de este bloque con jugadores conectados.

Archivos de producción: `ExecLib.java`, `L_Room.java`, `Room.java`, `Command.java` y `PlayerConnection.java`. No cambia la SWF.

## Octavo bloque: sincronizador de objetos

- `tfm.exec.getPlayerSync()` devuelve el nombre del coordinador compartido actual o nil si no existe uno. En las salas con sincronización local por jugador devuelve nil porque no tienen un coordinador único. Conserva el control de acceso `checkStaff` para scripts interactivos, como las funciones restringidas existentes; los módulos cargados por el servidor mantienen su acceso normal.
- `tfm.exec.setPlayerSync(name=nil)` selecciona un jugador presente o solicita elección automática con nil. Un nombre inexistente deja el estado sin cambios. Elegir un nombre activa sincronización compartida, recordando si la sala usaba sincronización local; nil y el cierre del módulo restauran ese modo anterior.
- `tfm.exec.lowerSyncDelay(playerName)` envía `5,52` con uint16 400 únicamente al destinatario y conserva el mismo control de acceso para scripts interactivos. El dispatcher local `L3984..L3994` lee readUnsignedShort y lo asigna al intervalo de sincronización del parser de objetos.
- Se conserva el packet de coordinador que ya usa la source: `8,21` dentro del contenedor antiguo `1,1`. Se centraliza la emisión para la sala y el cliente que entra. Al transferir el rol se recalcula isSyncer para cada conexión; el coordinador anterior deja de tener el permiso, en vez de acumular varios coordinadores compartidos.
- La elección automática mantiene el criterio de ping/AFK, resuelve empates por código de jugador y limpia Syncer=-1 en una sala vacía. Una referencia a un coordinador que ya salió se reemplaza. Se reconoce el nombre actual `*Tengri` y también el antiguo al conservar la prioridad especial que tenía ese bot.

`VerifyLuaApi` ejecuta los bindings, inspecciona el transporte completo de coordinador, comprueba permisos, transferencia de rol, elección automática, destino de 400 ms, entrada de otro cliente, coordinador ausente, empates, sincronización local y restauración al cerrar Lua. Pasan también `VerifyShamanObjects` y `VerifyTengri`, sin tocar bases de datos. La elección automática al iniciar ronda conserva el ciclo existente; falta comprobar con varios jugadores el comportamiento visual de objetos y la mejora de frecuencia del cliente.

Archivos de producción editados: `ExecLib.java`, `L_Room.java`, `Room.java` y `PlayerConnection.java`. No cambia la SWF.

## Noveno bloque: sonido y música

- `tfm.exec.playSound(sound, volume=70, soundPosX=nil, soundPosY=nil, targetPlayer=nil)` usa `144,38`: UTF-8 del recurso, int16 volumen 0..100 y Boolean de posición. Con ambas coordenadas se añaden dos int32; sin el par completo se emite un sonido no posicional. El cliente divide volumen entre 100 y aplica la atenuación por distancia cuando corresponde.
- `tfm.exec.playMusic(music, channel, volume=70, loop=false, fade=true, targetPlayer=nil)` usa `144,40`: UTF del recurso, UTF del canal, int16 volumen y Boolean loop/fade. La SWF administra los canales y reemplaza la reproducción de un canal al recibir otra fuente.
- `tfm.exec.stopMusic(channel, targetPlayer=nil)` usa `144,41`: UTF del canal y Boolean false. En el gestor de audio false detiene inmediatamente; true activa una cola de desvanecimiento. La API documentada no expone un parámetro fadeOut, por lo que se utiliza la detención inmediata.
- El destino nil se aplica a los jugadores presentes; un destino inexistente no provoca broadcast. El volumen se limita a 0..100 y las cadenas se validan antes de crear el buffer. Se usa UTF-8 estándar con longitud uint16, como en `tools/NetByteArray.java`, sin incorporar su framework ni reemplazar la capa de red.
- Se conserva la extensión privada `system.playMusic(link, targetPlayer)`, que tiene una firma y transporte antiguos distintos, usados por los scripts existentes thefrog/23nisn. No se cambia silenciosamente su contrato al registrar la API nativa `tfm.exec`.

Evidencia local: callbacks inline #18/#16/#15 del dispatcher `03-01-04-01-06-02-01-01-03-04-04`, opcodes 36902/36904/36905. El gestor `08-07-07-07-07-04-05-06-07-03` confirma la parada inmediata y el fade. Estos handlers pasan el prefijo `http://audio.atelier801.com/` al cargador; el servidor transmite el nombre del recurso sin cambiar el host de la SWF.

`VerifyLuaApi` verifica un fixture binario independiente, defaults, volumen limitado, posición int32 con signos, ausencia de trailer cuando no hay posición, canal, loop/fade, destinos individuales/broadcast, UTF-8, límites de longitud y conservación de system.playMusic. También pasa `VerifyShamanObjects`. Falta prueba audible con un recurso real y comprobar la configuración de sonido del cliente. Las pruebas no descargan audios ni verifican su disponibilidad; no se añade reanudación para jugadores que entren después ni persistencia de canales en el servidor.

Archivos de producción editados: `ExecLib.java` y `L_Room.java`. No cambia la SWF.

## Bloque 10: NPC interactivos y modo AIE

Integrados `tfm.exec.addNPC(name, npcDef, targetPlayer=nil)`, `tfm.exec.setAieMode(enable=true, sensibility=1, targetPlayer=nil)` y `eventTalkToNPC(playerName, npcName)`.

`addNPC` admite title, look, x, y, female, lookLeft, lookAtPlayer e interactive. Emite 8,30 con identidad int32, strings UTF-8, título int16, coordenadas encoded y los flags nativos. El campo de animación usa -1: el gestor del cliente solo inicia y repite la animación si el valor es no negativo. La interacción Lua usa el tipo 12, cuyo escritor en la SWF envía 149,20 con el nombre UTF del NPC. El servidor solo despacha el evento si ese jugador recibió el NPC como interactivo; actualizaciones, salida del jugador y cambio de mapa invalidan las interacciones correspondientes. El código negativo del NPC permanece estable al actualizarlo por nombre.

`setAieMode` emite 144,30 con Boolean y sensibilidad encoded multiplicada por 1000, según el callback inline #26 del dispatcher del cliente. Admite destino individual o toda la sala y rechaza valores no finitos.

`VerifyLuaApi` pasa con fixtures binarios, defaults, destinos, coordenadas negativas, actualización de NPC, recepción real de 149,20 y rechazo de interacciones obsoletas o no habilitadas. También pasa `VerifyShamanObjects`. Falta comprobar visualmente el NPC, el clic y el efecto AIE con un cliente conectado. No se implementa reenvío automático a jugadores que entren después ni eliminación visual adicional al cerrar un módulo.

Producción: `ExecLib.java`, `L_Room.java` y `PlayerConnection.java`. Se reutilizan los helpers privados UTF/paquete del bloque de audio, renombrados para su uso compartido. No cambia la SWF. Inventario: 80 de 87 funciones registradas; faltan siete de system. Este conteo no acredita paridad de comportamiento.

## Bloque 11: archivos persistentes de módulos

Integrados `system.loadFile(fileNumber=0)` y `system.saveFile(data, fileNumber=0)`. Devuelven Boolean de aceptación, no una promesa de éxito de la base. El trabajo se ejecuta en una cola acotada de 256 solicitudes con un hilo independiente. Solo después de una consulta correcta se encola `eventFileLoaded(fileNumber, data)` o `eventFileSaved(fileNumber)` para el hilo Lua original; cerrar o sustituir ese hilo descarta el callback pendiente. Los errores SQL se registran y no producen un evento de éxito.

Persistencia en MariaDB, tabla independiente `lua_files`, creada automáticamente al primer uso. Clave primaria `(owner,file_number)` y texto utf8mb4 MEDIUMTEXT. No se modifican datos por jugador ni se reutiliza la tabla minigames. Se usan consultas parametrizadas y upsert. Se requiere permiso CREATE en la base al primer uso; no hay dependencias nuevas.

Ámbito: autor del script interactivo autorizado o propietario registrado en MINIGAMES; módulos incluidos sin metadatos usan su ruta de módulo como ámbito aislado, y eventos sin ruta usan su nombre. No se comparte un ámbito global NONE. La equivalencia por autor entre módulos sin propietario requiere completar sus metadatos. Se conserva checkStaff: módulos instalados pueden usarlo, scripts interactivos requieren administrador o Lua crew.

IDs de 0 a 99, máximo 65000 puntos de código Unicode. Carga: una solicitud aceptada cada 10 segundos por ejecución Lua; guardado: una por minuto, con relojes separados. El intervalo de carga se ajustó el 24/10 a las peticiones cada 10–15 segundos del parkour oficial; las páginas consultadas no especifican ese intervalo para loadFile, por lo que se documenta como decisión de compatibilidad local. Un registro inexistente se devuelve como texto vacío. El FAQ inglés documenta ID entero para los eventos; la documentación española lo etiqueta String. La prueba posterior con parkour oficial resolvió el contrato usado aquí: se emiten IDs String, como requiere su tabla filemanagers (bloque 16).

Verificación: compilación y VerifyLuaApi correctos con DataSource JDBC simulado: round trip UTF, destino SQL parametrizado, límites, cooldown, aislamiento, permisos, eventos y cierre mientras hay una consulta pendiente. VerifyShamanObjects también pasa. No se afirma validación del DDL o almacenamiento contra MariaDB real: queda probar guardar, cargar y reiniciar desde el juego.

Producción editada directamente: SystemLib.java, L_Room.java y veritabani/LuaData.java. No hay packets nuevos ni cambios en la SWF. Inventario: 82 de 87 funciones registradas; faltan cinco de system. NPC y AIE del bloque anterior confirmados por el usuario dentro del juego.

## Bloque 12: intervalo de eventos Lua

Integrado `system.luaEventLaunchInterval(interval, random)` con consulta de la configuración y modificación únicamente desde un evento instalado (`developer=an` o sala en evento, sin modo interactivo). Valores iniciales: 40 minutos de base y hasta 20 minutos aleatorios adicionales. Argumentos omitidos conservan su valor actual. Se rechazan minutos negativos y se usan long para evitar desbordamientos al convertirlos a milisegundos.

El resultado es una tabla con interval/random y posiciones 1/2. La documentación oficial indica Table sin concretar sus claves: estas claves y posiciones son una convención local explícita que requiere contrastar con módulos que inspeccionen el retorno. No se ha copiado la implementación de hypeforce: devuelve dos números y no conecta el ajuste con el lanzamiento, por lo que no sirve para acreditar ese contrato.

Room sustituye la condición anterior de cada 13 rondas por un plazo temporal comprobado al empezar una ronda. Mantiene enableEvent, sala oficial normal/vanilla, mínimo de siete jugadores y forceEvent. El plazo se calcula desde la creación de la sala para el primer evento y desde el último inicio para los siguientes; cada inicio sortea el margen nuevamente. El cambio de configuración durante un evento usa su hora de inicio como base y permanece después de cerrar Lua. No se crean timers adicionales, no se interrumpe un mapa en curso y la configuración permanece en memoria de la sala, no en la base.

Pruebas: VerifyLuaApi comprueba defaults/retorno, restricciones para módulos normales e interactivos, frontera temporal exacta, cambios respecto al último inicio, rango aleatorio, tabla sin acceso mutable al estado, valores negativos, enteros grandes y conservación al cerrar Lua. Compilación y VerifyShamanObjects correctos. Falta observar un ciclo temporal real de eventos; las pruebas usan tiempos simulados.

Producción editada directamente: SystemLib.java, L_Room.java y Room.java. Sin packets nuevos ni cambios de SWF. Inventario: 83 de 87 registradas. Siguen pendientes giveAdventurePoint, giveEventGift, openEventShop y setLuaEventBanner: necesitan catálogo/activación de recompensas y verificación de las interfaces nativas. No se registran implementaciones vacías.

## Bloque 13: banner de eventos en el login

Integrado `system.setLuaEventBanner(bannerId)` para eventos instalados; módulos normales y scripts interactivos no pueden modificar la selección global. Usa el banner de evento nativo existente: no añade imágenes, ventanas, hosts ni modifica la SWF. La selección afecta a las conexiones siguientes, no cambia el login de clientes ya conectados. Es estado global en memoria, no una modificación permanente de settings: reiniciar o recargar la configuración restaura su valor configurado.

Corregida la sobrescritura incondicional `event_id=7` en checkVersion. El valor ahora viene de la configuración/cambio Lua; el valor predeterminado si la clave no existe es 7, y una configuración explícita 0 se respeta. event_background permanece como estaba.

Evidencia cliente 1.948: dispatcher familia 16, subtipo 9, lee byte count, count IDs byte y dos Boolean; llama al gestor de banners 07-05-07-01-07-07-04-06-05-01-03. Su registro 06-03-01-02-01-01-06-01-03-01-03-05 contiene IDs 1..27 y 52. Se permiten esos IDs y 0 para desactivar; otros IDs producen LuaError en un evento autorizado en lugar de truncarse a byte. No se inventan IDs para recursos externos. Packet con ID 52: [16,9,1,52,1,0]; lista vacía: [16,9,0,1,0]. El login omite el packet si el banner está desactivado.

Compilación, VerifyLuaApi y VerifyShamanObjects correctos. Las pruebas verifican fixtures binarios, selección global, desactivación, permisos y rechazo sin mutar estado. Falta comprobar visualmente la selección con una nueva conexión y un evento instalado. No se afirma validación visual ni disponibilidad de assets remotos.

Producción editada directamente: SystemLib.java, L_Room.java, PlayerConnection.java y MFServer.java. Inventario: 84 de 87 registradas; siguen pendientes giveAdventurePoint, giveEventGift y openEventShop. La referencia Python examinada contiene pass/return en giveEventGift/setLuaEventBanner y no implementa openEventShop; no se usa como prueba de funcionamiento de estas funciones.

## Bloque 14: puntos de aventura de Lua

Integrado `system.giveAdventurePoint(playerName, achievementCode, amount="1")`. Sigue la firma de Atelier801: nombre y código string, cantidad string o número convertible a entero positivo. Se rechazan cero, negativos, fracciones, códigos desconocidos y desbordamiento int32 antes de guardar. Conserva la política de Miceforce checkStaff(true): módulos instalados pueden otorgar puntos; scripts interactivos requieren administrador. El destino debe estar en la sala.

Los códigos son metadatos del servidor, no IDs de packets ni códigos universales de TFM. Etkinlik admite un achievementCode opcional asignado por el administrador. También acepta la clave estable `id_fecha` (por ejemplo `26_1563054962` para la aventura ya definida de 2019). No se usa el ID numérico aislado: varias temporadas comparten ID, por lo que ese valor sería ambiguo. Ejecutar un módulo oficial con códigos asignados en TFM requiere configurar los códigos equivalentes aquí; no se inventa una asociación automática.

Persistencia en la cuenta existente de MongoDB: `evInfo.adventurePoints.<id_fecha>`. Las cuentas antiguas parten de mapa vacío, incluyendo si el campo antiguo es null. El otorgamiento sincroniza el objeto de cuenta, calcula el nuevo valor y hace un $set de ese contador; solo actualiza memoria/totales después de una escritura reconocida que coincida con la cuenta. No usa upsert ni crea cuentas. No se afirma coordinación entre varias instancias del servidor. Los archivos de módulos del bloque 11 siguen en MariaDB.

El recálculo suma las insignias existentes y el contador Lua de cada temporada sin modificar insignias ni desbloquear premios automáticamente. Se ejecuta al conectar, al otorgar y al solicitar aventuras; reconstruye desde cero para no acumular el total varias veces. Los totales de visualización saturan en int32 positivo en lugar de volverse negativos. Los puntos llegan por la respuesta 8,70 y al campo de puntos del perfil online ya existente. Se verificó el lector nativo 01-06-05-08-04-03-02-04-04-01-06-07 de la SWF 1.948; el formato de 8,70 no necesitó cambiar.

Compilación, VerifyLuaApi y VerifyShamanObjects correctos. VerifyLuaApi usa MongoCollection simulado para comprobar escritura del campo preciso, defaults, alias y clave estacional, permisos, jugador ausente, entradas inválidas, errores de almacenamiento sin mutar memoria y overflow. Un round trip real del codec BSON de EvInfo conserva los contadores y permite reconstruirlos en otra conexión sintética. También se ejecuta el receptor de solicitud 8,70 y se decodifica completamente su respuesta para verificar total y temporadas separadas. No se modifica ninguna cuenta real durante las pruebas. Falta probar la escritura en MongoDB y su presentación con un cliente conectado/reconexión real.

Producción editada directamente: SystemLib.java, L_Room.java, PlayerConnection.java, EvInfo.java y Etkinlik.java. Inventario: 85 de 87 registradas; faltan giveEventGift y openEventShop. No cambia la SWF ni se añade un packet de notificación sin verificar.

## Bloque 15: recompensas y tienda de eventos

Integrados `system.giveEventGift(playerName, giftCode)` y `system.openEventShop(eventName, playerName)`. Ambas devuelven nil. La tienda solo puede abrirla un evento instalado. Los regalos conservan checkStaff(true) y, en módulos instalados, requieren una lista explícita de códigos activados por el administrador; scripts interactivos requieren administrador. Los jugadores objetivo deben estar en la sala. No se registra una función vacía ni se conceden recompensas por códigos desconocidos.

Se reutiliza el catálogo de bot_shop de SQL y el apartado Shop de data/npcs.json. Las filas SQL no vacías tienen prioridad. Antes se cargaban los NPC del JSON con tiendas vacías; ahora se importan también sus productos cuando no hay filas SQL para ese NPC. El JSON existente contiene 10 tiendas y 105 productos compatibles. El formato de fila JSON es [tipo,id,cantidad,tipoMoneda,idMoneda,precio], actualmente con moneda tipo 4 (inventario). Tipos admitidos: 1 insignia, 2 insignia de chamán/icono, 3 título, 4 objeto de inventario. No se presupone soporte para pieles, emojis, banners u otros premios fuera de ese catálogo.

El nombre de tienda puede ser un NPC existente (Oracle, Papaille, etc.) o un alias configurado. El código canónico de regalo es `nombreTienda:tipo:id` (ejemplo `Oracle:1:145`), con alias opcionales asignados por un administrador. Un código de TFM oficial no se puede deducir automáticamente; debe configurarse su asociación y autorización local. Si dos filas ofrecen el mismo tipo/id, el regalo se rechaza por ambigüedad. El regalo no cobra el precio de tienda.

Configuración opcional en el documento ya existente de settings de MongoDB, leída por update_game_settings:

```json
{
  "lua_event_shops": {"mi_evento": "Oracle"},
  "lua_event_gift_codes": {"mi_premio": "Oracle:1:145"},
  "lua_event_gift_permissions": {
    "event:mg17": ["mi_premio"],
    "module:minigames/mi_modulo.lua": ["mi_premio"]
  }
}
```

Esto es un ejemplo de los campos que se pueden añadir al documento de settings, no una orden de reemplazar el resto de la configuración. El ámbito event usa eventAd; module usa la ruta LUAFile exacta. Sin autorización, un módulo instalado no entrega regalos. No se ha activado ni concedido ningún premio a una cuenta real durante las pruebas.

Las compras guardan premio y descuento juntos en un único update de la cuenta MongoDB. Los regalos guardan premio y marca `evInfo.eventGifts` juntos, con filtro que impide reclamar dos veces el mismo código canónico. La política local es un regalo por cuenta/código; los alias comparten identidad y las compras de consumibles pueden repetirse. La memoria y las notificaciones solo se actualizan tras una escritura reconocida con cuenta coincidente. Una cuenta inexistente, error de almacenamiento, moneda insuficiente, premio único ya poseído o inventario por encima de 4096 no produce descuento ni premio. No se afirma coordinación completa de inventario entre varias instancias del servidor.

Protocolo verificado en la SWF 1.948: 26,38 lee UTF nombre, unsigned byte cantidad y por fila estado byte, tipo byte, ID int32, cantidad int16, tipoMoneda byte, moneda int32, precio int16 y dos UTF. El envío antiguo escribía ambos IDs como int16 y omitía los textos; se corrige directamente sendBotShop. La ventana y el escritor nativos confirman la compra 100,75 con bytes 10 e índice. El índice ahora se lee unsigned (0..254); índices fuera de rango se ignoran. Se compra sobre la lista mostrada, se valida estado de cuenta de nuevo y se rechazan compras de otra sala o de una ejecución Lua cerrada/sustituida. La apertura directa de NPC queda limitada a village; la apertura por API de evento usa su contexto autorizado.

Se reutilizan avisos existentes de insignia/título/inventario y se recalculan puntos de aventura. No se inventa una animación de desbloqueo para iconos; se actualizan sus datos de propiedad. La SWF no cambia.

Validación: compilación, VerifyLuaApi y VerifyShamanObjects correctos. Se prueban las cuatro clases de premio, permisos, alias, defaults del catálogo, estructura 26,38 completa, solicitud real de compra, descuento exacto, premio sin precio al regalar, deduplicación entre alias, persistencia de marca mediante codec BSON/reconexión sintética, insuficiencia de moneda, fallo y rechazo de base sin mutar estado, índices negativos/fuera de rango, índice nativo 128 y contexto obsoleto. MongoCollection simulado; no hay escritura en cuentas reales ni prueba visual de la ventana. Falta abrirla y comprar con un cliente real, y comprobar persistencia contra MongoDB real.

Producción editada directamente: SystemLib.java, L_Room.java, PlayerConnection.java, MFServer.java y EvInfo.java. El bloque 14 de puntos de aventura también queda incluido en el próximo arranque. Inventario: 87 de 87 funciones de la referencia registradas, cero ausentes en ese inventario. Esto no acredita compatibilidad completa de firmas/comportamientos, metadatos de eventos ni todos los módulos reales.

## Bloque 16: datos iniciales de parkour oficial

Preparados en MariaDB los archivos 17,54,77,63,51 para el ámbito del propietario registrado de parkour. Se usa el FileManager original para serializar y validar: 24 mapas P50 en rotación base, rangos locales de Idekas, 218 skins de la tienda del módulo y NPC de las plantillas, con clasificaciones/sanciones vacías. No se importan las sanciones ni clasificaciones ficticias del polyfill de desarrollo. El repositorio sí contiene plantillas de datos; su build normal no las inicializa automáticamente.

LuaData.initializeFile crea slots ausentes o vacíos sin sobrescribir datos existentes. El preparador VerifyParkourBuild --prepare-data lee de vuelta los cinco archivos de la base real y comprueba su formato con el lector original. Detalles y repetición en docs/PARKOUR_OFICIAL.md.

Corregidos eventFileLoaded/eventFileSaved: ahora su ID es String, compatible con filemanagers["17"] del módulo oficial. VerifyLuaApi comprueba el tipo y pasan las pruebas de Lua y chamán. Sigue pendiente ejecutar una partida completa; la generación de datos y compilación no acreditan paridad de la API ni disponibilidad de assets remotos.

## Bloque 17: arranque real de parkour oficial

La primera prueba en el juego no cargó el módulo. LUA_THREAD ocultaba las excepciones iniciales y por eso no había diagnóstico útil en stderr. Se registran ahora con ruta de módulo y stack trace; un fallo de carga/compilación retorna inmediatamente en lugar de continuar hacia el bucle.

Corregido tfm.get.room.name: devolvía outname sin comunidad (#parkour), mientras que el módulo parsea el nombre completo (es-#parkour, *#parkour, etc.). Ahora devuelve room.name.

Se expone solamente debug.traceback, conservando LimiterLib como debuglib interno. No se exportan sethook, getregistry, cambios de upvalues ni el resto de DebugLib. El módulo utiliza traceback para registrar líneas de callbacks.

system.disableChatCommandDisplay admite nil y el parámetro hide=true. nil configura todos los comandos; hide=false los vuelve visibles y permite excepciones por comando. PlayerConnection mantiene el despacho de eventChatCommand antes de decidir si muestra el mensaje. La configuración se limpia al resetear el entorno.

El módulo también requiere tfm.exec.setPlayerCollision, ausente del inventario web antiguo de 87 funciones. Se integra con playerName, modo requerido y categoryBits/maskBits opcionales (0). Modos admitidos -1..5; el modo -1 usa las máscaras. Evidencia SWF 1.948: handler 144,43, inline #13, cuatro encoded (código de jugador, modo, categoría, máscara). El filtro 04-06-02-07-08-07-07-04-07-01-01 confirma selección de preset/custom y el modo normal con categoría 1/máscara 22. Cambios enviados a todos los clientes; no hay implementación vacía ni modificación de la SWF. Queda auditar reenvío a quienes entran tarde y persistencia entre respawns según contrato.

VerifyLuaApi ahora puede recibir la ruta del módulo oficial. Ejecuta el Lua completo con un jugador simulado y los cinco fixtures iniciales, aislando mapas/lecturas de jugador/escrituras de cuenta. Procesa los callbacks pendientes y verifica que se registre eventLoop y se solicite un P50 en lugar del mapa de emergencia. Resultado: dos eventos de datos, bienvenida del módulo y mapa 4897. También comprueba nombre completo, traceback limitado, política de comandos y fixture independiente de colisión más máscaras custom y destinos inexistentes. Pasa VerifyShamanObjects. Esto verifica el arranque simulado, no una partida visual completa ni todas sus funciones.

Archivos de producción editados directamente: GetLib.java, JsePlatform.java, SystemLib.java, ExecLib.java, L_Room.java, PlayerConnection.java y LUA_THREAD.java. La referencia antigua sigue cubierta (87/87), pero el módulo demuestra que esa lista no contiene toda la API más reciente.

## Bloque 18: comunidad en el nombre Lua de sala

La siguiente entrada real seguía fallando: el log de LUA_THREAD mostraba attempt to get length of nil al parsear el nombre del módulo. El servidor construye nombres con Lang en mayúsculas (EN-#parkour/ES-#parkour), mientras que el módulo oficial espera el prefijo de comunidad en minúsculas. La prueba anterior usaba artificialmente es-#parkour y no cubría esa diferencia.

GetLib conserva ahora el nombre completo y normaliza exclusivamente el prefijo de dos caracteres anterior al guion. Mantiene intacto el resto del nombre y los nombres internacionales que comienzan por * o @. No se cambia el nombre interno de la sala ni el código Lua de parkour.

VerifyLuaApi ejecuta ahora el módulo con nombre interno ES-#parkour y el mismo finder/InputStream/modo texto que usa LUA_THREAD. Comprueba EN/ES y los prefijos *#/@#. Con jugador simulado y datos iniciales se muestra la bienvenida, se procesan dos eventos de datos y se pide el P50 4895. Prueba completa Lua correcta. Falta confirmar la nueva entrada visual del usuario.

## Bloque 19: identidad de mapas de usuario y P50

El módulo ya arrancaba, pero clasificaba los P50 como mapas vanilla: currentMap devolvía "4897" en lugar de "@4897". GetLib ahora devuelve String @ID para mapas de usuario y número para VanillaMap. Se alinea también el valor interno que actualiza L_Room en eventNewGame; xmlMapInfo sigue exponiendo mapCode numérico y el permiso real, sin falsificar un P50 como P41.

Se comprobó en SQL que los 24 P50 tienen DS, checkpoints C=22 y silla final azul; ninguno contiene una toca T. Se exportaron como fixtures de prueba de solo lectura. El módulo, que originalmente solo acepta P41 al contar estadísticas, admite también el P50 local mediante un cambio explícito en modes/parkour/maps.lua. Se recompiló con su builder, se sincronizaron las tres copias existentes y luaCode en MongoDB. No se cambiaron los mapas ni sus permisos en SQL.

VerifyLuaApi ejecuta ahora eventNewGame del módulo completo para los 24 XML reales, con metadatos de mapa y jugador simulado. Verifica que no haya mensajes de información inválida, mapa corrupto ni apagado de emergencia. Resultado PARKOUR_P50_NEWGAME_OK maps=24; pruebas Lua y chamán correctas. Sigue pendiente la prueba visual y de completar etapas en el juego.

El mínimo de cuatro jugadores únicos para guardar progreso pertenece al Lua oficial y no se modifica. No se elimina el aviso ni se fuerza un conteo falso de jugadores.

## Siguientes bloques necesarios para paridad

1. Física y objetos: revisión de propiedades opcionales adicionales de body/joint, pruebas de respawn y sincronización al entrar tarde.
2. Persistencia: comprobar loadFile/saveFile en MariaDB real y revisar los contratos ya existentes de datos por jugador, límites y ámbito de autor.
3. Interacciones: comprobar NPC y meep; callback de invocación y tabla de objeto. Auditar todas las firmas existentes y las actualizaciones de estado antes de eventos; comprobar contacto y bonus con un cliente conectado.
4. Funciones de eventos: configurar códigos y comprobar recompensas, compras, banner y ciclo temporal con cliente y base reales. Probar AIE y el audio con recursos reales.
5. Completar `tfm.get` y bibliotecas estándar (`debug`, `coroutine`, etc.), revisar límites/errores/permisos y ejecutar los módulos originales sin modificaciones en un entorno de prueba.

El código se integra en `src/main/java/`; no hay un parche de API externo ni una capa que sustituya las clases compiladas.
