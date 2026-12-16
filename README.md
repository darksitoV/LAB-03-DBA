# LAB-03: Políticas prácticas, gobierno de datos y evidencias

Materia: Gestión de Seguridad y Desempeño de Bases de Datos
Unidad III: Auditoría, trazabilidad y gobierno práctico de datos
Alumno: Genaro Isaac Cárdenas Soto (@darksitoV)

## Entorno utilizado

El expediente de auditoría interna quedó integrado en EXPEDIENTE.md usando los contenedores de prácticas anteriores en Podman:
* PostgreSQL 16.15 (contenedor `dba-u3-pg`, base `comercial`), con bitácoras del LAB-01 activas y el esquema `gobierno` creado en este laboratorio.
* MongoDB 7.0.43 Community Edition (contenedor `dba-u3-mongo`, base `comercial`), de donde salen las evidencias exportadas del LAB-02 en evidencias/E6-mongodb/.

## Preguntas de reflexión (Sección 18)

1. ¿Por qué el gobierno de datos no es "burocracia" en el contexto del problema inicial de la unidad?
Porque en el problema del RFC alterado no bastaba tener bitácoras técnicas si nadie sabía a quién acudir para validar si el dato nuevo era correcto, quién podía autorizar un cambio o cuánto tiempo debía conservarse la evidencia. Definir propietarios, catálogo y reglas convierte registros técnicos aislados en decisiones claras con responsables.

2. ¿Qué diferencia hay entre el propietario técnico de una tabla en PostgreSQL y el propietario del dato?
El propietario técnico (`relowner`, que aquí aparece como `postgres`) es el usuario del motor que creó la tabla y puede alterarla o borrarla dentro del servidor. El propietario del dato es el área de negocio (por ejemplo Gerencia Comercial o Auditoría Interna) que define su finalidad, quién tiene derecho a consultarla y cuándo se corrige o elimina.

3. ¿Por qué una política sin evidencia no supera una auditoría?
Porque escribir en un documento que "los cambios se revisan cada mes" o "se respalda diario" no demuestra nada frente a un auditor. Sin pruebas verificables como líneas en evidencias/E5-bitacora-postgresql.log, folios en `gobierno.solicitudes_cambio` o archivos con resumen SHA-256, la regla queda solo en papel.

4. ¿Qué parte del expediente sería la más difícil de mantener actualizada? ¿Cómo lo resolverías?
La conciliación de cambios junto con el diccionario y el catálogo cuando hay entregas continuas, porque es común añadir columnas o permisos temporales sin registrarlos después. Se resolvería exigiendo un folio previo en `gobierno.solicitudes_cambio` antes de tocar produccion, incluyendo los `COMMENT` dentro del mismo script de migración y comparando periódicamente `pg_class` contra los folios cerrados.

5. ¿Qué hallazgo de tu expediente tiene mayor impacto y por qué?
La desactivación del disparador `trg_auditoria_clientes` por parte de `postgres` sin folio aprobado (H1), ya que permitió modificar un RFC dejando cero rastro en la tabla de auditoría. Sin la bitácora del motor exportada fuera del servidor, esa alteración habría pasado sin detectarse.

6. ¿Por qué documentar una limitación es preferible a ocultarla ante una auditoría?
Porque en una revisión real el auditor pide evidencia directa (por ejemplo quién consultó un RFC o los roles cambiados en MongoDB Community), y ocultar una carencia vuelve una falla técnica conocida en un hallazgo grave por falta de transparencia. Aceptar qué no cubre hoy la herramienta permite aplicar controles compensatorios y justificar mejoras futuras.
