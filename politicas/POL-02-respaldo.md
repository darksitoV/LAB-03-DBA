# POL-02: Política de respaldo

Objetivo: Evitar la pérdida de datos de operación y de registros de auditoría ante fallas de disco, errores humanos o recreación de contenedores.

Alcance: Aplica a la base comercial en PostgreSQL (esquemas `public`, `auditoria` y `gobierno`), las colecciones `clientes` y `auditoria` en MongoDB, y las bitácoras exportadas del ambiente de produccion.

Regla: Los datos operativos y las tablas de auditoría deben respaldarse diariamente fuera del servidor donde corren, y las bitácoras activas tienen que exportarse con su resumen SHA-256 antes de rotar archivos o reiniciar contenedores. Al menos una vez al mes el DBA debe comprobar en un ambiente de pruebas que el respaldo más reciente abre sin errores. El procedimiento técnico se definirá en la Unidad V.

Responsable: Define la frecuencia y prioridades el propietario del dato junto con Gerencia de TI; ejecuta y prueba los respaldos el DBA.

Excepciones: Bases de desarrollo o pruebas con datos ficticios pueden respaldarse solo bajo pedido antes de un cambio grande, con visto bueno del líder técnico.

Evidencia: Exportaciones de bitácoras con hash en evidencias/E5-bitacora-postgresql.sha256 y evidencias/E6-mongodb/hashes.sha256. Hoy no existe un mecanismo automático ni actas mensuales de respaldos completos de base de datos, ya que eso se implementará en la Unidad V.

Revisión: Anual, o cada vez que cambie la arquitectura de servidores.
