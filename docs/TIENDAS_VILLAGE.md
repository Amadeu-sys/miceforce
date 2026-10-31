# Tiendas de Village

Catálogo contrastado con las páginas de la wiki el 25 de octubre de 2026. Esto refleja lo documentado por la wiki, no una extracción del servidor oficial; por ejemplo, Oracle fecha su tabla en septiembre de 2024.

| NPC | Ofertas permanentes |
| --- | ---: |
| Oracle | 19 |
| Papaille | 6 |
| Elise | 1, más 4–8 ofertas rotatorias |
| Buffy | 16 |
| Delphilante | 14 |
| Indiana Mouse | 14 |
| Prof | 1 |
| Cassidy | 5 |
| Von Drekkemaus | 20 |

Se conserva el identificador interno `Von Drekkemouse` para que coincida con el NPC existente. Charlotte se conserva sin cambios; no pertenece a los nueve NPC revisados. No se retiran objetos ya adquiridos de ninguna cuenta.

## Datos y protocolo

`data/npcs.json` contiene los NPC y sus ofertas. Las filas son `[tipo, id, cantidad, tipoMoneda, idMoneda, precio]`; el tipo de moneda admitido es 4 (inventario). Las ofertas de Survivor añaden un séptimo elemento `{stat, minimum}`. `survivor` cuenta rondas sobrevividas y `survivor_killed`, eliminaciones; los requisitos se verifican tanto al abrir la tienda como antes de cobrar.

Los tipos de premio nativos son 1 insignia, 2 orbe, 3 título, 4 consumible y 5 accesorio. El tipo 5 y su identificador completo se comprobaron en el lector y renderizador de la SWF local 1.948. Se utiliza el paquete existente 26,38 y el receptor de compra 100,75/10. No se modifica la SWF.

| NPC | Accesorio | ID completo | Moneda / precio | Insignia |
| --- | --- | ---: | --- | ---: |
| Oracle | Cuello 50 | 450 | 2505 / 50 | 347 |
| Buffy | Ojos 38 | 138 | 2506 / 50 | 349 |
| Cassidy | Cabeza 203 | 10203 | 2508 / 50 | 348 |
| Delphilante | Orejas 65 | 265 | 2509 / 50 | 351 |
| Von Drekkemaus | Boca 73 | 373 | 2507 / 50 | 350 |

Se guardan moneda, accesorio e insignia en una sola actualización de la cuenta. Si falla el almacenamiento, no se cobra ni se entrega el premio en memoria. Los accesorios no se equipan, personalizan ni marcan como favoritos automáticamente. Los identificadores de insignia están integrados en `shop/catalog/json/shop_badges.json`, compartido con la tienda y la reconciliación de objetos poseídos. Se reutiliza el aviso nativo 8,42. No se envía la tienda completa al comprar en un NPC.

El catálogo JSON de ofertas prevalece sobre las ofertas antiguas de SQL; los datos visuales/posiciones de NPC existentes en SQL conservan prioridad.

## Elise

La selección cambia a las 00:00, 06:00, 12:00 y 18:00 UTC para salas nuevas. Cada sala conserva el bloque horario de su creación. Las ofertas son reproducibles durante ese bloque, incluso al cerrar y volver a abrir la ventana. Hay una o dos ofertas por moneda admitida (2253, 2254, 2260 y 2261), con cantidades de 1 a 10 y precios de 1 a 5. Siempre se añade el intercambio permanente de una pluma por cinco consumibles 21.

El conjunto local tiene 142 consumibles conocidos y utilizables de las categorías de objetos, transformaciones, mascotas y otros. Excluye monedas, inventario de aventura, cofres/no utilizables y los IDs excluidos expresamente por la wiki: 0, 21, 407, 2251, 2439, 2515, 2516, 2498, 7 y 2447. El conjunto está explícito en `EliseRotation.pool`; no se inventan IDs ausentes del inventario local.

## Verificación

`src/test/java/protocol948/VerifyVillageShops.java` ejecuta el catálogo y las compras reales con almacenamiento de cuenta simulado: los cinco accesorios, sus insignias y avisos, cobros únicos, fallos de escritura, requisitos distintos de Survivor, intercambios de Prof/Papaille/Oracle y cien periodos de rotación de Elise. `VerifyLuaApi` comprueba además la compatibilidad de las tiendas/regalos de eventos Lua. Estas pruebas no sustituyen la comprobación visual en Flash.

## Fuentes

- [Oracle](https://transformice.fandom.com/wiki/Oracle)
- [Papaille](https://transformice.fandom.com/wiki/Papaille)
- [Elise](https://transformice.fandom.com/wiki/Elise)
- [Buffy](https://transformice.fandom.com/wiki/Buffy)
- [Delphilante](https://transformice.fandom.com/wiki/Delphilante)
- [Indiana Mouse](https://transformice.fandom.com/wiki/Indiana_Mouse)
- [Prof](https://transformice.fandom.com/wiki/Prof)
- [Cassidy](https://transformice.fandom.com/wiki/Cassidy)
- [Von Drekkemaus](https://transformice.fandom.com/wiki/Von_Drekkemaus)
