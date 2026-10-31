# Revision estatica del SWF 680

## Entrada a sala y mapa

El lector 680 de 5,21 consume boolean, UTF nombre y UTF comunidad. Se agrego el segundo UTF a EnterRoom compilado (cuya firma real es PlayerConnection, String, distinta de la fuente antigua).

El lector de 5,2 consume int mapa, short jugadores, byte ronda, XML comprimido con longitud int, UTF autor, byte permiso, boolean espejo, dos booleanos y un int. Se agregaron los dos booleanos false y el entero 0 para los campos nuevos del mapa normal, conservando el contenido previo. Sus semanticas completas para modos especiales todavia requieren verificar los usos del lector. VerifyRoom680 comprueba consumo completo de ambos paquetes, usando una sala vacia en memoria.

La validacion visual de la sala y las posibles diferencias posteriores de lista de jugadores siguen pendientes. El log previo tambien identifico errores 29,19; 144,1; 1,1 y otros; varios pueden depender de la sala sin inicializar y deben reevaluarse tras estas correcciones.

## Login: primera correccion

Protocol680 valida el cuerpo de 26,8: cuatro UTF, entero de autenticacion, short, byte y UTF final. La prueba debe ser CHALLENGE XOR AUTH_MASK; se rechaza una prueba incorrecta mediante 26,12 y se conserva la comprobacion de contrasena original. No se registran credenciales. El registro de clientes que usan otro cifrado aun requiere analisis separado.

El paquete login_1 (26,2) conserva los datos y permisos originales y agrega unsigned short 255, unsigned short 1 y el par UTF es/es que espera el lector 680. Se corrigieron las consultas del historial del metodo Login para usar game.`log.login`, que es el nombre de la tabla importada, en lugar de buscar una base log inexistente. VerifyLogin680 verifica pruebas de autenticacion correcta/incorrecta y consumo completo de la respuesta con datos sinteticos. El acceso real de una cuenta y los paquetes posteriores de sala siguen pendientes de validar con el cliente.

El host original de idiomas del SWF fue restaurado por instruccion del usuario. El diccionario convertido local anterior ya no se usa por el SWF activo.

## Migracion inicial activada

Comparacion con Transformice 1.900 by Zabrow: modules/Packets.py:1450 envia 176,5 con idioma, nombre, false, true, Verdana. Se corrigio la fuente a Verdana. Su Language_List agrega un UTF seleccionado despues del contador; el lector 680 inspeccionado espera directamente las ternas tras el contador, por lo que ese campo adicional no se copio.

La falta de traducciones tenia otra causa independiente: web/languess/tfz_es contiene 2569 registros separados por U+00A4, pero el constructor del diccionario del SWF 680 separa por LF-guion-LF. convert-language680.py conserva las claves y valores, convierte solo el separador y vuelve a comprimir con zlib. El resultado esta en D:/Miceforce/protocol680/langues/tfm-es y se sirve para /languess/tfz_es?client=680. Se verificaron igualdad de diccionarios y traducciones de Jugar/Contrasena por HTTP. Los archivos del servidor de referencia no se modificaron.

El cliente solicita idioma mediante 176,1 (UTF del idioma). Ahora se responde 176,5: UTF idioma, UTF identificador de comunidad, boolean, boolean, UTF de datos opcionales. Se comprobaron el lector inline_method#4 del registro de 176 y la descarga HTTP 200 de languess/tfz_es?client=680 tras recibir la respuesta. Se agrego 176,2 -> 176,6 (unsigned short cantidad y tres UTF por entrada) con una entrada para espanol; el selector completo de comunidades no se ha migrado. La URL local fija de idioma es temporal y solo ofrece espanol.

El arranque carga D:/Miceforce/protocol680/classes antes de los parches anteriores. ABRIR_CLIENTE.cmd abre D:/Miceforce/protocol680/Transformice-680-local.swf a traves del servidor HTTP. El SWF original y el cliente anterior se conservan; hay respaldo en D:/Miceforce/backups/before680.

El SWF real confirmo version=680, clave en el segundo de los cuatro UTF iniciales y consumo completo del saludo. Se corrigio el encuadre a longitud variable de 7 bits (el contador de cliente no se incluye en la longitud). Tras recibir 26,3, el cliente real avanzo enviando 176,1; 28,17; 28,4. Esto verifica el avance mas alla de la negociacion de version, no un login completo.

El log D:/Miceforce/logs/protocol680.log contiene direccion, identificadores y longitud, sin payloads ni credenciales. La lista packetKeys esta documentada en data/protocol680.json y todavia no se ha integrado al descifrado del login. Faltan recursos nuevos como x_items_chaman.swf, x_macarons.swf y fourrures/f222.swf.

Se analizo Transformice.swf mediante abcexport y RABCDAsm ya instalados. La copia, ABC y desensamblado estan en D:/Miceforce/analysis/version680. No se reemplazo el cliente ni se modifico el servidor durante esta revision.

## Hallazgo principal: authkey

El valor 619588192 es la mascara XOR calculada por el cliente para el entero de autenticacion enviado en el login. No es directamente el desafio que debe enviar el servidor.

La clase %03%01%02%06%04%07%04%02%03%08%05.class.asasm lee la respuesta con esta secuencia: readInt, readUTF, readUTF, readInt, readBoolean. El segundo entero se almacena en el campo de autenticacion del cliente.

El metodo situado en %07%05%02%08%05%02%06%02%07%01%02.class.asasm:12727 transforma ese campo mediante XOR. Los valores de sus getters constantes dan:

```text
mask = 10794460 ^ (1 << 29) ^ (1 << 26) ^ (1 << 28)
     ^ (1 << 22) ^ (1 << 28) ^ (1 << 1) ^ 696254
mask = 619588192
loginAuth = serverChallenge ^ mask
```

La clase %05%03%08%05%06%05%06%05%06%05.class.asasm llama ese metodo y escribe el resultado como writeInt en el paquete de login, cuyos identificadores constantes son 26 y 8. Antes escribe cuatro UTF; despues escribe short, byte y UTF. Los significados de todos los argumentos no se han etiquetado todavia.

## Incompatibilidades observadas

El correct_version compilado de Miceforce envia int(0), byte(incID+1), UTF(idioma), UTF(idioma), int(1263098933). El nuevo lector observado espera int, UTF, UTF, int, boolean: no consume ese byte entre el primer entero y el primer UTF y si consume un boolean final. Por tanto, sustituir solamente 1263098933 por 619588192 no arregla la respuesta y confunde desafio con mascara.

El constructor del saludo nuevo (%06%06%07%03%07%02%06%07%03%03.class.asasm) escribe short, cuatro UTF, int, tres UTF, dos int y un UTF. El parser actual del servidor lee short, tres UTF, int, short y dos UTF. Ambos deben cotejarse antes de probar login.

La clave yYaTjCUJQaJ aparece directamente en el SWF y se pasa al constructor del saludo. Falta seguir el cifrado completo, los destinos de socket y confirmar el flujo con trazas reales. loginKeys vacio no demuestra ausencia de cifrado.

Estas son conclusiones de analisis estatico, sin prueba de conexion del SWF nuevo. Se deben instrumentar envio/recepcion y consumo de bytes antes de migrar.
