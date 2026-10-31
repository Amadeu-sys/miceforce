# Partículas Lua y diagnóstico de Powers

El lector de la SWF 1.948 para `29,27`, en el dispatcher desensamblado,
lee un byte de tipo y seis enteros codificados con signo. Divide las
cuatro magnitudes de velocidad/aceleración por 100.
La implementación anterior enviaba shorts y solo escalaba valores entre
-1 y 1; ahora usa los enteros codificados y escala siempre por 100.
Se conservan coordenadas fuera del rango de short y los signos.
Esto también corrige las partículas utilizadas por otros módulos y
las llamadas internas de teletransporte que usan este mismo emisor.

Validación: `VerifyLuaRoundStartup` comprueba coordenadas +/-70000,
velocidades 2.5/-12.75, aceleraciones .3/-.5 y fin exacto del paquete.
`VerifyLuaApi` ejecuta Powers sin modificarlo y comprueba diez partículas
de tipo 9 junto con el objeto de colisión 6000 al pulsar espacio.
Pasaron además Parkour, Deathmatch, UNO y las regresiones generales.
La aparición visual final requiere prueba en Flash.

`Room.getRoundTime2` limita el tiempo transcurrido/restante a cero como
mínimo. Esto evita tiempos negativos, pero no resuelve por sí solo el
diagnóstico `EVT_L`: Powers registra ese aviso cuando termina una ronda
antes de vencer su protección de diez segundos.
La prueba detectó un `setGameTime(0)` inicial desde `parseDataFile`.
Se registra el stack de los finales solicitados durante los primeros
diez segundos, como máximo una vez cada diez segundos por sala Lua,
para verificar el recorrido real. No se reordenaron eventos ni se
eliminó el diagnóstico original del módulo.

Corrección posterior: la adaptación local de `parseDataFile` adelantaba el
índice de mapas y después ejecutaba `setGameTime(0)`, por lo que la ronda
inicial se trataba como una partida y generaba `EVT_L`. Esa inicialización
ahora solicita directamente el primer mapa del pool local; conserva el
comportamiento de actualización para las cargas posteriores de datos.
`VerifyPowersStartup` reproduce ambos órdenes de llegada de archivos/mapa
y verifica que se llega a un mapa configurado sin `EVT_L`.

Visibilidad: el cliente moderno representa la familia Lua 6000–6099 como
la tabla pequeña normal. La API conserva ese cuerpo y usa una sustitución
gráfica nativa (`29,19`, tipo 1) con opacidad cero. Se usa el identificador
`test` que reconoce el cliente; no se agregó un archivo de imagen ni host.
El reemplazo elimina únicamente los hijos gráficos del objeto. Se limpia
al eliminar el objeto y al cambiar de mapa. La tabla visible de tipo 60
no recibe ese reemplazo. Verificación binaria y limpieza en
`VerifyLuaRoundStartup`; falta confirmar la apariencia en Flash.
