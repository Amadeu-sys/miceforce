# Datos para mantener Miceforce actualizado

Revisión: 21 de octubre de 2026. Trabajo solicitado: investigar y documentar; no se han cambiado las reglas del juego durante esta revisión.

## Prioridades

| Prioridad | Datos | Utilidad | Estado local / acción pendiente | Fuente |
|---|---|---|---|---|
| 1 | Títulos de tienda y estrellas | Desbloquear recompensas al comprar | `build_shop()` solo cuenta `market`, omite `marketSaman`; `build_new()` usa una fórmula genérica. Revisar la regla específica de tienda y ejecutarla tras compra normal y de chamán. | https://transformice.fandom.com/wiki/Title/Shop |
| 1 | Efecto real de cada consumible | Evitar gastar objetos sin efecto | `data/inventory.json` contiene permisos y metadatos; varios efectos siguen siendo ramas antiguas por ID. Auditar TODOS los objetos marcados `canUse`, no asumir que el JSON implementa su efecto. | https://transformice.fandom.com/wiki/Inventory |
| 1 | Monedas | Mantener coherencia entre inventario y saldo | La source suma 50 por moneda 800/801; el wiki documenta 1 por moneda. Es una diferencia de economía, no un cambio que deba aplicarse sin decidir si se conserva la economía de Miceforce. | https://transformice.fandom.com/wiki/Coin |
| 1 | NPC, ofertas y monedas de pago | Village funcional, no solo personajes visibles | `data/npcs.json` tiene NPC y Shop. El respaldo `loadDefaultVillageBots()` solo carga personajes; sus ofertas están vacías. Integrar el bloque Shop con el flujo de compra y revisar los paquetes del cliente. | https://transformice.fandom.com/wiki/Title y https://transformice.fandom.com/wiki/Inventory |
| 2 | Ropa y pieles por categoría | Nuevos IDs, precios, disponibilidad y collectors | 1.727 artículos locales. Comparar categorías individualmente; producir diferencias, no reemplazar los precios locales indiscriminadamente. | https://transformice.fandom.com/wiki/Shop y https://transformice.fandom.com/wiki/Shop/Fur |
| 2 | Personalización y excepciones | Cobrar correctamente y no regalar personalización | La source usa precios y paletas locales. El wiki señala excepciones gratuitas en dos artículos; identificar IDs y verificar contra la SWF antes de habilitarlas. La cantidad y orden de colores se verifica en el asset, no se deduce de una imagen. | https://transformice.fandom.com/wiki/Shop y https://transformice.fandom.com/wiki/Shop/Head |
| 2 | Objetos de chamán | IDs por tipo, precios, collectors y personalización | 458 artículos locales. El precio de personalización 4.000/150 ya aparece en código; eso no verifica los IDs, el equipamiento ni la invocación de cada objeto. | https://transformice.fandom.com/wiki/Shop/Shaman |
| 2 | Inventario: límites, duración, intercambio y restricciones | Evitar pilas o efectos incompatibles | El servidor limita genéricamente a 4.096; faltan límites por objeto. Hay temporizadores de mascotas de una hora. Revisar por objeto, sin reducir inventarios existentes al importar datos. | https://transformice.fandom.com/wiki/Inventory y https://atelier801.com/topic?f=6&t=891324 |
| 2 | Misiones y recompensas | Que las compras y partidas avancen las misiones correctas | Las misiones tienen lógica e interfaz propias. Comparar objetivos/recompensas; revisar que comprar personalización no cuente como comprar un artículo. Conservar la interfaz propia. | https://transformice.fandom.com/wiki/Daily_quest |
| 3 | Emojis | IDs, precio, método de obtención y disponibilidad | 53 emojis de tienda locales; lista de poseídos enviada aparte. No mezclar emojis temporales, básicos, de tienda y de cofres. | https://transformice.fandom.com/wiki/Emoji |
| 3 | Cofres y recompensas de eventos | Listas válidas de premios | El wiki describe recompensas y límites; no inferir probabilidades si no están publicadas. Evitar conceder automáticamente premios de eventos por existir su imagen. | https://transformice.fandom.com/wiki/Chest |
| 3 | Títulos, insignias y recompensas de progreso | Mantener umbrales y requisitos actualizados | Separar tienda, estadísticas, eventos, módulos y recompensas exclusivas. Preservar títulos/insignias personalizados de Miceforce. | https://transformice.fandom.com/wiki/Title y https://transformice.fandom.com/wiki/Badge |
| 3 | Habilidades y experiencia | Niveles, costes, requisitos y condiciones | Contrastar tablas, pero conservar diferencias intencionadas del servidor y el modo local de pruebas. Validar los paquetes aparte. | https://transformice.fandom.com/wiki/Shaman |
| 3 | Historial de versiones | Detectar qué tablas revisar tras cada actualización | Sirve como señal de cambios, no como definición del protocolo. El wiki puede retrasarse respecto a la SWF 1.948. | https://transformice.fandom.com/wiki/Game_updates |

## Diferencias confirmadas en código

- `PlayerConnection.build_shop()`: `count = kullanici.market.size()`. El wiki incluye objetos de chamán y excluye emojis. La fórmula de estrellas también necesita una comprobación específica: el wiki dice una por cada 50 artículos adicionales, con máximo de ocho.
- Consumibles 800 y 801: la source añade 50 de moneda de tienda. No modificar por reflejo: primero decidir si esa tasa es una regla propia del servidor.
- `PlayerConnection.addInventoryItem()`: máximo general de 4.096. El wiki tiene límites distintos por objeto; por ejemplo, 500 tickets dorados. El formato de red de cantidad ya admite 16 bits.
- `MFServer.loadDefaultVillageBots()`: carga los nueve personajes del JSON, pero crea listas de ofertas vacías. Ver personajes en Village no demuestra que puedan vender.
- `Inventory.Rule`: ya lee el color de pincel; los demás metadatos como `fur`, `pet`, `letter` o `launchObject` todavía no están todos integrados como efectos genéricos. Las ramas de uso antiguas no cubren automáticamente los nuevos IDs.
- Las reglas de la wiki no son necesariamente las reglas deseadas para Miceforce. En particular, conservar la decisión del usuario de bloquear pinceles en Bootcamp, Racing, módulos y salas que deshabilitan consumibles.

