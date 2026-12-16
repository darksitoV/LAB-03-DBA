# POL-04: Política de restauración

Objetivo: Evitar que se restauren datos incorrectos o se sobrescriba información productiva sin permiso, y asegurar rastro cuando se corrige un dato puntual como un RFC alterado.

Alcance: Aplica a cualquier recuperación total o parcial de bases, tablas, colecciones o filas en la base comercial (PostgreSQL y MongoDB), ya sea desde un respaldo o usando `auditoria.cambios_clientes`.

Regla: Toda restauración en produccion necesita autorización previa del propietario del dato afectado y validación en pruebas antes de aplicarse si se trata de una tabla o base completa. El DBA ejecuta la recuperación y documenta exactamente qué se restauró y en qué horario; si se corrige una fila leyendo `valores_antes` en auditoría, el disparador debe seguir encendido para que quede registrado el nuevo cambio. El procedimiento técnico se definirá en la Unidad V.

Responsable: Aprueba la restauración el propietario del dato (Gerencia Comercial o Finanzas); realiza la maniobra y deja constancia el DBA.

Excepciones: En fallas graves de disco en produccion se puede iniciar la recuperación de inmediato avisando al propietario del dato, con registro posterior en `gobierno.solicitudes_cambio` dentro de las siguientes 24 horas.

Evidencia: Folio registrado en `gobierno.solicitudes_cambio` (sql/04-registro-cambios.sql), evento en evidencias/E4-muestra-auditoria.txt y sentencia en evidencias/E5-bitacora-postgresql.log. Hoy no hay bitácora automatizada de restauraciones completas porque el procedimiento técnico se definirá en la Unidad V.

Revisión: Semestral, junto con las pruebas de respaldo de POL-02.
