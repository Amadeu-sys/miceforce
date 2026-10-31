# Herramientas de moderacion de la SWF 1.948

Revision estatica del 21/10/2026. En esta fase no se modifico el servidor ni la
SWF. Se compararon las cadenas ABC de web/Miceforce-local.swf (antigua, ZWS)
con web/Transformice-948-local.swf, y se siguieron los controles y constructores
de paquetes desensamblados de la 948. Una interfaz presente no implica que el
servidor ya implemente su comportamiento.

## Novedades identificadas frente al cliente antiguo

| Herramienta | Evidencia en la 948 | Estado de la source |
|---|---|---|
| Stafflog nativo | Ventana con General, Given sanctions y Cancelled sanctions; el receptor es S>C 100,105. Estos nombres no figuran en el ABC antiguo. | No se encontro emisor de 100,105. Los comandos log y casier existentes no equivalen a esta ventana. |
| Accesos banH / ibanH en la fila del reporte | Ambos usan C>S 25,25: UTF del jugador y un byte booleano; banH envia false, ibanH envia true. Los identificadores no figuran en el ABC antiguo. | El manejador de Token1 == 25 no implementa Token2 == 25. Existen comandos banhack/ibanhack, que habra que conectar conservando permisos y politicas de sancion. |
| Boton de inspeccion physics | El menu de la fila construye mouse_physics seguido del nombre del jugador. La cadena physics no figura en el ABC antiguo. | No se encontro un comando mouse_physics. Hay que seguir su flujo y definir la respuesta antes de implementarlo. |

## Opciones que ya existian pero tienen soporte incompleto

| Funcion | Solicitud de la SWF | Diferencia encontrada |
|---|---|---|
| Apertura/cierre de Modopwet | C>S 25,2: un byte booleano. | El manejador actual solo contempla 25,26; no contempla 25,2. |
| Watch / Follow | C>S 25,24: UTF jugador, booleano (false=watch, true=follow). | Se lee solo el nombre, se entra oculto a la sala y se llama watch; se ignora el booleano y no hay seguimiento persistente. |
| Detener seguimiento | C>S 25,28, sin cuerpo. | Sin manejador. El menu lo registra como stopfollow. |
| Filtro y orden de reportes | C>S 25,26: UTF y TRES booleanos. | El servidor lee solo dos. Ademas, el filtro por cantidad de reportantes esta comentado en openMP. Las semanticas de los tres indicadores deben seguirse hasta sus controles antes de corregirlas. |
| Notificaciones por comunidad / stopcn | C>S 25,12: booleano, byte de cantidad, UTF por comunidad. Al desactivar envia false y cantidad 0. | Se lee enabled pero no se usa; solo se guarda la lista. Hay que revisar la entrega real de notificaciones. |
| Chatlog | C>S 25,27: UTF del jugador. | Existe processChatLog y respuesta 25,10; requiere comprobar estructura y presentacion con la SWF. No es una herramienta nueva. |

Los textos de refresco automatico, filtro de reportes de un solo jugador,
comunidades, ChatLog, stopfollow y stopcn ya aparecen en la SWF antigua.

## Referencias del cliente

- Panel Modopwet: `%04%07%03%07%08%04%01%03%03%03%08%07%01`.
- Fila de reporte y menu: `%02%05%05%01%01%06%07%04%05`.
- Ventana Stafflog: `%01%07%04%08%05%06%02%02%05%07%04%08`.
- Dispatcher 100,*: `%08%04%02%06%07%02%04%02%03%07%04%03`, rama 105.
- Encoder 25,25: `%01%03%03%03%05%04%03%03%05%06%07%08%04`.
- Encoder 25,24: `%01%04%08%07%03%04%05%06%06%04%02`.
- Encoder 25,26: `%07%08%08%02%08%03%06%04%04%08%07%06%05`.
- Encoder 25,28: `%07%02%05%04%07%01%04%02%01%06%05`.
- Encoder 25,2: `%06%04%01%04%03%06%04%08%08%02%05%06%02`.

Stafflog 100,105 lee tres UTF, un uint32, una longitud int32 y un bloque zlib
que se convierte en texto UTF-8; luego otro uint32, otra longitud int32 y otro
bloque zlib UTF-8. Se pasan siete argumentos a la ventana. Los significados
precisos de los tres textos y los dos contadores quedan pendientes de seguir
en el metodo receptor de la ventana; no deben inventarse al serializar.

## Orden propuesto de trabajo

1. Corregir apertura, respuesta y filtros de Modopwet.
2. Separar watch/follow y atender stopfollow y notificaciones.
3. Conectar banH/ibanH a las sanciones existentes con comprobaciones de permisos.
4. Integrar Stafflog nativo con los registros existentes.
5. Terminar la inspeccion del comando mouse_physics antes de habilitar el boton.

Las pruebas visuales y las acciones reales de moderacion no se ejecutaron en
esta fase de inventario.

## Implementacion: primera fase

Se corrigio directamente PlayerConnection.java, Dil.java, Rapor.java y Raporlar.java:

