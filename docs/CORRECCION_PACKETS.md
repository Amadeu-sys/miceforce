# Paquetes reportados por el cliente

Revisión del 21/10/2026 contra los receptores desensamblados de la SWF actual.
Los mensajes CLIENT_ERROR se conservan para detectar errores posteriores.

| Paquete | Corrección |
|---|---|
| 14,4 | Reinicio de `_Vote.Initialisation()`: sigue siendo antiguo y se encapsula con `MFServer.pack_old` en 1,1, sin argumentos. No se envía como paquete binario independiente. |
| 28,3 | Configuración de tienda: short, short, byte, short. Se conservan los valores 22,80,10,175. |
| 28,13 | Se conserva la habilitación y se añade el UTF requerido; vacío al no haber texto configurado. |
| 8,12 | Asignación individual de chamán: int, byte, short, ushort, boolean, int. Se añade el indicador de habilidades desactivadas y el valor inicial 0 del campo final del cliente. |
| 8,21 | Transformación de UN jugador: int de jugador, byte de modo, byte de nivel, ushort de insignia, boolean de habilidades desactivadas. Sustituye el envío incorrecto de dos códigos de jugador. |
| 8,70 | Aventuras: puntos del evento, requisito de recompensa y cantidad de reliquias pasan de short a int. Se mantienen eventos, insignias, requisitos y pertenencia. |
| 8,66 | Transformacion en vampiro: int de jugador y dos booleanos (transformacion e interacciones de vampiro activadas). Se corrigen ambas variantes de setVampirePlayer; antes se enviaba solo el int. |
| 5,48 | Union de ratones de /funcorp linkmice *: se envian solamente parejas completas. Con un numero impar de jugadores el ultimo queda sin unir, en lugar de enviar un paquete truncado. |

La asignación/transformación usa los mismos constructores en reaparición,
salas all-shaman y Lua setShaman. La bandera disableSkill de Lua se transmite.
La selección normal de dos chamanes sigue utilizando 8,11.

Evidencia de la SWF: dispatcher `%02%05%01%04%02%06%03%02%06%04`,
decodificador 8,12 `%08%03%08%02%03%06%06%01%03%06%03%05`,
28,13 `%07%02%04%08%08%04%01%08%04%02%02`,
8,70 `%01%06%05%08%04%03%02%04%04%01%06%07`,
receptor antiguo 14,4 `%06%01%08%08%03%04%03%03%07%02%08%04%01`.

Validación: compilación Java 8; VerifyReportedPackets decodifica los paquetes
completos, hace una solicitud real 8,70 al manejador con un evento sintético y
valores mayores de 65535, sin escribir bases de datos. VerifyShaman comprueba
selección individual/doble, flags y previsualización de objetos.
La verificación visual dentro del juego sigue siendo necesaria.

Revision posterior al arreglo de resortes: no habia nuevos CLIENT_ERROR ni
PACKET_REJECTED desde el reinicio de las 19:41 del 21/10. Los fallos 8,66 y 5,48
se detectaron comparando el codigo con la SWF, no como errores nuevos del log.
El decoder de 8,66 es `%01%07%06%05%02%01%04%07%01%08`; 5,48 se lee en el
dispatcher principal. VerifyReportedPackets ejercita ambas variantes de vampiro
y grupos de 0 a 5 ratones, verificando parejas completas y sin repetidos.

## Revision de banderas sociales

Se revirtio el cambio experimental de UtilUI: no se habia demostrado que
el cargador fuera la causa. SWF restaurada a SHA256 C9464D778856E80963F6DC76DC0FFA27A9AFB1CDF6CCA2D66BF073E8E232FD6F.
Hypeforce Tribulle.buildFriendData y buildTribeMemberData envian int juego
(4 conectado) y UTF player.roomName completo, con comunidad, sin campo de
bandera separado. Miceforce usa el mismo esquema mediante Tigin. Falta
comprobar el contenido real de localizacion. El registro posterior confirmo
game=4, community=ES, length=4, y el usuario confirmo que las banderas ya
se ven con la SWF restaurada. No se demostro una causa adicional; se retiro
el diagnostico temporal sin alterar el formato de los paquetes.

