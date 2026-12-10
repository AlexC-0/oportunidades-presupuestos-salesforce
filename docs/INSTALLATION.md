# Instalación y validación comercial

Node.js 24, npm, Salesforce CLI y un Dev Hub propio previamente autenticado. No usar destinos predeterminados ni nombres como autorización. EUR sin multimoneda, Developer Edition gratuita, Quotes, lista estándar y Opportunity privado son requisitos. Todas las operaciones requieren destino explícito e identidad/procedencia contrastadas. No se eliminan recursos para liberar cuota.

La conversión local no requiere una organización ni autenticación. `npm run convert` utiliza una carpeta temporal externa para que la exclusión .local/** permanezca activa. Comprueba los componentes frente al manifiesto, sus descriptores y contenido antes de colocar el paquete válido en .local/mdapi. Una salida con solo package.xml se rechaza. Si falla la conversión, la validación o la sustitución, se conserva la salida anterior; tras una sustitución correcta, la anterior permanece en una carpeta privada mdapi-previous-* dentro de .local. Este comando no compila Apex ni despliega a Salesforce.

## Selección y almacenamiento

`P10_ENV` admite únicamente `development` y `validation`; sin variable conserva development por compatibilidad. Un valor desconocido falla. No reasignar alias para cambiar de destino.

| Selección | Cuenta técnica y actores | Vinculación privada | Evidencias |
| --- | --- | --- | --- |
| development | p10-dev, p10-commercial, p10-supervisor, p10-catalog | .local/environment.json | .local/P10_EVIDENCE_DIR |
| validation | p10-validation, p10-validation-commercial, p10-validation-supervisor, p10-validation-catalog | .local/validation/environment.json | .local/validation/P10_EVIDENCE_DIR |

P10_EVIDENCE_DIR es una ruta relativa dentro de la raíz del entorno seleccionado. El helper rechaza salir de ella. Usar un directorio diferente para cada ejecución final que deba conservarse. Las autenticaciones pertenecen al almacén privado de Salesforce CLI; no se copian tokens ni credenciales al proyecto.

## Instalación limpia en validation

Este procedimiento crea únicamente la instalación adicional de validación. No recrea p10-dev y no necesita leer su configuración, sus actores ni sus datos. El Dev Hub autenticado se proporciona explícitamente. Si falta autenticación o cuota, detener la creación; no adoptar otra organización por su alias.

Este procedimiento documenta una operación sobre Salesforce que requiere autorización expresa. La revisión editorial local no la ejecuta. Para nuevas evidencias se utiliza un directorio funcional distinto de los recibos históricos.

Desde la carpeta del proyecto, una vez autorizada la instalación:

```powershell
npm ci
npm test
npm run convert
$env:P10_ENV='validation'
$env:P10_EVIDENCE_DIR='installation-validation-2026-12-10'
$p10DevHub='alias-del-dev-hub-autenticado'
node scripts/provision.cjs create --dev-hub $p10DevHub
node scripts/provision.cjs install
node scripts/verify-environment.cjs
node scripts/seed.cjs
```

1. `create` consulta en vivo límites ActiveScratchOrgs y DailyScratchOrgs, identidad y acceso al Dev Hub. Exige alias nuevos sin vinculación previa, crea con config/project-scratch-def.json, duración de 30 días y seguimiento de fuente desactivado; no cambia valores predeterminados. La definición declara Developer, ES/es, ausencia de datos de ejemplo, Quotes, Lightning y Opportunity privado. ES fija EUR; se contrasta orgDefaultCurrencyIsoCode y organización sin multimoneda antes de instalar.
2. La confianza inicial procede del ID devuelto por la creación. Se contrasta contra identidad SOAP y un registro concreto activo de ScratchOrgInfo en el Dev Hub, con caducidad. `.local/validation/provision.json` conserva procedencia y avance, sin tokens. Si ya existe, `create` verifica y reutiliza esa misma instalación; no consume otra plaza. Un alias sin este registro provoca rechazo.
3. `install` verifica la procedencia y despliega únicamente manifest/package.xml al usuario técnico comprobado, ejecutando P10_CommercialServiceTest, P10_ReviewServiceTest y P10_ApplicationServiceTest. El resultado inicial queda en .local/validation/bootstrap-deployment.json. No modifica perfiles ni políticas compartidas.
4. Después del despliegue asigna P10_Installer a la cuenta técnica. Este permiso permite sembrado y lectura diagnóstica, sin P10_Sell/P10_Review. El arranque utiliza un módulo separado; connect.cjs ordinario sigue exigiendo vinculación completa y sigue prohibiendo altas genéricas de usuarios.
5. Crea sus tres actores desde config/users/commercial.json, supervisor.json y catalog.json, con perfil Minimum Access - Salesforce, nombres/identidades ficticios distintos y usuarios únicos del destino. Salesforce CLI autentica cada identidad nueva; se contrastan organización y User.Id antes de vincular el alias y asignar el permiso propio. No se guardan contraseñas.
6. Con dos licencias efectivas, se alternan solo las identidades creadas y registradas por esta instalación. Se restaura en finally la actividad anterior; al completar una instalación nueva queda comercial activo y responsable/catálogo inactivos. No se desactivan usuarios ajenos para crear capacidad.
7. Los permisos se asignan por existencia verificada, sin duplicados. Se verifica el grupo desplegado P10_Supervisors y se incorpora únicamente el responsable propio. La regla P10_Supervised comparte lectura de oportunidades gestionadas; Quote hereda acceso.
8. Solo al completar y comprobar actores, autenticaciones y grupo se escribe la vinculación ordinaria .local/validation/environment.json. Si existe, se contrastan sus IDs y se conserva; no se sustituye. Los alias y .local/environment.json originales permanecen intactos.
9. `seed` inspecciona triggers y Flows activos y rechaza automatización ajena antes de cargar. Activa inicialmente la lista estándar y crea únicamente productos/entradas ausentes mediante claves únicas: A 100, B 50, C/D/E 19,99 y T 0,05 EUR. Repetir no restablece precios, nombres, descripciones ni actividad existentes. Una lista inactiva con catálogo ya sembrado requiere revisión explícita.

Si la creación de un actor termina parcialmente, no repetirla a ciegas. El registro privado conserva el ID creado. `node scripts/provision.cjs actors` reanuda después de contrastar el despliegue inicial propio y la identidad; completa autenticación/alias y permisos comprobables sin crear otra identidad. Si existe una identidad prevista sin registro de creación suficiente, el procedimiento rechaza adoptarla y exige contrastar la operación original. No borrar archivos de procedencia para forzar otra creación.

## Repetición y reutilización

`create`, `install`, `actors` y `seed` reutilizan únicamente recursos verificados. Repetir install despliega las fuentes actuales y comprueba las asignaciones; no sustituye actores ni reinicia datos comerciales. Un despliegue posterior a correcciones se ejecuta con el destino seleccionado:

```powershell
$env:P10_ENV='validation'
$env:P10_EVIDENCE_DIR='installation-recheck-2026-12-10'
node scripts/verify-environment.cjs
node scripts/deploy.cjs
```

El despliegue ordinario guarda deployment.json dentro del directorio seleccionado y ejecuta las tres clases de pruebas. Antes de repetir una validación final, conservar el resultado previo o escoger otro P10_EVIDENCE_DIR. Una conversión local no compila Apex ni acredita ejecución en Salesforce.

Para reutilizar el entorno original, seleccionar `$env:P10_ENV='development'` y un directorio nuevo de evidencias. No ejecutar el aprovisionamiento inicial sobre él. create-commercial.cjs solo comprueba el actor comercial existente; no crea ni sustituye identidades.

connect.cjs contrasta identidad viva de organización/cuenta técnica, Dev Hub de creación, registro exacto activo, caducidad y vinculación de actores. Repite esas comprobaciones antes de mutar REST; las modificaciones User ordinarias se limitan a IsActive de actores propios comprobados. actor-session.cjs restaura actividad en finally. Un alias de otro entorno, aunque esté autenticado, no satisface esta vinculación.

## Validación reproducible

Con P10_ENV y P10_EVIDENCE_DIR fijados, ejecutar sucesivamente:

```powershell
node scripts/acceptance.cjs
node scripts/actors.cjs
node scripts/review-acceptance.cjs
node scripts/application-acceptance.cjs
node scripts/limit-acceptance.cjs
```

No solapar sesiones que alternan usuarios. Las cuatro primeras pruebas crean fixtures comerciales nuevos en cada ejecución y conservan sus evidencias por entorno. El lote de límite se ejecuta solo en validation: crea catálogo ficticio propio y prepara 200 líneas mediante acciones ordinarias; sus pasos persistidos permiten reanudar la misma ejecución tras una interrupción. Para una repetición independiente usar otro directorio de evidencias. `--prepare-only` permite preparar la oportunidad; no acredita aplicación ni sustitución.

El lote debe demostrar aplicación y sustitución de 200 líneas objetivo y 200 previas, cambios, incorporaciones y retiradas, importes/procedencia íntegros, descripciones extensas y recuperación de todas las páginas de evidencia. Los resultados efectivos se registran en STATUS; una preparación o un rechazo masivo no equivalen a aplicación permitida.

## Acceso operativo y demostración

El acceso principal tras instalar son las listas y los Screen Flows. Abrir la organización autenticada en Chrome y acceder a `/flow/P10_Start` para crear una oportunidad. Las vistas Mis oportunidades, Mis presupuestos, Pendientes de revisión, Aprobados pendientes de resultado y Resultados comerciales incluyen enlace Abrir espacio comercial. También se admite `/flow/P10_Workspace?recordId=<id-propio>`. La evidencia paginada continúa por P10_ApplicationHistory. No se depende de colocar acciones rápidas en diseños estándar.

Para alternar funciones durante una demostración, ejecutar `node scripts/demo-session.cjs` con el entorno seleccionado. Escribir commercial, supervisor o catalog; solo activa identidades vinculadas a ese destino. Mantener el proceso abierto durante la demostración y terminar con close o interrupción normal para restaurar la actividad inicial en finally. No cerrar el proceso por fuerza. La sesión no abre navegadores ni imprime enlaces de acceso.

La autenticación de los actores ya está registrada por Salesforce CLI. Para renovar SSO sin lanzar navegador, la operación oficial `sf org open --target-org <alias-del-actor> --url-only --path /flow/P10_Start` puede consumirse en memoria y navegar exclusivamente en la pestaña conectada. La URL es privada y temporal: no redirigirla a archivos, capturas ni logs. Si se usa acceso manual, completar la autenticación propia del actor y el primer formulario de seguridad en esa misma pestaña; el resultado esperado es el Flow autorizado.

Comercial crea, revisa borradores propios, envía y registra resultados sobre sus presupuestos y oportunidades. Responsable consulta dentro del ámbito y decide con P10_Review, siendo otra identidad; no recibe edición general de Quote/QuoteLineItem ni aceptación comercial. Catálogo mantiene sus objetos sin autoridad comercial. Ninguno de estos conjuntos concede ViewAll o ModifyAll.

El primer acceso de un actor nuevo puede exigir contraseña y pregunta de seguridad. Es un paso manual de Salesforce en la pestaña autenticada: configurar valores privados y continuar hasta el Flow. No capturar el formulario cumplimentado ni guardar valores. Si ya existe conexión de Playwright, utilizar exclusivamente su ventana y pestaña actuales, sin lanzar Chrome desde CLI. La renovación de sesión no debe mostrar ni guardar enlaces de acceso.

Consultar DEMO para el recorrido y STATUS para separar interfaz, Apex y API realmente ejecutados. Nunca enviar comunicaciones reales ni atribuir aceptación a clientes reales.

## Límites

El selector declarativo de catálogo muestra hasta 200 opciones nativas por consulta. La instalación base contiene seis productos; los ensayos de límite añaden catálogo ficticio propio y se ejecutan por API. No se acredita selección visual completa de catálogos de más de 200 entradas. Esta limitación del selector es distinta del límite de 200 líneas aplicadas, que se comprueba por Apex y API.

Una acción por transacción, EUR sin multimoneda y lista estándar. Hasta 200 líneas por presupuesto y oportunidad; la aplicación comprueba de nuevo hasta 200 previas/objetivo. La evidencia admite hasta 400 filas por aplicación, en páginas de 20, sin truncar descripciones ni decimales. Los excesos ordinarios se rechazan antes del DML. Impuestos, gastos, calendarios y sincronización continua incompatibles provocan rechazo, sin limpiar datos silenciosamente. La etapa de la oportunidad no cambia por registrar el resultado.

Fuera de alcance: CPQ, Revenue Cloud, firma, facturación, comunicaciones, infraestructura externa, licencias de pago y uso productivo. El cierre técnico y las comprobaciones actuales se registran en STATUS y en las evidencias fechadas, separados de commits y publicación.
