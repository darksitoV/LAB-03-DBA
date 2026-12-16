# POL-01: Política de control de acceso

Objetivo: Evitar accesos sin autorización, cuentas compartidas o permisos excesivos sobre las bases de datos de Comercializadora Norte.

Alcance: Aplica a todas las cuentas de usuario, aplicaciones y administradores que ingresen a la base comercial en PostgreSQL y MongoDB, en los ambientes de desarrollo, pruebas y produccion.

Regla: Cada persona o servicio debe usar una cuenta individual con el mínimo de privilegios requeridos para su tarea. Las cuentas de soporte solo tienen permiso de lectura y las cuentas administrativas (`postgres` o el administrador en MongoDB) quedan reservadas para mantenimiento técnico, nunca para operación normal de aplicaciones. Ante un cambio de puesto o baja de personal, el acceso debe revocarse el mismo día.

Responsable: Define quién necesita acceso y con qué nivel el propietario del conjunto de datos o el jefe del área; crea, ajusta y revoca los roles el DBA.

Excepciones: Si hay una falla urgente fuera de horario, Gerencia de TI puede autorizar un acceso temporal que caduca en máximo 24 horas y debe quedar registrado al día siguiente hábil.

Evidencia: Permisos actuales en evidencias/E2-privilegios.txt, conexiones registradas en evidencias/E5-bitacora-postgresql.log y evidencias/E6-mongodb/bitacora-mongod.log, además de instantáneas de roles en MongoDB. Hoy no existe un aviso automático de bajas desde Recursos Humanos hacia el DBA.

Revisión: Trimestral, validando los usuarios activos contra la plantilla vigente.
