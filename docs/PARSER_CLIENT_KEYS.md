# Parser limitado a las 14 claves del cliente

Archivo: `tools/parse-client-keys.py`. Usa solamente Python estándar y herramientas RABCDAsm ya instaladas. No importa el servidor de Osuna, no llama a su API y no ejecuta ni modifica la SWF.

Ejemplo desde la raíz de la source:

```powershell
python tools/parse-client-keys.py --swf web/Transformice-948-local.swf --rabs "C:/Users/Administrator/Desktop/Transformice 1.900 by Zabrow/tools/rabs" --output build/key-audit/client-keys-current-swf.json
```

También acepta un desensamblado existente con `--asm build/client-local-assets/assets-0` en lugar de `--swf` y `--rabs`. En ese caso no puede verificar la relación entre ese desensamblado y una SWF; el hash queda vacío.

## Resultado comprobado

La SWF local actual produce las 14 claves con coincidencia única. El JSON limpio para el cliente está en `build/key-audit/keys.json`; el informe con evidencia y hash está en `build/key-audit/client-keys-current-swf.json`.

Los patrones se portaron de `tfmparser/move.py`, `player.py`, `chatclass.py` y `bypasscode.py` de Osuna. Se añadieron comprobaciones de la cadena raíz → instancia → ratón → utilidad física de salto y se limitan las búsquedas de movimiento a la clase del ratón identificada por esa cadena.

Para `interface_class_name` e `interface_instance` se confirma la misma clase raíz usada por el salto: tiene una propiedad pública estática tipada como ella misma y su constructor le asigna `this`. Esa instancia contiene la propiedad del ratón usada por el cliente.

Para `anti_cheat_class_name` y `anti_cheat_code` se porta la búsqueda `new_check` de `frameloop.py` y se verifica su comportamiento: propiedad estática `int`, condición booleana inicial, comparación de diferencia de tiempo mediante un wrapper de `getTimer`, actualización de la misma propiedad y envío de `msgAntitriche`. Se comprueban los destinos de las ramas: cero evita el envío de esa comprobación. No se confunde con `check_pos` de `checker.py`, que es un Boolean distinto. Esto identifica esa comprobación específica, no todos los controles del cliente.

La salida conserva exactamente las 14 entradas dentro de `keys`, con `null` si una futura SWF no cumple alguna regla o tiene candidatos ambiguos. Incluye evidencia y hash SHA-256 si se analizó una SWF directamente. Devuelve código 0 si están las 14, y código 2 mientras falte alguna: una salida incompleta no debe reemplazar las claves del cliente.

## Verificación

```powershell
python tools/tests/test_client_keys.py --asm build/client-local-assets/assets-0
```

Comprobado sobre la SWF actual, inversión del orden de métodos, renombrado sistemático de todos los identificadores ofuscados, rechazo de una segunda coincidencia de timestamp, rechazo de un guard sin destinos de rama válidos y rechazo de una instancia global sin inicialización en el constructor. No se ha verificado el comportamiento del cliente con estas claves en ejecución ni se garantiza compatibilidad automática con futuras estructuras de bytecode.
