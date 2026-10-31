# Tienda de Miceforce

Catálogo activo dentro del proyecto: `shop/catalog/`.
Origen: `C:/Users/Administrator/Desktop/hypeforce-master`, sin modificar.

- `json/shop_items.json`: 1.727 pieles/accesorios, precios, estados, número de colores y paletas `defaults`.
- `json/ShamanItems.json`: 458 objetos de chamán.
- `json/shop_badges.json`: correspondencias de insignias.
- `json/shop_emojis.json`: catálogo ampliado de emojis, incluidos básicos y recompensas de eventos.
- `ShopFullLooks.json`: conjuntos; solo se anuncian los que tienen estado 1, como en Hypeforce.
- `json/shop_banners.json`: catálogo ampliado de banners; el ID 1 sigue gratuito, equipable y no comprable.
- `Shop.json` y `ShamanShop.json`: copias de referencia del formato anterior, conservadas junto al catálogo principal.

`manifest.json` registra procedencia y SHA256 de los archivos copiados sin conversión.

## Carga y personalización

El código de `src/main/java/main/mfserver/net/ShopCatalog.java` carga los JSON al iniciar mediante `MFServer.LoadShopData`. Compras, equipamiento y personalización están en `ShopTransactions.java`. Los métodos originales `PlayerConnection.sendShopList`, `sendLookChange` y `sendProfile` escriben directamente los paquetes actuales. No hay adaptadores entre versiones ni conversión posterior al envío. Las cuentas e inventarios continúan en MongoDB.

Se conservan los paquetes 948. Comprar y equipar usan IDs completos de 32 bits. Se reconocen claves antiguas del inventario cuando no coinciden con un ID del catálogo nuevo.

La propiedad `colors` limita los colores admitidos. Al desbloquear la personalización se inicializa la paleta desde `defaults`. Al enviar menos colores se completan los demás desde esa paleta. Los colores guardados se mantienen al actualizar la tienda. La personalización bloqueada se anuncia como -1 y comprar no marca favorito.

Emojis y banners se compran con los precios y monedas de sus JSON. Las compras se guardan en MongoDB junto con el saldo; los campos `shopEmojis`, `shopBanners` y `equippedBanner` conservan el inventario y la selección al reconectar. Las cuentas anteriores comienzan con listas vacías. El banner se puede quitar con la selección 0 y aparece en el perfil. Los emojis comprados se pueden usar en la sala; se conservan los emojis básicos gratuitos. Las peticiones se procesan en `ShopTransactions.java` (149/25, 149/32 y 149/33).

## Verificación

Fuentes: `src/main/java/`. Pruebas: `src/test/java/protocol948/`.

Ejecuta `COMPILAR_SERVIDOR.cmd` después de modificar Java. Compila exclusivamente desde `src`, con las bibliotecas de `lib/`. Cada compilación genera un JAR con identificador propio en `build/miceforce/`; `current-jar.txt` selecciona el que usará `INICIAR_SERVIDOR.cmd`. Así no se sobrescribe el JAR de una JVM en ejecución. `Acun-948.jar` es una copia para herramientas y pruebas. No se cargan las clases parcheadas de D: ni el JAR anterior. Los JSON se leen al iniciar: después de editarlos basta reiniciar el servidor.

`VerifyShop948` comprueba las 1.727 paletas, el catálogo de chamán, saldos de compra, compra duplicada, equipamiento de piel con ID grande, bloqueo/desbloqueo de personalización, conservación de colores predeterminados y lectura completa de dos actualizaciones de tienda. Usa un jugador simulado, sin escribir cuentas reales.

Respaldo previo: `D:/Miceforce/backups/before-hypeforce-shop-20261020T173102Z/classes/`.

## Emojis y banners completos para el servidor privado

Los IDs con recursos publicados se incorporan aunque originalmente fueran recompensas de evento.
Los emojis básicos 1-10 tienen precio cero. Los nuevos emojis usan 200 quesos o 20 fresas,
y los nuevos banners 1.500 quesos, siguiendo los precios ya utilizados en Miceforce.
Los precios de entradas existentes se conservan.

`tools/sync-shop-extras.py` comprueba cabecera y dimensiones PNG en las rutas oficiales usadas por la SWF,
amplía los dos JSON y registra los rangos consultados en `json/shop_extras_sync.json`.
No instala dependencias ni descarga imágenes completas. Los IDs ausentes no se añaden;
las entradas existentes no se eliminan por un error de red.
El informe solo acredita los rangos consultados, no una enumeración ilimitada del servidor remoto.

Pruebas: `VerifyAllShopExtras` comprueba compra, saldo, posesión, duplicados y equipamiento de todas las entradas.
`VerifyShopExtras` comprueba además persistencia BSON y el selector de emojis.