## Boton de configuracion en mapas con camara

El control nativo -7003 se mueve a la raiz de la interfaz, igual que la
ventana de configuracion. Antes quedaba en la capa de texto Lua, afectada
por la camara de mapas largos. Mantiene x=774, y=28, icono 20x20 y hover.
Cambio en tools/local/update-native-settings.py y SWF reconstruida; se
reaplico el cargador local de corona/emojis. Sin cambios en banderas ni
reinicio del servidor. Cerrar Flash y volver a abrir la SWF actualizada.

## Interfaz nativa de tareas

TasksPanel conserva las tareas, premios, paginacion y eventos tasks-*.
El puente de la SWF usa Window para el marco, Panel para cada tarea,
ProgressBar para el porcentaje y PushButton para actualizar, navegar
y quitar tareas vencidas. La X nativa envia tasks-close; los botones
de paginacion se deshabilitan en los extremos. La ventana esta en la
raiz de la interfaz y no se desplaza con la camara.

La barra recibe un unico porcentaje en un area 29,20 de alto 5, en lugar
de dos rectangulos de fondo/relleno. Requiere distribuir conjuntamente
TasksPanel.java y web/Transformice-948-local.swf. Reconstruccion mediante
tools/local/update-native-settings.py y tools/update-client-local-assets.py.
VerifyTasksPanel confirma el porcentaje, enlaces de accion, geometria y
cierre completo; tambien comprueba que configuracion conserva sus opciones.
Compilacion y ensamblado comprobados; validacion visual en Flash pendiente.

## Tareas: marco y botones de la tienda

Se sustituyen Window, Panel y PushButton de com.bit101 en el puente de
tareas por el contenedor propio del juego (clase 02-03-07-07-05-08-05-03-08)
y el boton de la tienda (08-06-03-08-03-06-01-06-03-04-02-04-08). Se utiliza
el metodo nativo de titulo/cierre y el estado habilitado del boton moderno.
El callback adapta el evento al manejador tasks-* existente.
Cada fila mide 92px con 8px de separacion; progreso y contadores tienen
espacio propio. Marco de contenido 520x384 mas titulo exterior.
La barra conserva ProgressBar; no se atribuye a la tienda.
Compilacion, ensamblado y prueba VerifyTasksPanel correctos; visual pendiente.

Ajuste del marco moderno: posiciones locales explicitas (0,0) para marco
y tarjetas, raiz en (140,55). El constructor del boton recibe x/y, no
ancho/alto; ahora recibe (0,0) y el ancho se pasa en su sexto argumento.
Esto evita desplazar el pie de pagina fuera de la ventana. Solo cambia
SWF y su script de reconstruccion; no requiere reinicio del servidor.

## API Lua: bloque base (24/10/2026)

Se contrasta C29,2 con el writer real de teclado: tecla encoded, Boolean,
x/y/vx/vy encoded. El servidor ya no intenta leer shorts y consume las dos
velocidades adicionales. S29,23 popup: coordenadas/ancho signed encoded,
manteniendo int32 ID, byte tipo, UTF e inverso de fixedPos. S29,18 admite
fadeOut; S29,31 implementa removeJoint con int16 ID. Textarea conserva su
formato ya actualizado y corrige alpha por defecto/conversion porcentual.

Incluye constantes, biblioteca base, estado consultado por Lua, callback
de color y timers. Detalles y limites en docs/LUA_API.md. VerifyLuaApi
ejecuta Lua real, cancela/crea timers durante callbacks, verifica packets
sin bytes sobrantes y comprueba system.exit en el ejecutor interactivo.
VerifyImages, VerifyTasksPanel y VerifyTengri pasan sin modificar bases.
Estos cambios requieren reiniciar el servidor; no modifican la SWF.

