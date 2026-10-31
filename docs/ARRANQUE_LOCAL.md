# Arranque local de Miceforce

El servidor se compila desde `src/main/java/`. No utiliza clases parcheadas ni catálogos externos al proyecto.

- `COMPILAR_SERVIDOR.cmd`: compila con el JDK 8 instalado y las bibliotecas de `lib/`.
- `INICIAR_SERVIDOR.cmd`: inicia el JAR seleccionado por `build/miceforce/current-jar.txt`, con `lib/mysql-connector-j-8.4.0.jar` antes de las demás bibliotecas. Escucha en TCP 4747.
- `DETENER_SERVIDOR.cmd`: detiene únicamente el proceso de Miceforce registrado por el iniciador.
- `ABRIR_CLIENTE.cmd`: inicia el HTTP local en 127.0.0.1:8081 y abre el reproductor Flash incluido. El cliente está en `web/Transformice-948-local.swf`.

Cada compilación produce un JAR con identificador propio. Compilar no modifica el archivo utilizado por una JVM que ya está ejecutándose. Después de cambiar Java, compila y reinicia.

El entorno instalado usa Java 8 de Eclipse Adoptium, MySQL 8.4 en 127.0.0.1:3306 (bases `game` y `ranking`) y MongoDB en 127.0.0.1:27017 (bases `oyun` y `kayit`). Los iniciadores no reinstalan ni reimportan las bases.

El protocolo está implementado en `Packet`, `PlayerConnection`, sus lectores de `net/packet/inbound` y los paquetes de `data_out`. La resolución de salas está en `Room`; la selección de idioma en `Dil`, con `data/languages.json`. Tienda: `ShopCatalog`, `ShopTransactions` y los métodos originales de `PlayerConnection`. No existen adaptadores de paquetes entre versiones.

Los registros se consultan en `logs/servidor.stdout.log`, `logs/servidor.stderr.log`, `logs/server.log` y `logs/protocol948.log`. El registro de protocolo anota identificadores y tamaños, sin contraseñas ni cuerpos de paquetes de login.

El catálogo de tienda está en `shop/catalog/`. Los inventarios de las cuentas permanecen en MongoDB. Consulta `docs/TIENDA.md` para los campos de la tienda y las pruebas.

## Hall

La solicitud 149/21 recibe 144/36, según el receptor de la SWF. Incluye siete listas (quesos, primeros, rescates, podios de racing, bootcamp, eliminaciones de survivor y defilante), seguidas por las posiciones y valores propios. Los campos numéricos usan enteros codificados. Se muestran estadísticas acumuladas; no se implementa un reinicio mensual. Los jugadores conectados aportan sus valores actuales, aunque todavía no se hayan guardado. Código en PlayerConnection y MFServer. Prueba: src/test/java/protocol948/VerifyHall.java.
