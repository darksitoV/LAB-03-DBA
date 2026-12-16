# Expediente de Auditoría Interna y Gobierno de Datos (LAB-03)

## 1. Portada y alcance

Institución / escenario: Comercializadora Norte (base de datos comercial)
Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Unidad: Unidad III - Auditoría, trazabilidad y gobierno práctico de datos
Periodo revisado: 2026-11-19 05:31:18 UTC a 2026-12-16 07:45:45 UTC

Motores y contenedores revisados en Podman:
* PostgreSQL 16.15 (contenedor `dba-u3-pg`, base `comercial`), con bitácoras activas del LAB-01, disparador de auditoría en `public.clientes` y esquema `gobierno` agregado en este laboratorio.
* MongoDB 7.0.43 Community Edition (contenedor `dba-u3-mongo`, base `comercial`, autenticación activada con `--auth`), con evidencias del LAB-02 conservadas en evidencias/E6-mongodb/.

## 2. Resumen de políticas y responsables

Se redactaron seis políticas operativas en politicas/ alineadas a los responsables de evidencias/02-responsables.md:

| Política | Archivo | Propietario / quien autoriza | Custodio ejecutor | Estado práctico |
| :--- | :--- | :--- | :--- | :--- |
| POL-01 Acceso | politicas/POL-01-acceso.md | Propietario del dato / Gerencia de TI | DBA | Aplicada con roles y pg_hba.conf; sin aviso automático de bajas |
| POL-02 Respaldo | politicas/POL-02-respaldo.md | Propietario del dato / Gerencia de TI | DBA | Exportación de bitácoras con hash; copias completas pendientes de Unidad V |
| POL-03 Retención | politicas/POL-03-retencion.md | Jurídico y propietario del dato | DBA | Criterio definido; plazo fiscal definitivo por confirmar con Jurídico |
| POL-04 Restauración | politicas/POL-04-restauracion.md | Gerencia Comercial / Finanzas | DBA | Trazabilidad por trigger verificada; procedimiento completo pasa a Unidad V |
| POL-05 Datos sensibles | politicas/POL-05-datos-sensibles.md | Gerencia Comercial / Jurídico | DBA | Roles separados y logs sanitizados; sin auditoría de lecturas SELECT |
| POL-06 Cambios | politicas/POL-06-cambios-produccion.md | Comité de cambios | DBA (concilia Auditoría) | Tabla de folios activa (CAM-2026-014); cambios viejos quedaron sin folio |

Responsabilidades principales por conjunto de datos:
* `public.clientes` y colección `clientes` (MongoDB): Propietario Gerencia Comercial (con apoyo de Finanzas en `rfc` y `codigo_postal`); Custodio DBA; auditoría revisada por Auditoría Interna y Seguridad TI.
* `auditoria.cambios_clientes` y `auditoria.instantaneas_privilegios`: Propietario Auditoría Interna / Seguridad TI; Custodio DBA.
* `gobierno.solicitudes_cambio`: Propietario Comité de cambios; Custodio DBA.
* `system.profile` y bitácoras exportadas: Propietario Seguridad TI; Custodio DBA.

## 3. Interpretación de la bitácora

De la revisión de evidencias/E5-bitacora-postgresql.log (343 líneas totales concatenando postgresql-2026-11-19_053118.log y postgresql-2026-12-16_074534.log) y evidencias/E6-mongodb/bitacora-mongod.log destacan cuatro eventos:

1. Intentos fallidos de autenticación en PostgreSQL (E5 líneas 21-27, 2026-11-19 05:31:26.559 y 05:31:27.124 UTC): conexión desde 127.0.0.1 puerto 50044 con `app_ventas` y luego con `usuario_inexistente` bajo regla scram-sha-256 (pg_hba.conf línea 119). Demuestra que la bitácora sí identifica usuario, IP origen y motivo de rechazo.
2. Cambio operativo atribuible de RFC (E5 líneas 198-202, 2026-11-19 05:33:19.450 UTC, PID 121): `app_ventas` desde 127.0.0.1 puerto 58886 con aplicación `app-ventas-web` ejecutó `UPDATE clientes SET rfc = 'GAMA780912ZZZ' WHERE id = 3`. Quedó emparejado con `id_evento = 1` en `auditoria.cambios_clientes` (E4), conservando el valor previo `GAMA780912XYZ`.
3. Intento y evasión del disparador de auditoría (E5 líneas 227-235, 2026-11-19 05:33:22 UTC): a las 05:33:22.352 el usuario `app_ventas` intentó `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` y fue rechazado (`ERROR: must be owner of table clientes`). Medio segundo después (05:33:22.903-22.906, sesión local de `postgres`, PID 133), el administrador apagó el disparador, modificó el RFC del cliente 3 a `GAMA780912GHI` y volvió a activarlo sin dejar rastro en la tabla de auditoría.
4. Exposición de credenciales en DDL y volatilidad en MongoDB: en PostgreSQL (E5 línea 40, 2026-11-19 05:31:29.835 UTC) `CREATE ROLE rol_temporal` había quedado en la bitácora original con contraseña en texto claro (ahora cubierta con <REDACTED> en la exportación). En MongoDB Community (evidencias/E6-mongodb/09-comparacion.md), un reinicio borró la bitácora en RAM bajando de 333 a 101 eventos y el nivel del perfilador regresó a 0, además de que `system.profile` solo retiene 1 MB circular.

