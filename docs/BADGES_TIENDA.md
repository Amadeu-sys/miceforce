# Insignias de tienda

Las relaciones articulo/insignia se guardan en `shop/catalog/json/shop_badges.json`.
La fuente contrastada es https://transformice.fandom.com/wiki/Shop/Fur mediante su API de MediaWiki:
https://transformice.fandom.com/api.php?action=parse&page=Shop/Fur&prop=text&format=json

Consulta del 21 de octubre de 2026: 337 relaciones documentadas, 333 para pieles del catalogo local.
Se corrigieron la piel 2 (insignia 4), 378 (542) y 379 (543), y la clave duplicada que ocultaba la insignia de la piel 2.
Los articulos sin relacion documentada se enumeran en `shop/catalog/json/shop_badges_sync.json`.
No se inventan insignias para esos articulos ni se incorporan pieles ajenas al catalogo.

## Actualizar

Con Python existente, desde la raiz de la source:

```
python tools/sync-shop-badges.py
python tools/sync-shop-badges.py --apply
```

El primer comando muestra la propuesta. El segundo actualiza el JSON y el informe; reiniciar el servidor despues.
No requiere paquetes externos. Una respuesta incompleta o una relacion contradictoria aborta sin modificar el catalogo.
La sincronizacion se ejecuta a demanda; no hay consultas de red durante compras o inicio del servidor.

## Desbloqueo

Una compra valida incorpora la insignia, la guarda junto al articulo y la moneda, y envia la notificacion nativa.
Al iniciar sesion se reconcilian los articulos ya poseidos, incluidos identificadores antiguos, sin quitar otras insignias.
La insignia 412 requiere poseer los siete colores de la categoria 21; comprar uno solo no la concede.
Estas reglas no conceden insignias de eventos por tener una imagen descargada.
