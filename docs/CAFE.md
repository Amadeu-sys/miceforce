# Café

Reparación del 21/10/2026 sobre Kafe.java y PlayerConnection.java.

## Protocolo de la SWF actual

- 30,40: dos booleanos (publicación y moderación), luego filas hasta finalizar el paquete.
- 30,41: booleano de existencia; si existe, int de tema y dos booleanos (revisión pendiente habilitada para el moderador y publicación), luego mensajes.
- Mensaje: int ID, int avatar, int antigüedad, UTF autor, UTF texto, booleano de voto, short puntos, UTF moderador y byte de estado.
- 30,42 conserva el permiso de publicación y lo alinea con el mínimo existente de 25000 quesos y la prohibición cafeBan.
- Solicitud 30,47: UN int de mensaje. El servidor resuelve el tema mediante SQL, verifica el rango existente y refresca la ventana.

No se añadieron columnas de historial de moderación: los mensajes normales llevan moderador vacío y estado 0.
Se conserva el borrado explícito existente. Leer un tema ya no elimina automáticamente su contenido por votos negativos.
Los votos propios o repetidos no se ofrecen en el cliente; la validación del servidor comprueba autor y tema.
Los puntos se limitan al rango del short que admite la SWF.

## Base de datos

La base local importada carecía de id en cafe_thread/cafe_post/cafe_vote, de vote en cafe_post y de índices.
Se añadieron campos/índices sin eliminar filas. El índice único (post_id,pid) impide votos repetidos.
Temas y primer mensaje se guardan en una transacción; las respuestas verifican el tema y su comunidad antes de insertarse.

Para otra instalación, con el servidor detenido:

```
python tools/reparar-cafe.py
python tools/reparar-cafe.py --apply
```

El primer comando muestra los cambios; el segundo los aplica. No instala nada ni importa cuentas.
Usa el cliente mysql instalado; admite --mysql, --host, --user y --database.
Para autenticación distinta, configurar el archivo de opciones del cliente mysql del equipo.
Si ya existe una clave primaria incompatible o hay votos duplicados, se detiene para revisión sin borrar datos.
Compilar las fuentes antes de iniciar. Mantener los CMD y las conexiones propias.

## Validación

VerifyCafePackets comprueba los permisos, varios temas/mensajes consecutivos, textos Unicode,
temas inexistentes y alineación completa de los paquetes.
Con --sql-read-only valida las consultas sin escribir.
Con --sql-rollback prueba los métodos reales de creación/respuesta, contadores y rechazo de temas
inexistentes/de otra comunidad, y revierte todo el contenido de prueba.
Se ejecutó esta última opción y se comprobó que la reparación de esquema no propusiera más cambios.
Queda la comprobación visual dentro del cliente.

## Mantener / eliminar del panel de revisión

Ambos botones usan 149,6: int de tema + byte de acción (0 mantener, 1 eliminar).
El ID corresponde al tema, según los callbacks de la SWF; no se confunde con el ID de un mensaje.
Mantener guarda moderated=1 y moderated_by en cafe_thread. El siguiente 30,41 retira los controles de revisión pendiente.
Eliminar retira el tema, sus respuestas y los votos asociados, en una transacción.
Se valida rango >=4, comunidad y acción. Se refrescan el moderador y los espectadores del tema.
tools/reparar-cafe.py añade las dos columnas de revisión de forma aditiva; volver a ejecutarlo al actualizar otra instalación.
VerifyCafePackets comprueba decodificación 149,6, rechazo por permisos/acción inválida,
persistencia de Mantener y borrado de respuestas dentro de la transacción de prueba que después se revierte.
