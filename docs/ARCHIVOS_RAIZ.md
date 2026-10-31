# Revision de los archivos de la raiz

| Archivo original | Funcion y resultado |
|---|---|
| `.gitignore` | Reglas para excluir archivos generados y datos locales de Git. Se ampliaron para la estructura actual. |
| `.project` | Define el proyecto Java para Eclipse y el editor Java. Se conserva; XML valido. |
| `.classpath` | Rutas de las fuentes y dependencias de Eclipse. Se elimino una ruta imposible que mezclaba tres carpetas y se separo la salida del servidor activo. |
| `Acun.iml` | Modulo IntelliJ para editar fuentes Java 11. Se actualizaron las salidas y exclusiones. |
| `acun.properties` | Variables de una exportacion Ant antigua: apuntaban a un Mac de otro usuario. Se retiro junto a acun.xml; el arranque actual no los lee. |
| `acun.xml` | Script Ant exportado de IntelliJ, con rutas antiguas. Duplicaba el sistema de compilacion; queda en no sirve. |
| `bad_isp` | Lista binaria MessagePack de proveedores/ASN bloqueados. Ahora data/filters/bad_isp.msgpack. Se corrigio el inicio que descartaba la lista y ponia un ASN fijo. |
| `bad_words` | Lista binaria MessagePack de palabras filtradas. Ahora data/filters/bad_words.msgpack; lectura y escritura por API conservadas. |
| `columnHashes` | Mapa Java serializado de compatibilidad. En esta version no se encontraron consumidores fuera de lectura/guardado. Se conserva vacio en data/state por compatibilidad. |
| `IpHashes` | Vector Java serializado de cuatro enteros de compatibilidad. No se encontraron consumidores fuera de lectura/guardado. Se conserva en data/state. |
| `fashion` | Looks registrados mediante /fashion; contiene entradas reales. Se conserva en data/state/fashion.ser. |
| `info` | Contadores internos por dia, consultados tambien desde la API. Se conserva en data/state/info.ser. No es la base de cuentas. |
| `i` | Texto compiz --replace: comando del escritorio Linux, sin referencia en el servidor. Se retira a no sirve. |
| `nb-configuration.xml` | Preferencias opcionales de NetBeans/RequireJS sin efecto en el servidor. Se retira a no sirve. |
| `pom.xml` | Configuracion Maven de las fuentes. Se corrigieron Java 11, la ruta de fuentes y la clase principal del manifiesto. Salida en build/fuentes para no sobrescribir el servidor activo. |
| `README.md` | Guia de la estructura y de uso diario, actualizada. |
| `ABRIR_CLIENTE.cmd` | Abre el cliente Flash local; se conserva. |
| `INICIAR_SERVIDOR.cmd` | Inicia Java 8, dependencias y servidor local; se conserva. El script crea las nuevas carpetas y usa logs/. |
| `DETENER_SERVIDOR.cmd` | Detiene el PID del servidor verificando que corresponde a Miceforce; se conserva. |
| `REPARAR_TIENDA.cmd` | Valida y aplica el catalogo con respaldo y reinicio; se conserva. |
| `server.log` | Historial del servidor: se conserva en logs/server.log y el registro nuevo continua alli. |
| `server.log.1` a `.4` | Registros historicos de instancias anteriores; se guardan en no sirve. |
| `server.log*.lck` | Bloqueos creados por Java al abrir registros. Los antiguos se trasladan solo con el servidor detenido; el activo nuevo pertenece a logs/. |

## Alcance de la comprobacion

Los datos binarios se comprueban con los lectores Java/MessagePack que usa el servidor, sin vaciarlos ni modificar cuentas. Los cambios de rutas se aplican al JAR mediante clases de reemplazo y tambien a las fuentes de referencia.

El JAR activo Java 8 es anterior a las fuentes Java 11. La revision del pom y de los XML no equivale a compilar todas las fuentes: Maven y JDK 11 no estan instalados. Los cambios de esta revision no sustituyen ese JAR.
