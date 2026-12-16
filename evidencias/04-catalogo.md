# Evidencia 04: Catálogo mínimo de datos (PostgreSQL y MongoDB)

Estudiante: Genaro Isaac Cárdenas Soto (@darksitoV)
Actividad: Actividad 4 (Catálogo mínimo de datos)
Script: sql/03-inventario-tablas.sql

## Inventario técnico en PostgreSQL

Después de crear el esquema `gobierno` en la Actividad 7, se ejecutó `ANALYZE;` y la consulta sobre `pg_class` y `pg_namespace` (`relkind = 'r'`):

```text
  esquema  |       tabla        | propietario_tecnico | filas_estimadas | tamano |                                                                 descripcion
-----------+--------------------+---------------------+-----------------+--------+----------------------------------------------------------------------------------------------------------------------------------------------
 auditoria | cambios_clientes   | postgres            |              10 | 32 kB  |
 gobierno  | solicitudes_cambio | postgres            |               1 | 32 kB  | Registro de solicitudes de cambio en la base comercial. Propietario: Comité de cambios. Custodio: DBA. Evidencia de POL-06.
 public    | clientes           | postgres            |               7 | 24 kB  | Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificación: confidencial (contiene datos personales).
(3 rows)
```

Nota técnica: `propietario_tecnico` muestra `postgres` porque es el dueño del objeto en el motor, distinto al propietario organizacional del dato. La vista `dba.bitacora` tampoco aparece aquí porque la consulta filtra solo tablas (`relkind = 'r'`), aunque forma parte del inventario operativo.

## Catálogo mínimo integrado

| ID | Conjunto de datos | Motor | Ubicación | Propietario | Custodio | Clasificación | Contiene datos personales | Finalidad | Conservación | Diccionario |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| CAT-01 | Clientes | PostgreSQL 16 | dba-u3-pg / comercial / public.clientes | Gerencia Comercial | DBA | Confidencial | Sí | Operación comercial, soporte y facturación CFDI | Relación activa más plazo fiscal por confirmar con Jurídico (POL-03) | evidencias/diccionario-clientes.csv |
| CAT-02 | Auditoría de clientes | PostgreSQL 16 | dba-u3-pg / comercial / auditoria.cambios_clientes | Auditoría Interna / Seguridad TI | DBA | Confidencial | Sí | Trazabilidad de altas, cambios y bajas con valor previo | Mínimo 1 año y plazo fiscal por confirmar con Jurídico (evidencias/05-conservacion.md) | Espejo JSONB de clientes |
| CAT-03 | Registro de cambios | PostgreSQL 16 | dba-u3-pg / comercial / gobierno.solicitudes_cambio | Comité de cambios | DBA | Interna | No | Control de autorizaciones y ventanas en produccion (POL-06) | Al menos 1 año para conciliaciones | sql/04-registro-cambios.sql |
| CAT-04 | Clientes (tienda) | MongoDB 7 | dba-u3-mongo / comercial / clientes | Gerencia Comercial | DBA | Confidencial | Sí | Catálogo de tienda en línea | Alineado a CAT-01 (POL-03) | Esquema flexible JSON |
| CAT-05 | Perfilado | MongoDB 7 | dba-u3-mongo / comercial / system.profile | Seguridad de la Información | DBA | Confidencial | Sí | Trazabilidad de lecturas y escrituras | 1 MB circular en motor; exportación con hash de 90 días a 1 año | Esquema system.profile |

Activos auxiliares en operación: vista `dba.bitacora` en PostgreSQL y archivos de bitácora en /var/lib/postgresql/data/log/.

## Respuestas

1. ¿Por qué CAT-02 y CAT-05 contienen datos personales aunque su propósito sea la auditoría?
Porque `auditoria.cambios_clientes` guarda la fila completa antes y después en `valores_antes` y `valores_despues` (incluyendo `rfc`, `correo`, `telefono` y `nombre`), y `system.profile` registra el documento `command` completo donde viajan filtros o valores nuevos de los mismos campos personales.

2. ¿Qué pasa si CAT-01 y CAT-04 tienen propietarios distintos y el RFC de un cliente difiere entre ambos motores?
Se rompe la consistencia porque ninguna área tiene autoridad para definir cuál es el RFC correcto, y facturación trabajaría con un dato diferente al de la tienda en línea. Para evitarlo, CAT-01 (PostgreSQL) debe ser la fuente oficial bajo Gerencia Comercial y Finanzas.

3. ¿Qué información del catálogo cambia con más frecuencia y quién debe actualizarla?
El número estimado de filas, el tamaño en disco y las tablas o columnas nuevas (como al crear CAT-03 o agregar `canal_alta`). Le toca al DBA actualizar los datos técnicos después de cada cambio aprobado, y a los propietarios avisar si cambia la finalidad o sensibilidad.
