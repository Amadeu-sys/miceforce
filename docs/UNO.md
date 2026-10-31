# UNO

Importado de `C:/Users/Administrator/Desktop/hypeforce-master/minigames/uno.lua`.
El código Lua se conserva íntegro, incluida su configuración y créditos originales.
Versión declarada: `v1.0.14 [17/10/26]`.
El XML incluido en `MAP[1]` se extrajo sin cambios a `data/uno/map.xml`;
tiene diez posiciones `Chair`. No se verificó que coincida con el mapa
actual del módulo en los servidores oficiales.

Sala: `/sala #uno`. Registro MongoDB: `oyun.minioyun`, módulo `uno`,
propietario del registro `Idekas`, ruta activa `minigames/uno.lua`.
El propietario interno del Lua conserva su configuración original.
El único archivo activo es `minigames/uno.lua`. `tools/local/registrar-uno.py` actualiza el registro sin crear copias ni guardar código en MongoDB.

Corrección de API: `GetLib.java` mantiene las propiedades nativas de
`tfm.get.room` accesibles y actualizadas cuando el módulo reemplaza su
metatabla. Los campos personalizados y su `__index` siguen funcionando.

Validación: `VerifyUno.java` ejecuta el Lua con los bindings reales y dos
clientes simulados, datos iniciales vacíos, mapa XML incluido, 16 ciclos y
apertura del menú; comprueba la emisión de paquetes y ausencia de error.
También verifica propiedades nativas después de reemplazar la metatabla.
La prueba inicia sin mapa, como una sala recién creada: `currentMap` es 0
y `xmlMapInfo` es nil hasta disponer de XML. Esto evita una excepción Java
al consultar metadatos durante `eventNewPlayer` inicial.
Pasaron las regresiones de API, Parkour, Powers y Deathmatch.
La partida completa, imágenes remotas y clics requieren prueba en Flash.