## 4. Hallazgos de calidad de datos

En sql/01-verificaciones-calidad.sql y evidencias/01-calidad.md se simularon dos altas defectuosas en `public.clientes` (identificadores 35 y 36, conservados en la tabla):
* C1: Posible duplicado en `ana.lopez@example.test` (ids 1 y 35).
* C2: RFC incompleto de 12 caracteres en id 35 (Ana Lopez, `LOAA850315AB`).
* C3: RFC ausente y correo con formato inválido (`sin-correo`) en id 36 (Jorge Díaz).
* C4: Edad negativa (-3) en id 36.
* C5: Teléfono truncado a 3 dígitos ('667') y código postal a 4 dígitos ('8000') en id 36.

La decisión de corrección y aprobación de restricciones `CHECK` o `UNIQUE` corresponde a Gerencia Comercial y Finanzas, nunca al DBA por iniciativa propia.

## 5. Diccionario de datos y catálogo mínimo

* Diccionario operativo (sql/02-comentarios-diccionario.sql, evidencias/diccionario-clientes.csv, evidencias/03-diccionario.md): se documentaron con `COMMENT` la tabla `clientes` y sus 10 columnas originales, más la columna `canal_alta` agregada después bajo folio CAM-2026-014. Las 11 sentencias `COMMENT` quedaron en E5 líneas 287-297 bajo `log_statement = 'mod'`.
* Catálogo mínimo (sql/03-inventario-tablas.sql, evidencias/04-catalogo.md): inventario integrado de cinco conjuntos de datos en ambos motores: CAT-01 (`public.clientes`), CAT-02 (`auditoria.cambios_clientes`), CAT-03 (`gobierno.solicitudes_cambio`), CAT-04 (`clientes` en MongoDB) y CAT-05 (`system.profile` en MongoDB), además de la vista `dba.bitacora`.

## 6. Criterio de conservación

En evidencias/05-conservacion.md se definieron criterios diferenciados conforme a NIST SP 800-92 y POL-03: 90 días en línea y 1 año archivado con SHA-256 para accesos y modificaciones de PostgreSQL y bitácoras exportadas de `mongod`; 90 días para exportaciones JSON de `system.profile`; y mínimo 1 año operativo para cambios de privilegios, estructura, `auditoria.cambios_clientes` e instantáneas de privilegios de MongoDB. Todo plazo ligado a datos fiscales o personales lleva el señalamiento de que es un plazo a confirmar con el área jurídica (CFF y LFPDPPP), cuidando no retener para siempre registros JSONB de clientes que soliciten cancelación.

## 7. Conciliación de cambios

En evidencias/06-conciliacion.md y sql/04-registro-cambios.sql se implementó `gobierno.solicitudes_cambio` y se ejecutó dentro de ventana el folio aprobado CAM-2026-014 (`ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20);`, E5 línea 324). Al conciliar contra las sentencias DDL y de privilegios en E5:
* Los cambios de montaje de los LAB-01 y LAB-03 (E5 líneas 37-41, 147-191 y 307-309) carecen de folio por ser previos a la creación del control en este repositorio.
* La creación inicial de `dba.bitacora` (LAB-01 Act. 2) dejó un hueco ciego porque `log_statement` estaba en `none`.
* Las líneas 227 y 233-235 corresponden a intentos y evasión no autorizada del disparador de auditoría.

## 8. Consolidado de hallazgos de auditoría interna

