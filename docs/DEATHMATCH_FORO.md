# Deathmatch/Contest: versión del foro

Fuente: https://atelier801.com/topic?f=6&t=875875, respuesta #4 de Makinit. La respuesta identifica su código como el módulo contest, compartido como base de deathmatch. No se presenta como una copia verificada del Deathmatch oficial actual.

Extraído el 24/10/2026 del bloque pre de la publicación. Original de 655 líneas sin modificar en tools/lua/upstream/deathmatch/contest-original.lua. Copia configurada en tools/lua/upstream/deathmatch/deathmatch.lua.

Cambios de configuración únicamente: admins={Idekas=true}, slot de archivo settings.file=9 y sustitución de IDs de mapas remotos no presentes en esta base por los 16 mapas locales perm=3 que también se prepararon para powers. No se modificaron los eventos, disparos ni lógica del torneo. Las traducciones conservan referencias al concurso histórico.

Compatibilidad del servidor: se añadió tfm.exec.setUIShamanName como alias del setter existente de ui.setShamanName en ExecLib.java. No se cambia el Lua para sustituir esa llamada antigua.

Registro existente actualizado en oyun.minioyun: moduleName=deathmatch, path=minigames/deathmatch.lua, owner=Idekas. Solo se carga minigames/deathmatch.lua. Las tres versiones anteriores y el registro anterior se respaldaron en build/deathmatch-forum/previous; no se borraron datos de jugadores.

Prueba: /sala #deathmatch con dos cuentas. Esperar la cuenta atrás de unos seis segundos. Espacio o flecha abajo dispara un cañón, con 1500 ms de recarga. Empieza en modo entrenamiento. Los comandos y reglas de torneo siguen siendo los del código publicado.

VerifyLuaApi recibe esta ruta como tercer argumento, después de parkour y powers. La prueba ejecuta el código completo, inicializa dos jugadores, procesa datos simulados, inicia ronda, recorre la cuenta atrás y comprueba el packet de objeto tipo 17 para ambos clientes al pulsar espacio. La carga de mapa y SQL se simulan: queda comprobar la partida con clientes reales.
