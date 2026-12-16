# POL-06: Política de cambios en producción

Objetivo: Evitar cambios de estructura, permisos o parámetros sin autorización en produccion que tiren el servicio o desactiven la auditoría.

Alcance: Aplica a sentencias CREATE, ALTER, DROP, GRANT, REVOKE, cambios de roles, encendido o apagado de triggers y ajustes de configuración en el ambiente de produccion (separado de desarrollo y pruebas).

Regla: Antes de tocar produccion, cualquier cambio debe probarse en desarrollo y pruebas, tener folio aprobado en `gobierno.solicitudes_cambio` y ventana definida por el Comité de cambios. Durante la ventana el DBA corre solo el script autorizado sin apagar triggers ni bajar `log_statement`. Al terminar se actualiza el diccionario o catálogo y otra persona distinta al DBA concilia la bitácora contra los folios aprobados.

Responsable: Pide el cambio el propietario del dato o desarrollo; aprueba el Comité de cambios; ejecuta el DBA y concilia Auditoría Interna o alguien distinto al ejecutor.

Excepciones: Correcciones urgentes de seguridad o caídas críticas en produccion autorizadas por Gerencia de TI, registrando el folio y motivo en `gobierno.solicitudes_cambio` antes de 24 horas.

Evidencia: Tabla `gobierno.solicitudes_cambio` (sql/04-registro-cambios.sql), sentencias registradas en evidencias/E5-bitacora-postgresql.log, cambios al perfilador en evidencias/E6-mongodb/bitacora-mongod.log y tabla de conciliación en evidencias/06-conciliacion.md.

Revisión: Trimestral, aprovechando cada ejercicio de conciliación.
