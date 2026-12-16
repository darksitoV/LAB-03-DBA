# Evidencia 01: Calidad de datos desde la operación

Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Actividad: Actividad 1 (Calidad de datos desde la operación)
Script: sql/01-verificaciones-calidad.sql

## Simulación y consultas de verificación

Se insertaron los dos registros con errores en `public.clientes` y se dejaron en la tabla para conservar el rastro de la prueba. PostgreSQL les asignó los identificadores 35 (Ana Lopez) y 36 (Jorge Díaz).

1. Posibles duplicados por correo:
```text
   correo_normalizado   | registros |  ids
------------------------+-----------+-------
 ana.lopez@example.test |         2 | 1, 35
(1 row)
```

2. RFC con formato no válido o ausente:
```text
 id |   nombre   |     rfc
----+------------+--------------
 35 | Ana Lopez  | LOAA850315AB
 36 | Jorge Díaz |
(2 rows)
```

3. Correo con formato no válido:
```text
 id |   nombre   |   correo
----+------------+------------
 36 | Jorge Díaz | sin-correo
(1 row)
```

4. Edad fuera de rango:
```text
 id |   nombre   | edad
----+------------+------
 36 | Jorge Díaz |   -3
(1 row)
```

5. Completitud:
```text
 total | sin_telefono | sin_rfc
-------+--------------+---------
     7 |            0 |       1
(1 row)
```

Al revisar las filas directamente también se notó que el id 36 (Jorge Díaz) trae telefono = '667' (3 dígitos) y codigo_postal = '8000' (4 dígitos), valores truncados que no saltaron en las cinco consultas anteriores.

## Registro de hallazgos

| # | Hallazgo | Registros | Regla de calidad | Quién decide la corrección | Acción propuesta |
| :--- | :--- | :--- | :--- | :--- | :--- |
| C1 | Posible cliente duplicado | 1, 35 | Correo normalizado único (`lower(correo)`) | Gerencia Comercial (validando con el cliente) | Confirmar si son la misma persona, fusionar o dar baja y agregar índice único funcional |
| C2 | RFC incompleto de 12 caracteres | 35 | RFC válido de 12 o 13 caracteres con homoclave | Gerencia Comercial y Finanzas | Pedir constancia fiscal y corregir mediante la aplicación |
| C3 | RFC vacío y correo inválido (sin-correo) | 36 | Correo válido y RFC si factura | Gerencia Comercial | Contactar al cliente para capturar correo real y confirmar si requiere factura |
| C4 | Edad negativa (-3) | 36 | Edad entre 18 y 120 años | Gerencia Comercial | Corregir edad con identificación y poner restricción `CHECK` |
| C5 | Teléfono (667) y código postal (8000) incompletos | 36 | Teléfono de 10 dígitos y código postal de 5 dígitos | Gerencia Comercial | Validar domicilio y teléfono y añadir reglas en formulario y `CHECK` |

## Respuestas

1. ¿Por qué el DBA no debe corregir por su cuenta el RFC del registro 35?
Porque el DBA es custodio técnico y no el propietario del dato. No puede adivinar cuál es la homoclave real de Ana Lopez ni asegurar si los registros 1 y 35 pertenecen a la misma persona; esa validación le toca a Gerencia Comercial o Finanzas.

2. ¿Qué restricción (`CHECK`, `UNIQUE`) habría evitado cada hallazgo? ¿Quién debería aprobar agregarla?
Un índice único `CREATE UNIQUE INDEX` sobre `lower(correo)` habría evitado el duplicado; restricciones `CHECK` con expresiones regulares en `rfc`, `correo`, `telefono` y `codigo_postal` habrían rechazado los formatos malos; y `CHECK (edad BETWEEN 18 AND 120)` habría detenido el -3. Debe aprobarlas Gerencia Comercial junto con desarrollo, ya que endurecer reglas directo en la tabla puede romper inserciones de la aplicación si quedan datos viejos sin limpiar.

3. Si el DBA corrige un dato, ¿qué mecanismo del LAB-01 (Parte B) dejará evidencia del cambio?
El disparador `trg_auditoria_clientes` sobre `auditoria.cambios_clientes`, que registra `momento`, `usuario_sesion`, `aplicacion`, `operacion`, `valores_antes` y `valores_despues`.
