# POL-03: Política de retención

Objetivo: Evitar tanto que la evidencia de auditoría se pierda demasiado pronto como que se guarden datos personales de forma indefinida sin motivo operativo.

Alcance: Aplica a la tabla `clientes`, las tablas y colecciones de auditoría (`auditoria.cambios_clientes` y `auditoria.instantaneas_privilegios`), las bitácoras de PostgreSQL y los registros o exportaciones de MongoDB.

Regla: Las bitácoras de accesos y modificaciones se guardan al menos 90 días en consulta rápida y 1 año en archivo histórico con hash SHA-256. Las bitácoras de privilegios, cambios de estructura y registros de `auditoria.cambios_clientes` ligados a datos fiscales conservan el periodo necesario para investigar incidentes de POL-05 (Plazo a confirmar con el área jurídica respecto a obligaciones fiscales del CFF y retención de LFPDPPP). Cumplido ese tiempo, los datos de clientes inactivos se anonimizan o eliminan en produccion y se depuran de auditoría solo con autorización por escrito.

Responsable: Fija los plazos definitivos el área Jurídica junto con cada propietario del dato; ejecuta el archivo o borrado el DBA.

Excepciones: Si hay una auditoría interna, incidente de seguridad o requerimiento legal abierto sobre algún cliente o fecha, se congela la depuración de esos registros hasta el cierre formal.

Evidencia: Criterios documentados en evidencias/05-conservacion.md y archivos protegidos con hash en evidencias/E5-bitacora-postgresql.sha256 y evidencias/E6-mongodb/hashes.sha256. Actualmente no existe un proceso automático programado ni actas de depuración ejecutadas.

Revisión: Anual, o cuando cambien las disposiciones fiscales o legales aplicables.
