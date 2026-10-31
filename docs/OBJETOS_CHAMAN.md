# Objetos y habilidades de chaman, cliente 1.948

La invocacion entrante `5,20` lleva contador y tokens sin cifrar, un contador ushort
de bloques y palabras XXTEA de 32 bits. Usa las claves de **invocation**, distintas
de las que se obtienen durante identification. Las cuatro claves estan integradas
en `Packet.java` y se comprobaron con tres solicitudes reales de sesiones distintas.
Al actualizar la SWF hay que verificar estas claves de nuevo.

El cuerpo descifrado contiene un byte de ronda, siete enteros codificados (id,
tipo, x, y, angulo, vx, vy), un booleano, un byte de indicador y un entero de skin.
El relleno final ocupa entre cero y tres bytes nulos. Se conservan los controles
de ronda, chaman vivo y habilidades disponibles.

Los resortes (objeto 42, habilidad 13) y aceleradores (43, habilidad 10) se envian
con `5,14`: cinco enteros codificados x, y, tipo, angulo y dato adicional, seguidos
de un booleano. El relay `5,20` y los objetos de Lua usan el formato moderno con
id int32, enteros codificados, angulo/velocidad en centesimas y colores int32.

`src/test/java/protocol948/VerifyShamanObjects.java` comprueba los tres paquetes
reales, el despacho completo de un resorte real, aceleradores, relay, permisos,
rondas antiguas y serializacion de objetos del servidor/Lua.

El diagnostico temporal de claves se retiro de la SWF. No se necesita una SWF
especial para esta correccion ni archivos auxiliares para descifrar invocaciones.
