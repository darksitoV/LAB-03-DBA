# Evidencia 02: Matriz de responsables de datos

Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Actividad: Actividad 2 (Responsables de los datos)

Tomando como base la matriz de gobierno definida en la Unidad II (laboratorio-3-dba/evidencias/11-gobierno-datos.md), se asignaron las responsabilidades sobre los activos actuales de PostgreSQL y MongoDB en la base comercial.

## Matriz de responsabilidades

| Conjunto de datos | Motor / ubicación | Propietario | Custodio | Quién autoriza accesos | Quién aprueba cambios de esquema | Quién revisa auditoría y bitácoras |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| clientes | PostgreSQL 16 (public.clientes) | Gerencia Comercial / Dirección Comercial | DBA | Gerencia Comercial (con apoyo de Finanzas en RFC) | Comité de cambios y Gerencia Comercial | Auditoría Interna y Seguridad TI |
| auditoria.cambios_clientes | PostgreSQL 16 (esquema auditoria) | Auditoría Interna / Seguridad TI | DBA | Auditoría Interna y Seguridad TI | Comité de cambios (restricción estricta de solo lectura) | Auditoría Interna (independiente del DBA) |
| gobierno.solicitudes_cambio | PostgreSQL 16 (esquema gobierno) | Comité de cambios | DBA | Comité de cambios y Auditoría Interna | Comité de cambios | Auditoría Interna y Gerencia de TI |
| clientes (tienda en línea) | MongoDB 7 (colección clientes) | Gerencia Comercial | DBA | Gerencia Comercial | Comité de cambios y Gerencia Comercial | Auditoría Interna y Seguridad TI |
| system.profile | MongoDB 7 (colección system.profile) | Seguridad TI | DBA | Seguridad TI y Auditoría Interna | DBA bajo cambio aprobado (encendido/apagado) | Auditoría Interna y Seguridad TI |
| auditoria.instantaneas_privilegios | MongoDB 7 (colección auditoria) | Auditoría Interna / Seguridad TI | DBA | Auditoría Interna y Seguridad TI | Comité de cambios | Auditoría Interna |
| Bitácoras exportadas (E5 y E6) | Archivos de log con resumen SHA-256 | Seguridad TI y Auditoría Interna | DBA (resguardo técnico) | Seguridad TI | No aplica modificación (inmutabilidad por hash) | Auditoría Interna (conciliación) |

Nota: En temas fiscales de `rfc` y `codigo_postal` participa Finanzas junto con Gerencia Comercial, mientras que Operaciones consulta datos de ciudad y contacto para logística de envíos y Jurídico define plazos de retención conforme a LFPDPPP.

## Respuestas

1. ¿Por qué el DBA es custodio y no propietario de `clientes`?
Porque el DBA administra el motor, los respaldos, los permisos técnicos y el almacenamiento, pero no decide qué significa un campo comercial ni cuál es el valor real de un cliente. Esa decisión y responsabilidad legal recae en el área de negocio dueña del proceso (Gerencia Comercial).

2. ¿Qué pasa en la operación si un conjunto de datos no tiene propietario asignado?
Nadie autoriza formalmente quién puede consultarlo, qué reglas de calidad deben aplicarse o cuándo se puede depurar. Al final los permisos se otorgan de manera informal, los errores se quedan sin corregir y nadie asume responsabilidad ante una auditoría o incidente.

3. ¿En qué cambia la asignación entre PostgreSQL y MongoDB si ambos guardan información del mismo cliente?
Ambos tienen a Gerencia Comercial como propietario y al DBA como custodio, pero si los datos se actualizan en paralelo pueden quedar dos RFC o correos distintos. Por eso PostgreSQL debe definirse como fuente maestra para facturación y clientes, dejando la colección de MongoDB alineada bajo el mismo propietario.