| ID | Hallazgo | Severidad | Evidencia verificada | Riesgo e impacto | Acción recomendada |
| :--- | :--- | :--- | :--- | :--- | :--- |
| H1 | Evasión del disparador `trg_auditoria_clientes` por `postgres` (e intento previo de `app_ventas`) | Alta | E5 L227, L233-L235; ausencia en E4 | Permite alterar datos fiscales como `rfc` sin registro de valor previo en auditoría | Restringir acceso local de superusuario, alertar `DISABLE TRIGGER` en bitácora externa y conciliar independientemente |
| H2 | Entrada de datos inválidos y duplicados en `public.clientes` | Alta | evidencias/01-calidad.md (ids 35 y 36) | Clientes duplicados, correos inservibles y datos fiscales erróneos afectan facturación | Depurar ids 35 y 36 con Gerencia Comercial y agregar índice único de correo más restricciones `CHECK` |
| H3 | Sin auditoría de lecturas SELECT en PostgreSQL y bitácora volátil en MongoDB Community | Alta | E1, POL-05, E6-mongodb/09-comparacion.md (333 a 101 eventos) | No hay forma de saber quién leyó datos personales (`rfc`, `correo`) y `mongod` pierde historial en reinicios | Evaluar `pgaudit` en PostgreSQL y configurar `systemLog.destination: file` con exportación externa en MongoDB |
| H4 | Cambios previos de esquema y permisos sin folio formal y hueco inicial con `log_statement = 'none'` | Media | E5 L37-41, L147-191, L307-309 y L55-58 | Dificulta comprobar quién autorizó modificaciones históricas o iniciales del esquema | Exigir folio previo en `gobierno.solicitudes_cambio` para todo ambiente productivo y activar `log_statement` desde el arranque |
| H5 | Exposición original de contraseña en texto claro dentro de bitácora DDL | Media | E5 L40 (`<REDACTED>`) | Cualquier lector de logs podía obtener credenciales si no se sanitizaba la exportación | Prohibir literales PASSWORD en DDL, rotar credenciales y usar SCRAM con sanitización automática |
| H6 | Procedimientos de respaldo/restauración completos y plazos legales aún sin automatizar | Baja | POL-02, POL-03, POL-04 | Falta prueba periódica de recuperación de base completa y confirmación jurídica formal | Implementar respaldos y actas técnicas en la Unidad V y validar plazos con el área jurídica |

## 9. Brecha entre lo verificado técnicamente y lo solo documentado

Lo verificado técnicamente en el motor y evidencias hoy:
* Registro activo en PostgreSQL de conexiones, errores, DDL, modificaciones (`log_statement = 'mod'`), prefijos de línea y archivo de colector rotado (E1, E5).
* Separación de privilegios entre `app_ventas` y `soporte_ana` (E2) y bloqueo del intento de `app_ventas` para apagar triggers (E5 L227).
* Funcionamiento real del disparador `trg_auditoria_clientes` grabando cambios en `auditoria.cambios_clientes` (E3, E4).
* Existencia del diccionario dentro de `pg_description` (evidencias/03-diccionario.md), consultas de inventario `pg_class` (evidencias/04-catalogo.md), tabla `gobierno.solicitudes_cambio` con folio CAM-2026-014 y sanitización `<REDACTED>` con integridad SHA-256 (E5, E6).

Lo documentado en políticas pero no implementado ni probado técnicamente aún:
* Procedimientos automatizados y actas mensuales de respaldo completo y restauración completa de bases de datos (se definirán e implementarán en la Unidad V según POL-02 y POL-04).
* Auditoría de lecturas `SELECT` sobre datos sensibles en PostgreSQL (sin `pgaudit`) y en MongoDB Community filtrado (POL-05).
* Flujo automatizado de bajas de personal desde Recursos Humanos hacia el DBA (POL-01) y tareas programadas de depuración o anonimización (POL-03).
* Validación formal por escrito del área jurídica sobre plazos fiscales del CFF y retención de LFPDPPP (POL-03).

## 10. Índice de evidencias técnicas e integridad SHA-256

| Evidencia | Archivo | Descripción | SHA-256 (cuando aplica) |
| :--- | :--- | :--- | :--- |
| E1 | evidencias/E1-configuracion-registro.txt | Parámetros activos de bitácora y colector en PostgreSQL | N/A |
| E2 | evidencias/E2-privilegios.txt | Privilegios actuales sobre `public.clientes` | N/A |
| E3 | evidencias/E3-disparadores.txt | Disparador `trg_auditoria_clientes` habilitado | N/A |
| E4 | evidencias/E4-muestra-auditoria.txt | Metadatos de eventos en `auditoria.cambios_clientes` sin volcados PII | N/A |
| E5 | evidencias/E5-bitacora-postgresql.log | Bitácora concatenada y sanitizada (`<REDACTED>`) | `b706bc043900dc6f32c53eef61a53acc076a046ca0f7a0b42dbfcacfeb45686e` (en evidencias/E5-bitacora-postgresql.sha256) |
| E6a | evidencias/E6-mongodb/system-profile.json | Eventos del perfilador exportados de MongoDB | `14e133581b557dc5d6a0a1b9c92527ff53229e5a7ceca192eb4dbaf343be16c5` (en evidencias/E6-mongodb/hashes.sha256) |
| E6b | evidencias/E6-mongodb/bitacora-mongod.log | Bitácora exportada de MongoDB | `62cd8f0964748c5aa2a53b9a17de80b3013353e5cf173f2f9c8167ab12056c19` (en evidencias/E6-mongodb/hashes.sha256) |
| E6c | evidencias/E6-mongodb/09-comparacion.md | Comparativo técnico de trazabilidad entre PostgreSQL y MongoDB | N/A |