- C>S 25,2 abre/cierra el estado del panel por conexion. Al abrir se envian
  las comunidades en S>C 25,12 (ushort + UTF por entrada) y la lista 25,2.
- 25,26 consume comunidad y los tres booleanos: incluir reportes de un solo
  jugador, ordenar por tiempo (en vez de cantidad) y direccion descendente.
  El tercer indicador se sigue hasta el comparador del cliente, no se ignora.
- Se conserva la seleccion al cerrar y reabrir; el refresco no envia datos
  mientras el panel esta cerrado. Se mantienen controles de rango >=4.
- Las comunidades usan el mismo catalogo que la seleccion de idiomas y los
  alias en/gb se normalizan a EN.
- El identificador ushort de cada reporte es estable durante su vida en
  memoria. Ya no se trunca el timestamp Unix a 16 bits.
- Cada reportante guarda su fecha real; el short de antiguedad se envia en
  minutos. Karma, razones UTF, tipos, moderadores y mute conservan el orden
  que lee la SWF. La duracion del mute proviene de Yasaklama.surev (horas).
- El limite sigue siendo 60 filas, compatible con el contador byte firmado.
  Los contadores de moderadores y reportantes se limitan a 127.
- Se conserva la limpieza de reportes vencidos a los 30 minutos y la lista
  activa excluye desconectados, baneados y reportes ya atendidos, como antes.
- El campo de horas totales jugadas se envia como 0: esta source no tiene un
  acumulado persistente disponible. Antes se enviaban horas desde el reporte,
  que no representan tiempo de juego.

VerifyModeration usa el manejador real y decodifica todas las respuestas con
el orden de la SWF. Cubre filtros, ambas direcciones, alias de comunidad,
apertura/cierre/reapertura, permisos, ids, tiempos, mute, listas vacias y el
limite de 60 filas. Usa reportes sinteticos en memoria sin escribir bases.
El usuario comprobo visualmente que el panel y el selector de comunidades abren.
Watch/follow, notificaciones, banH/ibanH y Stafflog siguen pendientes.

## Botones S, M y L

- S envia `/sonar nombre`. Command lo autoriza con rango >=4. La SWF actual
  inicializa la captura con 144,55 (int codigo, bool, short canal); termina
  con 145,181 (int codigo). Los eventos 149,8, subtipos 1 y 3, contienen
  byte tipo, byte keyCode e int milisegundos. Se muestran en la ventana
  Sonar nativa 144,17 (ushort limite, UTF nombre, UTF texto). No se usan
  los identificadores de la referencia Python antigua. Cerrar la ventana
  envia `/sonar nombre fin`; tambien se admite end y reload. Cada moderador
  mantiene su objetivo; uno no cancela la captura de otro.
- L envia `/l nombre`: es el historial de CONEXIONES, no el chatlog.
  Es alias de logcon con el mismo permiso >=4. Consulta la coleccion giris
  de MongoDB, donde el login realmente guarda las conexiones; la tabla SQL
  antigua estaba vacia. Lee hasta 200 entradas por jugador o IP. Para entradas
  antiguas sin time_stamp utiliza la fecha del ObjectId. Los nuevos logins
  guardan explicitamente time_stamp y comunidad.
- M envia `/mouse_physics nombre`. Solicita al cliente del objetivo el
  cuerpo fisico real mediante 144,42 + int identificador de consulta.
  La SWF responde 149,23: int identificador, dos encoded de dimensiones,
  bool cuerpo activo y, si existe, cinco int: densidad x100, masa x1000,
  friccion x100, restitucion x100 y potencia de salto x100. Se muestran
  esos valores en el chat del moderador, como el diagnostico original.
  No muestra coordenadas ni velocidad y no inventa valores por defecto.
  La consulta vence en 10 segundos; solo acepta la respuesta del objetivo
  y para el identificador pendiente. Duplicados y respuestas no solicitadas
  no se reenvian. Un cuerpo ausente produce un aviso en vez de cifras falsas.
  Referencia SWF: dispatcher nuevo registra 36906 -> inline_method#14,
  que llama al serializador 38167 (149,23) con el sprite local.
- El chatlog del desplegable, independiente de L, respondia 25,10 con solo
  dos UTF por fila y sin contador final. Ahora envia UTF nombre, byte filas,
  tres UTF por fila (sala, mensaje, fecha) y byte 0 para canales privados
  que esta coleccion no almacena. Se elimina la fila ficticia inicial.

VerifyModeration tambien comprueba eventos Sonar a traves del manejador real,
inicio/cierre, varios observadores, permisos, consulta/respuesta fisica real,
escalas, objetivo correcto, duplicados, cuerpo ausente y la decodificacion
completa del chatlog, incluido historial vacio. Sin modificaciones de la SWF
ni escrituras de prueba en bases de datos. Falta comprobar estos botones en juego.

Las dimensiones reportadas no se comparan con constantes para aceptar la
respuesta: un valor distinto no debe desconectar al jugador observado. Se
muestran dimensiones no estandar como dato adicional y se conserva el
control de longitud y de consulta/objetivo pendiente.
