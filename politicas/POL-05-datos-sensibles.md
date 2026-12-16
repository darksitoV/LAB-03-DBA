# POL-05: Política de uso de datos sensibles

Objetivo: Controlar quién consulta, modifica o exporta datos personales y fiscales (`rfc`, `correo`, `telefono`, `nombre`) para bajar el riesgo de fugas o alteraciones sin control.

Alcance: Aplica a los campos personales de `clientes` en PostgreSQL y MongoDB, a `auditoria.cambios_clientes`, a `system.profile` en MongoDB y a cualquier bitácora exportada.

Regla: Solo los roles que lo necesiten para trabajar pueden ver o editar campos sensibles (`soporte_ana` únicamente lectura y `app_ventas` edición operativa), prohibiendo compartir cuentas entre personas y escribir contraseñas en texto claro dentro de scripts o logs. Todo cambio sobre datos personales en PostgreSQL debe quedar guardado en `auditoria.cambios_clientes` según el plazo de POL-03, y antes de sacar bitácoras del servidor se deben revisar y tapar los secretos con <REDACTED>.

Responsable: Decide quién puede ver cada dato el propietario (Gerencia Comercial o Jurídico); configura permisos, vistas y limpieza de archivos el DBA.

Excepciones: Auditoría Interna y el DBA pueden revisar muestras en `auditoria.cambios_clientes` o bitácoras para investigar incidentes, sin entregar volcados completos de clientes a terceros.

Evidencia: Permisos en evidencias/E2-privilegios.txt, disparador en evidencias/E3-disparadores.txt, muestra sin volcados de datos en evidencias/E4-muestra-auditoria.txt y log sanitizado en evidencias/E5-bitacora-postgresql.log. Hoy no hay registro de lecturas SELECT en PostgreSQL ni en MongoDB Community filtrado, ya que requieren `pgaudit` o edición Enterprise.

Revisión: Trimestral, o después de detectar fallas de calidad, intentos indebidos o exposición de credenciales.
