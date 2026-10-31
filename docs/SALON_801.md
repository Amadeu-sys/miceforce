# Salón 801

XML base importado del valor `Map_801` de
`C:/Users/Administrator/Desktop/hypeforce-master/src/transformice/maps/Maps.java`.
Está integrado en `src/main/java/main/mfserver/util/haritalar/_801.java`,
siguiendo la ubicación de los mapas incluidos en el código. Mide 3200x800.

La sala `801` ahora se clasifica como sala social, igual que Village.
Su selección por defecto carga este mapa y el `newGame('@801')` que usa
Village resuelve el mismo XML sin consultar el mapa personalizado 801.
La base no se modifica y los módulos de otras salas conservan el acceso
al mapa personalizado existente. El paquete `5,2` envía el XML con código
801 y permiso 2, como `Client.sendNewMapCustom` y `Room.getVanillaXml`
de Hypeforce. La primera integración lo convertía a 0/41; se corrigió
para conservar la identidad nativa del salón y su comportamiento.

Se compararon además constructor, selección de mapa, envío de mapa y
entrada de jugador de Hypeforce: ambas salas usan tiempo cero, sin
chamán, sin cambios automáticos de ronda y con reaparición automática.
Solo Village muestra los NPC. El indicador `is801Room` se conserva como
grupo social en este servidor; `isVillage` distingue el destino con NPC.
El temporizador largo del Lua Village antiguo ya no activa una ronda
temporizada en estas salas.

Prueba `VerifySalon801`: clasifica `es-801` y `en-village1`, comprueba
el XML, el cambio solicitado desde Lua, los ajustes sociales y el paquete enviado. No accede
a la base ni requiere clientes reales.
La cámara en movimiento requiere confirmación en Flash.

## Dimensiones y cámara

La revisión del lector XML de la SWF confirmó que un mapa común se limita
a 1600 de ancho (`L938`–`L974` del desensamblado en
`build/lua-api/map-parser.txt`). El salón mide 3200 y su spawn está en
x=1930. El mismo lector reconoce al autor `#Module` para omitir ese
límite. `_801.java` usa ese marcador; así se conservan las dimensiones
completas sin modificar la SWF.

Se conserva el XML importado sin añadir `Ca=""`. Ese atributo recortaba
el exterior del viewport y ocultaba el escenario que el usuario confirmó
que también se ve en TFM. El marcador `#Module` permanece: es el ajuste
que evita el límite de ancho que dejaba fija la cámara.

`7,30` ahora envía tipo de motor 4, igual que Hypeforce para estas salas.
La categoría 16 de la lista de salas no es el tipo de motor del cliente.
`VerifySalon801` comprueba el marcador, la ausencia de recorte y ambos paquetes.
La prueba completa de Village verificó mapa, hilo Lua y nueve NPC.

Los NPC de Village envían emote -1 (sin animación), igual que el emisor
genérico de NPC de la API. El valor 0 activa el baile; la implementación
anterior lo etiquetaba incorrectamente como reposo. La prueba completa
comprueba el valor -1 en los nueve paquetes.
