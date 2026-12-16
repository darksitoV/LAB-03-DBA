# Evidencia 06: Registro de cambios, conciliación y evidencias técnicas

Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Actividades: Actividad 7 (Registro de cambios y conciliación) y Actividad 8 (Evidencias E1 a E6)
Script relacionado: sql/04-registro-cambios.sql

## 1. Registro del cambio autorizado CAM-2026-014 (Actividad 7)

Se creó el esquema privado `gobierno` y la tabla `gobierno.solicitudes_cambio`, se dio de alta el folio aprobado CAM-2026-014 y se ejecutó la adición de la columna `canal_alta` en `clientes` dentro de su ventana aprobada:

```text
    folio     |   aprobado_por    | dentro_de_ventana
--------------+-------------------+-------------------
 CAM-2026-014 | Comité de cambios | t
(1 row)
```

Como PostgreSQL rotó el archivo de bitácora al arrancar de nuevo en esta sesión (`pg_ls_logdir()` mostró postgresql-2026-11-19_053118.log de 36891 bytes y postgresql-2026-12-16_074534.log nuevo), se unieron ambos logs en orden cronológico en evidencias/E5-bitacora-postgresql.log, sustituyendo la contraseña de prueba del LAB-01 por <REDACTED>.

## 2. Conciliación entre bitácora (E5) y solicitudes de cambio

Revisando las sentencias `CREATE`, `ALTER`, `DROP`, `GRANT` y `REVOKE` dentro de evidencias/E5-bitacora-postgresql.log:

| Momento (bitácora UTC) | Usuario | Sentencia (línea en E5) | Folio que lo autoriza | Autorizado | Hallazgo |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 2026-11-19 05:31:29.830 | postgres | REVOKE UPDATE ON clientes FROM soporte_ana; (L37) | Sin folio | No formalizado | Preparación inicial del LAB-01 antes de tener registro de cambios |
| 2026-11-19 05:31:29.832 | postgres | GRANT UPDATE ON clientes TO app_ventas; (L38) | Sin folio | No formalizado | Preparación inicial del LAB-01 sin folio |
| 2026-11-19 05:31:29.833 | postgres | ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20); (L39) | Sin folio | No formalizado | Cambio de esquema en LAB-01 sin folio |
| 2026-11-19 05:31:29.835–840 | postgres | CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>'; y DROP ROLE (L40–L41) | Sin folio | No formalizado | Prueba de LAB-01 que había dejado contraseña en texto claro en el log |
| 2026-11-19 05:33:16.078–17.294 | postgres | Creación de esquema auditoria, tabla cambios_clientes, función y trigger (L147–L191) | Sin folio | No formalizado | Montaje de auditoría en LAB-01 Parte B sin folio |
| 2026-11-19 05:33:22.352 | app_ventas | ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes (L227) | Ninguno | No (bloqueado) | Intento no autorizado rechazado (must be owner of table clientes) |
| 2026-11-19 05:33:22.903–906 | postgres | DISABLE TRIGGER, UPDATE RFC y ENABLE TRIGGER trg_auditoria_clientes (L233–L235) | Ninguno | No | Hallazgo crítico: evasión deliberada de auditoría por el administrador |
| 2026-12-16 07:45:42.272–276 | postgres | CREATE SCHEMA gobierno; y CREATE TABLE gobierno.solicitudes_cambio (L307–L309) | Sin folio | No formalizado | Instalación del control de cambios en LAB-03 antes del primer folio |
| 2026-12-16 07:45:42.335 | postgres | ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20); (L324) | CAM-2026-014 | Sí | Ninguno (ejecutado dentro de ventana aprobada) |

Hueco declarado: la creación del esquema `dba` y la vista `dba.bitacora` en el LAB-01 (Actividad 2) no aparece en la bitácora porque en ese instante `log_statement` seguía en `none`.

## 3. Preguntas de la Actividad 7

1. ¿Qué cambios de la bitácora no tienen folio? Clasifícalos: ¿son de preparación del laboratorio o representan hallazgos?
La mayoría corresponden al montaje de los laboratorios (líneas 37–41, 147–191 y 307–309), que en clase son preparación técnica aunque en produccion contarían como cambios sin control formal. En cambio, la línea 227 (intento de `app_ventas`) y las líneas 233–235 (`postgres` desactivando el trigger, editando el RFC y volviéndolo a encender) sí son hallazgos reales de intento y evasión de auditoría sin autorización.

2. La desactivación del disparador del LAB-01 (Actividad 14), ¿qué tan grave es como hallazgo? ¿Por qué? ¿Qué distingue la línea 227 de la 233 (equivalentes a 163 y 169 de la guía)?
Es de severidad Alta porque al apagar `trg_auditoria_clientes` se pudo cambiar el RFC del cliente 3 sin dejar rastro en `auditoria.cambios_clientes`. La diferencia entre ambas líneas es quién lo intentó y qué pasó: en la 227 `app_ventas` desde 127.0.0.1 fue bloqueado por no ser dueño de la tabla (`ERROR: must be owner`), mientras en la 233 `postgres` desde `[local]` sí tenía permisos de superusuario y concretó la evasión completa.

3. ¿Qué limitación tiene esta conciliación si `log_statement` estuvo en `none` durante algún periodo?
Queda un periodo ciego donde pudieron correrse comandos `CREATE`, `ALTER`, `GRANT` o `REVOKE` sin quedar registrados en el archivo (como ocurrió con `dba.bitacora`). La conciliación solo es confiable desde el momento en que `log_statement` pasa a `'ddl'` o `'mod'` de forma continua.

4. ¿Quién debería realizar la conciliación: el DBA que hizo los cambios u otra persona?
Otra persona distinta, como Auditoría Interna o Seguridad TI. Si el mismo DBA revisa lo que ejecutó no hay independencia ni separación de funciones.

## 4. Preguntas sobre evidencias técnicas E1 a E6 (Actividad 8)

Evidencias generadas en evidencias/: E1-configuracion-registro.txt, E2-privilegios.txt, E3-disparadores.txt, E4-muestra-auditoria.txt, E5-bitacora-postgresql.log, E5-bitacora-postgresql.sha256 y la carpeta E6-mongodb/.

1. Compara E2 con la matriz de roles de la Unidad II. ¿Coinciden? Si no, ¿es un hallazgo?
En E2-privilegios.txt aparecen `app_ventas` (SELECT y UPDATE sobre `public.clientes`) y `soporte_ana` (SELECT sobre `public.clientes`), lo cual coincide con los roles del escenario de la Unidad III. Si respecto a la Unidad II faltara una vista o rol de analítica separado que no se creó en este contenedor, esa diferencia debe documentarse como no aplicada en esta instancia.

2. ¿Por qué E4 muestra solo metadatos y no `valores_antes` ni `valores_despues`?
Porque E4 busca probar que el disparador funciona y registra usuario, aplicación, operación, fecha e `id_cliente`, sin sacar copias de datos personales sensibles (`rfc`, `correo`, `telefono`) en archivos de evidencia de texto plano.

3. ¿Qué evidencia demostraría que E1 estuvo vigente durante todo el periodo revisado y no solo hoy?
Las líneas continuas de cambio de parámetro en evidencias/E5-bitacora-postgresql.log (`parameter "log_statement" changed to "ddl"` y `"mod"` junto con `log_connections` y `log_disconnections` en las líneas 13–17 y 55–58 desde el 2026-11-19), sin ningún registro que los apagara hasta el 2026-12-16, respaldado con los archivos completos de `pg_ls_logdir()` y sus hashes SHA-256.
