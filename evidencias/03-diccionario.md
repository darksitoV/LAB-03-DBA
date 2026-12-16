# Evidencia 03: Diccionario de datos operativo dentro de PostgreSQL

Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Actividad: Actividad 3 (Diccionario de datos operativo dentro del motor)
Archivos generados: sql/02-comentarios-diccionario.sql y evidencias/diccionario-clientes.csv

## Consulta ejecutada en el motor

Después de aplicar `COMMENT ON TABLE` y `COMMENT ON COLUMN` sobre `clientes` y sus 10 columnas vigentes en ese paso (la columna `canal_alta` se agregó y comentó después en la Actividad 7 con el folio CAM-2026-014), la consulta al diccionario devolvió:

```text
 pos |    columna    |       tipo        | longitud | acepta_nulos |          valor_por_defecto           |                                            descripcion
-----+---------------+-------------------+----------+--------------+--------------------------------------+----------------------------------------------------------------------------------------------------
   1 | id            | bigint            |          | NO           | nextval('clientes_id_seq'::regclass) | Identificador interno del cliente. Generado por el sistema.
   2 | nombre        | character varying |      120 | NO           |                                      | Nombre completo. Dato personal identificador directo.
   3 | correo        | character varying |      150 | NO           |                                      | Correo de contacto. Dato personal. Uso: notificaciones al cliente.
   4 | telefono      | character varying |       20 | YES          |                                      | Teléfono de contacto del cliente. Dato personal directo. Uso: soporte y seguimiento logístico.
   5 | rfc           | character varying |       13 | YES          |                                      | RFC del cliente. Dato personal. Uso: facturación. Cambios auditados en auditoria.cambios_clientes.
   6 | edad          | integer           |          | YES          |                                      | Edad en años cumplidos. Dato personal. Uso: analítica agregada.
   7 | ciudad        | character varying |       80 | YES          |                                      | Ciudad de residencia del cliente. Uso: logística de envíos y métricas por región.
   8 | codigo_postal | character varying |       10 | YES          |                                      | Código postal del cliente. Uso: validación fiscal CFDI y enrutamiento de envíos.
   9 | fecha_alta    | date              |          | YES          | CURRENT_DATE                         | Fecha de registro del cliente en el sistema. Metadato operativo generado automáticamente.
  10 | segmento      | character varying |       20 | YES          |                                      | Clasificación comercial asignada al cliente para segmentación operativa.
(10 rows)
```

Al revisar `dba.bitacora` y el archivo exportado evidencias/E5-bitacora-postgresql.log se comprobó que las 11 sentencias `COMMENT` quedaron registradas entre las líneas 287 y 297 (por ejemplo en la línea 287 aparece `statement: COMMENT ON TABLE clientes IS ...`).

## Atributos de gobierno fuera del motor

| Columna | Clasificación (Unidad II) | Finalidad | Control aplicado | Cambios auditados | Regla de calidad |
| :--- | :--- | :--- | :--- | :--- | :--- |
| id | Identificador técnico (vinculado a titular) | Llave primaria interna | PRIMARY KEY y secuencia | Sí, LAB-01 Parte B | No nulo, único |
| nombre | Dato personal directo | Identificación contractual | NOT NULL y permisos por rol | Sí, LAB-01 Parte B | Cadena no vacía |
| correo | Dato personal directo | Notificaciones y soporte | NOT NULL y acceso restringido | Sí, LAB-01 Parte B | Formato válido y único en minúsculas |
| telefono | Dato personal directo | Soporte y entregas | SELECT en soporte, UPDATE en app | Sí, LAB-01 Parte B | 10 dígitos numéricos |
| rfc | Dato personal fiscal sensible | Facturación CFDI | Protección pgcrypto (U2) y acceso limitado | Sí, LAB-01 Parte B | Formato SAT de 12 o 13 posiciones |
| edad | Dato personal indirecto | Validación y analítica | Vistas agregadas sin PII (U2) | Sí, LAB-01 Parte B | Entre 18 y 120 años |
| ciudad | Dato personal geográfico | Logística y métricas por región | Consultas agregadas | Sí, LAB-01 Parte B | Ciudad válida |
| codigo_postal | Dato personal de ubicación | Validación CFDI y envíos | Control de acceso por rol | Sí, LAB-01 Parte B | 5 dígitos en México |
| fecha_alta | Metadato operativo | Fecha de registro | DEFAULT CURRENT_DATE | Sí, LAB-01 Parte B | Fecha válida no futura |
| segmento | Dato operativo comercial | Segmentación de cartera | Solo roles autorizados | Sí, LAB-01 Parte B | Catálogo comercial definido |
| canal_alta | Metadato operativo (folio CAM-2026-014) | Origen de captura del cliente | Cambio aprobado CAM-2026-014 | Sí, LAB-01 Parte B | Catálogo de canales válidos |

## Respuestas

1. ¿Qué ventaja tiene guardar el significado en `COMMENT` en lugar de solo en un documento aparte?
La descripción vive pegada al objeto dentro de `pg_description`, así que cualquier consulta o herramienta que revise el esquema ve el texto actualizado y es menos probable que el diccionario quede desfasado contra la tabla real.

2. ¿Quedaron registrados los `COMMENT` en la bitácora? ¿Con qué nivel de `log_statement`?
Sí, los 11 comandos quedaron en las líneas 287 a 297 de evidencias/E5-bitacora-postgresql.log. Aparecieron con `log_statement = 'mod'`, aunque también se registrarían con `'ddl'` porque PostgreSQL trata `COMMENT` como sentencia DDL.

3. ¿Qué información del diccionario debe mantenerse fuera del motor? ¿Por qué?
La clasificación jurídica, los fundamentos fiscales de retención, métodos de cifrado, manejo de llaves y los flujos de aprobación. No se ocupan para operar la tabla y dejarlos dentro del catálogo le daría pistas innecesarias a cualquiera que tenga acceso de lectura al esquema.