## Qué sincronizar automáticamente

Primero: IDs, relaciones artículo/insignia, referencias de assets, categoría y requisitos explícitos.
Después de revisar diferencias: precios, collectors, límites, duración, monedas de pago y umbrales de recompensas.
No activar por una simple importación: eventos completos, exclusividades administrativas, probabilidades de cofres o cambios en la economía.

La API de MediaWiki probada funciona para `Shop/Fur`:

https://transformice.fandom.com/api.php?action=parse&page=Shop/Fur&prop=text&format=json

El mismo mecanismo de consulta puede ampliarse a otras páginas, pero sus tablas tienen estructuras distintas: no reutilizar el extractor de pieles como si todas compartieran columnas. Registrar título de página, revisión, fecha de consulta y URL de procedencia. Para saber la revisión y fecha, consultar también la información de revisiones de MediaWiki; todavía no se ha integrado ese metadato en el sincronizador actual.

No hay verificación de una API oficial única que publique todos estos catálogos. La API del wiki es comunitaria y puede tener retrasos o errores.

## Flujo de mantenimiento propuesto

1. Consultar las páginas necesarias y generar un informe de diferencias respecto a los JSON locales.
2. Validar IDs, categorías, claves duplicadas, relaciones ambiguas y compatibilidad con los assets de la SWF.
3. Separar los datos oficiales de las excepciones locales de Miceforce, conservando ambos en la source.
4. Aplicar solo los datos revisados con reemplazo atómico del JSON; una consulta vacía o parcial no debe borrar el catálogo.
5. Probar compra, regalo, recompensa, equipamiento y reconexión con un usuario simulado. Comprobar descuento una sola vez, persistencia y aviso nativo.
6. Reiniciar solo cuando corresponda aplicar cambios. No realizar consultas externas en cada compra.

Las compras son una cadena de operaciones: comprar -> guardar propiedad/saldo -> reconciliar insignias y títulos -> avanzar misión correspondiente -> guardar recompensas -> notificar al cliente. Probar la cadena, no solo que el JSON contenga un ID.

## Continuidad de lo ya implementado

### Archivos activos

- `shop/catalog/json/shop_items.json`: 1.727 artículos.
- `shop/catalog/json/ShamanItems.json`: 458 objetos de chamán.
- `shop/catalog/json/shop_emojis.json`: 53 emojis de tienda.
- `shop/catalog/json/shop_banners.json`: tres banners; el primero es gratuito y equipable.
- `shop/catalog/json/shop_badges.json`: 334 relaciones individuales (333 pieles y una de otro artículo).
- `shop/catalog/json/shop_badges_sync.json`: informe del cruce de pieles.
- `data/inventory.json`: permisos, categorías y metadatos de inventario.
- `data/npcs.json`: respaldo de personajes y ofertas pendientes de integración.
- `tools/sync-shop-badges.py`: extractor de insignias de pieles; vista previa por defecto, `--apply` aplica. Python estándar, sin instalar dependencias.

### Cambios recientes que deben conservarse

- Insignias: `ShopTransactions.syncOwnedBadges()` reconcilia compras e IDs antiguos. La compra persiste `rozetler`. El aviso nativo usa 8,42 (int del jugador + short de insignia). La insignia 412 requiere los siete colores de categoría 21.
- Pieles externas: `PlayerConnection.sendFurPreload()` envía 144,34 con cantidad e IDs codificados. Prioriza equipada/poseídas, excluye las integradas hasta 217 y no repite IDs en la misma conexión. Se comprobó el receptor en la SWF.
- Última desconexión: paquete 4,3 leía formato antiguo. Ahora usa int de objeto + short de tipo + 18 bytes de atributos; eliminación es int + short -1. Antes eran short + short + 14 bytes. `VerifyObjectSync` prueba 13 objetos en el paquete de 319 bytes, eliminaciones y truncamiento.
- Se retiró el paquete obsoleto 99,4 del login; no se ocultaron sus advertencias mediante filtros del log.
- No cambiar el host de langues ni sustituir la SWF parcheada por una antigua.

### Pruebas útiles

`VerifyShop948`, `VerifyShopBadges`, `VerifyInventory`, `VerifyObjectSync`, `VerifyVillage`, `VerifyTengri`, en `src/test/java/protocol948/`.

La última revisión de este documento no ha cambiado Java ni reiniciado el servidor. Las pruebas anteriores comprueban estructura y lógica; no equivalen a comprobar visualmente todos los assets ni todos los efectos dentro del juego.

## Siguiente trabajo recomendado

1. Auditar las ramas de uso del inventario y cruzar TODOS los `canUse=true` con un efecto implementado o un efecto nativo confirmado.
2. Completar títulos/estrellas de tienda tras compra normal y de chamán.
3. Integrar ofertas de Village con validación de precio, moneda, cantidad y recompensa; comprobar su protocolo en la SWF.
4. Ampliar el informe de sincronización a ropa, chamán y emojis; obtener revisión/fecha de cada página.
5. Decidir qué diferencias económicas de Miceforce se conservan antes de tocar monedas, precios, límites o recompensas.
