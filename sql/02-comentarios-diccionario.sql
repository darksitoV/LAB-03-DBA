-- LAB-03 (Unidad III) - Actividad 3: Diccionario de datos operativo con COMMENT
-- Motor: PostgreSQL 16 | Base de datos: comercial

SET client_encoding = 'UTF8';

COMMENT ON TABLE clientes IS 'Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificación: confidencial (contiene datos personales).';

COMMENT ON COLUMN clientes.id IS 'Identificador interno del cliente. Generado por el sistema.';
COMMENT ON COLUMN clientes.nombre IS 'Nombre completo. Dato personal identificador directo.';
COMMENT ON COLUMN clientes.correo IS 'Correo de contacto. Dato personal. Uso: notificaciones al cliente.';
COMMENT ON COLUMN clientes.telefono IS 'Teléfono de contacto del cliente. Dato personal directo. Uso: soporte y seguimiento logístico.';
COMMENT ON COLUMN clientes.rfc IS 'RFC del cliente. Dato personal. Uso: facturación. Cambios auditados en auditoria.cambios_clientes.';
COMMENT ON COLUMN clientes.edad IS 'Edad en años cumplidos. Dato personal. Uso: analítica agregada.';
COMMENT ON COLUMN clientes.ciudad IS 'Ciudad de residencia del cliente. Uso: logística de envíos y métricas por región.';
COMMENT ON COLUMN clientes.codigo_postal IS 'Código postal del cliente. Uso: validación fiscal CFDI y enrutamiento de envíos.';
COMMENT ON COLUMN clientes.fecha_alta IS 'Fecha de registro del cliente en el sistema. Metadato operativo generado automáticamente.';
COMMENT ON COLUMN clientes.segmento IS 'Clasificación comercial asignada al cliente para segmentación operativa.';

-- Consulta combinada de metadatos estructurales y descripciones
SELECT c.ordinal_position          AS pos,
       c.column_name               AS columna,
       c.data_type                 AS tipo,
       c.character_maximum_length  AS longitud,
       c.is_nullable               AS acepta_nulos,
       c.column_default            AS valor_por_defecto,
       col_description('public.clientes'::regclass, c.ordinal_position) AS descripcion
FROM information_schema.columns c
WHERE c.table_schema = 'public'
  AND c.table_name = 'clientes'
ORDER BY c.ordinal_position;
