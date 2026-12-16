# Evidencia 05: Criterio de conservación de bitácoras y auditoría

Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Actividad: Actividad 5 (Criterio de conservación de bitácoras)

Tomando como base las pruebas de los LAB-01 y LAB-02 junto con la guía NIST SP 800-92, se definió el criterio de conservación para los siete tipos de registro usados en la práctica.

## Matriz de conservación

| Registro | Ubicación actual | Riesgo de pérdida observado | Sensibilidad | Periodo propuesto | Justificación | Dónde se conserva | Quién puede leerlo | Acción al vencer |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Accesos de PostgreSQL | Archivo del colector (`pg_current_logfile()`) | Rotación de archivo o borrado del contenedor | Media (contiene IPs y usuarios) | 90 días en línea y 1 año archivado | Permite revisar intentos fallidos de acceso e incidentes recientes | Respaldo externo al motor con hash SHA-256 | DBA y Auditoría Interna / Seguridad | Eliminación segura si no hay incidentes abiertos |
| Cambios de privilegios y estructura | Archivo del colector | Rotación o alteración local por un administrador | Alta (contiene DDL, roles y antes expuso claves) | Mínimo 1 año; plazo mayor a confirmar con el área jurídica | Poco volumen y alto valor para conciliar cambios (POL-06) | Almacenamiento externo de solo lectura con hash | Auditoría Interna y DBA (solo lectura sanitizada) | Archivo histórico o eliminación con acta |
| Modificaciones de datos (log_statement = 'mod') | Archivo del colector | Rotación de log o recreación del contenedor | Alta (contiene datos personales en consultas SQL) | 90 días en línea; plazo mayor a confirmar con el área jurídica | Complementa a los disparadores y detecta evasiones (DISABLE TRIGGER) | Exportación periódica fuera del servidor con <REDACTED> y SHA-256 | DBA y Auditoría Interna | Supresión segura al vencer el plazo |
| auditoria.cambios_clientes | Tabla en PostgreSQL (comercial) | Crecimiento rápido por UPDATE masivos o purga manual | Alta (trae registros completos en JSONB) | Mínimo 1 año operativo; plazo fiscal a confirmar con el área jurídica (CFF / LFPDPPP) | Sirve para restaurar valores previos y demostrar trazabilidad fiscal | Base productiva más respaldos diarios externos | DBA y Auditoría Interna (nunca app_ventas) | Anonimización de datos personales o archivo autorizado por Jurídico y propietario |
| Bitácora de mongod | Salida estándar (stdout) y getLog en RAM | Se pierde al reiniciar el contenedor (bajó de 333 a 101 eventos en LAB-02) y topa en 1024 líneas | Media-Alta (accesos, fallos, cambios de perfilador) | 90 días para accesos y 1 año para cambios de configuración | Da trazabilidad fuera de la memoria volátil con correlación ctx | Exportación previa al reinicio o salida a archivo externo con SHA-256 | DBA y Seguridad TI | Eliminación segura al cumplir plazo |
| system.profile | Colección circular de 1 MB en comercial | Se sobrescribe al llenar 1 MB y el nivel se reinicia a 0 al apagar o reiniciar | Alta (expone filtros y valores personales como RFC) | Exportaciones periódicas conservadas 90 días fuera del motor | En vivo solo dura lo que aguanta el buffer de 1 MB | Respaldo externo en JSON con hash SHA-256 | DBA y Auditoría Interna | Purga de exportaciones expiradas |
| Instantáneas de privilegios (MongoDB) | Colección auditoria.instantaneas_privilegios | Manipulación por administrador al no haber auditoría nativa | Media (usuarios y roles) | 1 año (alineado a revisiones trimestrales) | Compensación en MongoDB Community para detectar cambios de rol entre cortes | Colección protegida más respaldo externo diario | DBA y Auditoría Interna | Eliminación controlada tras revisión anual |

Nota sobre el conflicto de retención frente a auditoría (LAB-01, Actividad 13): guardar para siempre los JSONB de un cliente eliminado choca con el principio de cancelación de datos personales. Por eso al vencer el plazo operativo se plantea anonimizar o purgar únicamente después de confirmar el plazo legal con Jurídico y el propietario del dato.

## Respuestas

1. ¿Por qué la bitácora de cambios de privilegios merece más tiempo de conservación que la de consultas rutinarias?
Porque las asignaciones de roles o cambios DDL pasan pocas veces y casi no ocupan espacio, pero un privilegio indebido puede durar meses sin detectarse. Guardar todas las consultas de lectura por largo tiempo llena el disco rápido y aporta poco frente a un incidente viejo.

2. ¿Qué control de integridad aplicarás a las bitácoras exportadas?
Calcular un hash SHA-256 en cuanto se exporta cada archivo (como en evidencias/E5-bitacora-postgresql.sha256 y evidencias/E6-mongodb/hashes.sha256) y guardar ese resumen en un lugar separado del servidor que lo generó para notar cualquier alteración posterior.

3. ¿Qué diferencia hay entre conservar una bitácora y respaldar una base de datos?
Respaldar la base guarda una foto de las tablas, datos e índices tal como están en ese instante para recuperar el servicio ante una falla; conservar la bitácora guarda el historial cronológico de qué pasó y quién lo ejecutó, incluso cuando los datos actuales ya cambiaron.