### Correccion de teclado tras prueba real

El cliente fue desconectado al pulsar espacio con `PACKET_REJECTED 29,2
EOFException`. Faltaba incluir 29,2 en la seleccion de cifrado msg: la
prueba anterior solo cubria el cuerpo ya descifrado y no detectaba esa
omision. El writer de la SWF activa el flag msg/XOR y su transporte lo
aplica antes del envio. Se agrega ese identificador a usesMsgCipher.
VerifyLuaApi ahora hace pasar una trama cifrada de 11 bytes por el
receptor completo y comprueba los argumentos finales de eventKeyboard.
Los registros de la prueba se aislan en build/lua-api/test-runtime/logs.

### API Lua: fisica y movimiento (24/10)

ExecLib y L_Room exponen freezePlayer (5,34), changePlayerSize (5,31),
setWorldGravity (5,28), moveObject y movePhysicObject (4,7). El movimiento
usa el discriminador de suelos, campos encoded y velocidades x100 que
lee la SWF 1.948. La gravedad utiliza componentes int32 x1000, duracion 0.
Se conservan las extensiones antiguas. VerifyLuaApi cubre defaults,
limites, offsets y coherencia de objectList; VerifyShamanObjects pasa.
No se modifica la SWF. Ver docs/LUA_API.md para evidencia y limites.

### API Lua: suelos y joints (24/10)

Room.addPhysicObject usa el cuerpo encoded real de 29,28, corrige las
colisiones por defecto, angularDamping y la cola UTF/Boolean. Su eliminacion
29,29 usa igualmente ID encoded. Room.addJoint corrige la alineacion de
29,30 (un solo flag grafico), damping/line, point4 y coordenadas con signo.
Se integra el receptor 149,19 y eventContactListener con contactInfos.
VerifyLuaApi y VerifyShamanObjects pasan; pendiente prueba visual.

### API Lua: parejas, globos y transformaciones (24/10)

Se registran linkMice, attachBalloon y giveTransformations en ExecLib.
L_Room usa 5,48 para parejas, 5,20 y 144,20/21 para globos. La fuerza
del globo se transmite x1000; el color usa variantes nativas 28..31.
PlayerConnection centraliza 27,10 y su permiso de transformacion.
VerifyLuaApi comprueba tambien la autorizacion real de entrada 27,11.
No se modifica la SWF; falta validacion visual de este bloque.

### API Lua: bonus (24/10)

Se integran addBonus y removeBonus con destino opcional. Room comparte
el builder 5,14 con las habilidades, incorporando ID y visibilidad sin
cambiar el overload antiguo. Eliminar usa 5,15 + int32. El receptor 5,25
lee el ID int32 y genera eventPlayerBonusGrabbed, conservando defilante.
VerifyLuaApi y VerifyShamanObjects pasan; falta prueba visual de bonus.

### API Lua: gravedad individual, oscuridad y fondo (24/10)

ExecLib registra setPlayerGravityScale y setPlayerNightMode; UILib registra
setBackgroundColor. L_Room emite 144,32 con tres encoded (ID y escalas
x1000), 144,33 con Boolean y 144,25 con int32 RGB. Este ultimo sustituye
la estructura UTF de la referencia antigua. Pruebas de defaults, signos,
destinos, color y errores pasan junto con VerifyShamanObjects. No cambia
la SWF ni se instala una dependencia. Pendiente comprobacion visual.

### API Lua: controles de modulo e inversion (24/10)

Se integran disableMortCommand, disablePrespawnPreview (144,8 + Boolean)
y setAutoMapFlipMode con estados true/false/nil. La previsualizacion se
reenvia al cargar mapa/entrar y se restaura al cerrar Lua. Se corrige el
segundo argumento de newGame: controla inversion, no carga diferida.
El packet MapData conserva el bit de inversion existente; no se inventa
otro packet para cambiar mapas. VerifyLuaApi y VerifyShamanObjects pasan.
Pendiente prueba visual del nuevo bloque.

