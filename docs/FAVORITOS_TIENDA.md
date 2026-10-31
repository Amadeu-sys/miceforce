# Favoritos de tienda

Corregido el 25 de octubre de 2026. La SWF enviaba `149,27` (int ID completo, boolean favorito), pero faltaba el receptor. Además, `sendShopList` enviaba `false` para todos los objetos poseídos, por lo que se perdía la selección al recargar el catálogo.

El receptor guarda inmediatamente `market.<clave del objeto>.kullan` en MongoDB. Se reutiliza el campo existente de `MarketEsya`; no se requiere migración ni una colección nueva. Solo se aceptan objetos poseídos y la memoria se modifica después de confirmar la escritura. Marcar y desmarcar son operaciones idempotentes. El paquete 8,20 devuelve el valor guardado en el boolean nativo de cada objeto poseído.

Se verificó el formato con el emisor de la SWF actual (identificador extendido 38171) y con Hypeforce. No se modifica la SWF ni se vuelve a enviar toda la tienda al pulsar la estrella, porque el cliente aplica ese cambio localmente.

`VerifyShopFavorites` prueba el receptor real, una escritura de cuenta simulada, la recarga mediante el códec BSON de `MarketEsya`, el boolean enviado al cliente, quitar favoritos, IDs no poseídos y fallos de escritura. Los favoritos marcados antes de esta corrección no se pueden recuperar: el servidor no los había guardado.
