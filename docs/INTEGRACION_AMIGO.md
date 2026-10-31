# Integración de cambios del amigo

Integración realizada sobre la source actual, sin sustituir los archivos completos Room/PlayerConnection/Kullanici ni usar el JAR o la SWF antiguos del paquete.
Se verificaron los SHA-256 del manifiesto antes de integrar.

## Cambios

- `src/main/java/main/mfserver/main/Room.java`: la corona EXISTENTE usa la imagen local del paquete y posición (-45,-85), conservando selección, permisos, opción de ocultarla y SoloTest. Sin clase CrownImage948 adicional.
- `src/main/java/main/mfserver/main/CommandsHelp.java`: catálogo de 181 entradas, filtros, descripciones y paginación.
- `src/main/java/main/mfserver/main/HeadEmoticons.java`: nueva funcionalidad de emoticono persistente, integrada con entrada, muerte, reaparición, cambio de sala y nueva ronda.
- `src/main/java/main/mfserver/komutlar/emoticon.java`: selección por número; `/emoticon lista`, `/emoticon 1` y `/emoticon 0`.
- `src/main/java/main/veritabani/Kullanici.java`: campo `equippedHeadEmoji`, predeterminado 0 para cuentas antiguas.
- `src/main/java/main/mfserver/net/PlayerConnection.java`: persistencia y eliminación del mensaje de depuración XP, conservando el paquete de nivel y el cálculo de experiencia.
- `data/commands.json`, `data/commands.tsv`, `data/emoticons.json`: catálogos dentro del proyecto. El selector persistente del paquete tiene 53 opciones; no limita los 68 emojis ni los 9 banners de la tienda actual.
- `web/images/local/`: PNG de corona y 53 emoticonos, copiados del paquete.
- `web/Transformice-948-local.swf`: se combinaron dos cargadores de imágenes con el cliente actual; se conservó el menú nativo de ajustes y el resto de modificaciones actuales.

## Correcciones al paquete recibido

El paquete para quitar imágenes era 29,20 (que corresponde a otro tipo de mensaje). Se corrigió a 29,18.
Se eliminó la condición que exigía exactamente 53 entradas en la tienda, porque el catálogo actual ya tiene 68.
Se usaron nombres de funcionalidad sin sufijos de versión: HeadEmoticons, commands.json y emoticons.json.
La corona se adaptó en el método ya existente, sin duplicar su implementación.
No se aplicaron cambios a cuentas, identidad, contraseñas o rangos.

## Cliente

`tools/update-client-local-assets.py` aplica el cambio selectivo de imágenes al cliente actual.
Si se vuelve a generar el menú con `tools/local/update-native-settings.py`, ejecutar después `tools/update-client-local-assets.py` para mantener estos cargadores.
El script es idempotente y solo redirige el nombre de la corona local y el prefijo mf-emoticon-.
Los hosts de langues y los demás recursos siguen intactos.

## Validación

Compilación desde src con Java 8. Pruebas: VerifyFriendIntegration, VerifyCommands, VerifyQuietXp, VerifyTengri, VerifyShop948, VerifyInventory y VerifyObjectSync.
Se comprobó persistencia BSON sin modificar cuentas reales y se validó la estructura de imagen y eliminación.
Estas pruebas no sustituyen la comprobación visual dentro del juego.

Respaldo previo: `respaldos/integracion-amigo-20261021/`.