### API Lua: sincronizacion de objetos (24/10)

Se registran getPlayerSync, setPlayerSync y lowerSyncDelay. Se conserva
8,21 encapsulado en 1,1 para anunciar coordinador; 5,52 lleva uint16 400.
Room centraliza el anuncio para rondas y entradas, quita isSyncer al
coordinador anterior y recuerda/restaura el modo local cuando Lua fuerza
un coordinador compartido. Se corrigen referencias obsoletas y empates.
VerifyLuaApi, VerifyShamanObjects y VerifyTengri pasan. Pendiente prueba
con varios clientes conectados; no se modifica la SWF.

### API Lua: audio (24/10)

Se registran playSound (144,38), playMusic (144,40) y stopMusic (144,41).
Se contrastan volumen int16, posicion opcional int32, canal y flags de
bucle/fade contra los callbacks de la SWF. Se utiliza UTF-8 estandar.
La extension system.playMusic conserva su firma/transporte anterior.
VerifyLuaApi y VerifyShamanObjects pasan. Falta prueba audible con un
recurso real; no se cambia el host de audio ni se modifica la SWF.

## Lua: NPC y AIE (24/10/2026)
Integrados addNPC (8,30), clic Lua de NPC (149,20, interacción 12) y setAieMode (144,30). Formatos verificados en la SWF 1.948. Pruebas VerifyLuaApi y VerifyShamanObjects correctas; validación visual pendiente. Detalles y límites en docs/LUA_API.md, bloque 10.


## Lua: archivos persistentes (24/10/2026)
Integrados system.loadFile/saveFile y eventos de respuesta usando MariaDB y cola de trabajo acotada. Sin packets nuevos. Ver bloque 11 en docs/LUA_API.md para alcance, permisos, tabla y pruebas pendientes.


## Lua: intervalo de eventos (24/10/2026)
Integrado system.luaEventLaunchInterval y conectado al inicio de eventos en Room: base 40 minutos mas margen 0-20 en lugar de cada 13 rondas. Conserva los filtros de elegibilidad y forceEvent. Sin packets nuevos. Compilacion y pruebas correctas; falta observar ciclo real. Detalles en docs/LUA_API.md, bloque 12.


## Lua: banner de evento (24/10/2026)
Integrado system.setLuaEventBanner para eventos instalados, usando 16,9 nativo. Corregida la sobrescritura del ID por 7 en cada checkVersion. IDs nativos comprobados en registro de SWF; fixtures/permisos probados. Sin cambios de SWF o de hosts; visual pendiente. Detalles y estado temporal en docs/LUA_API.md, bloque 13.


## Lua: puntos de aventura (24/10/2026)
Integrado system.giveAdventurePoint con contadores persistentes por temporada en evInfo.adventurePoints de la cuenta MongoDB. Recarga y total de aventuras conservan puntos por insignias. Respuesta 8,70 comprobada con lector SWF y prueba completa del receptor/respuesta; no cambia su formato. Pruebas sintéticas y codec BSON correctos, comprobación real pendiente. Ver docs/LUA_API.md, bloque 14 para códigos y alcance.


## Lua: tienda y regalos de evento (24/10/2026)
Integrados openEventShop/giveEventGift con catálogo existente y autorización por código. Actualizado sendBotShop 26,38: IDs int32 y dos textos al final de cada producto. Compra 100,75 con índice unsigned y persistencia conjunta de premio/descuento. Regalos con marca persistente contra duplicados. Pruebas de receptor real, cuatro tipos, compras y fallos correctas; comprobación con cliente/base real pendiente. Configuración y alcance en docs/LUA_API.md, bloque 15. Sin cambios en SWF.

