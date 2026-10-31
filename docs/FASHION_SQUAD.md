# Ventanas de Fashion Squad

Los clics registrados en `logs/protocol948.log` enviaron `149,12` y `149,16` sin cuerpo. El servidor no tenía manejadores para estas solicitudes.

Se añadieron las respuestas para abrir las dos ventanas nativas:

| Solicitud | Respuesta | Contenido |
| --- | --- | --- |
| 149,12 | 144,22 | Todos los conjuntos de `shop/catalog/ShopFullLooks.json` |
| 149,16 | 144,29 | Promociones de `shop/catalog/json/shop_sales.json` |

Solo acceden las cuentas con `yetki == 10` o `isFashion`. Se validan los paquetes completos. Abrir las ventanas no cambia ni publica artículos.

La respuesta de conjuntos contiene un entero de cantidad y, por fila, int ID, UTF nombre, **byte** fondo, UTF fecha, UTF look y byte estado. La respuesta de promociones contiene cantidad int y, por fila, int ID, UTF artículo, UTF inicio, UTF final, **int** descuento y byte estado. La lista inicial de promociones está vacía porque no existía un catálogo de ofertas en esta integración.

Los formatos se contrastaron con la implementación local de Hypeforce y con la SWF 1.948 actual. Su despachador de paquetes extendidos registra 36886 (144,22) en `inline_method#35`, que delega en la clase `0302020701050306010304`; 36893 (144,29) usa `inline_method#27`. El emisor de 149,12 construye el identificador 38156 y el de 149,16, 38160. No se modificó la SWF.

`VerifyFashionSquad` ejercita el receptor real, comprueba permisos y lee ambas respuestas completas, incluyendo una promoción de prueba exclusivamente en memoria. La comprobación visual en Flash queda pendiente.

Este cambio cubre la apertura de las ventanas. Las operaciones de añadir/quitar conjuntos (149,13/14) y promociones (149,18/17) todavía no están conectadas; requieren implementar su persistencia y la aplicación de las ofertas a los precios antes de considerarlas completas.
