# Instalación y validación P10

Solo se admite el destino aislado P10 comprobado. No usar nombres, prefijos de alias ni destinos predeterminados como autorización. Los ejemplos requieren PowerShell, Node.js 24, npm y Salesforce CLI autenticada. No modificar valores predeterminados globales.

## Vinculación privada antes de escribir

La organización existente p10-dev y sus tres actores se reutilizan. No ejecutar creación de scratch org ni de usuarios para repetir esta entrega. La procedencia se contrasta con el registro concreto de ScratchOrgInfo en el Dev Hub de creación, sin modificar ese Dev Hub ni otros proyectos.

Conservar en `.local/environment.json`, excluido de Git, un objeto con estos campos:

- `schema`: 1; `adminAlias`: p10-dev.
- `orgId`, `adminUserId`, `devHubOrgId`, `scratchInfoId`: IDs obtenidos de la creación previamente comprobada y contrastados con identidad SOAP viva y registro del Dev Hub.
- `actors`: p10-commercial, p10-supervisor y p10-catalog; cada entrada contiene `userId`, coincidente con la autenticación local y User.Id en ese mismo destino.
- `expiration` y `verifiedAt`: información de la última comprobación, sin sustituir la consulta viva.

No reconstruir la confianza copiando sin contraste los IDs del alias actual. Si falta la vinculación anterior, recuperar el registro privado de creación y contrastar el ID de organización con ScratchOrgInfo.ScratchOrg. No continuar ante discrepancias. Para un entorno nuevo se necesita aprovisionamiento explícito, inspección y vinculación de sus propias identidades; la automatización actual no crea recursos por suposición.

`node scripts/verify-environment.cjs` comprueba ID vivo de organización, cuenta técnica, Dev Hub, registro activo y caducidad; comprueba también autenticación local y User de los tres actores. `connect.cjs` repite las comprobaciones antes de cada mutación REST. Solo permite alternar IsActive de actores vinculados; rechaza altas y modificaciones de otras identidades. `actor-session.cjs` conserva la actividad inicial y la restaura en finally.

## Comandos

1. Revisar rama, remoto, cambios pendientes y documentación. Preservar el trabajo local.
2. Ejecutar `npm ci`, `npm test` y `npm run convert`. La conversión no compila Apex ni acredita ejecución en Salesforce.
3. Ejecutar `node scripts/verify-environment.cjs`. Inspeccionar edición, EUR, multimoneda, Quotes, licencias, automatizaciones y acceso. Conservar recuperaciones solo en .local.
4. Desplegar con `node scripts/deploy.cjs`. Verifica la vinculación y utiliza el nombre de usuario técnico comprobado como destino explícito de `sf project deploy start --manifest manifest/package.xml --test-level RunSpecifiedTests --tests P10_CommercialServiceTest P10_ReviewServiceTest P10_ApplicationServiceTest --wait 10 --json`. Guarda el resultado privado en `.local/deploy-delivery-3.json`; no modifica Git.
5. Mantener P10_Installer en la cuenta técnica: sembrado y lectura diagnóstica de campos propios; no concede P10_Review. `node scripts/create-commercial.cjs` comprueba y reutiliza el comercial ya vinculado; no crea ni sustituye usuarios.
6. Solo si se necesitan datos de catálogo: `node scripts/seed.cjs`. Inspecciona triggers y Flows antes de cargar, utiliza claves únicas y no restablece silenciosamente precios existentes. A 100, B 50, C/D/E 19,99 y T 0,05 EUR. Repetir el sembrado no duplica productos ni entradas.
7. En PowerShell fijar `$env:P10_EVIDENCE_DIR='delivery-3'` y ejecutar sucesivamente `node scripts/acceptance.cjs`, `node scripts/actors.cjs`, `node scripts/review-acceptance.cjs` y `node scripts/application-acceptance.cjs`. No ejecutar sesiones de actores en paralelo. Las pruebas generan fixtures separados identificados P10, conservan evidencias nuevas en .local/delivery-3 y restauran actividad y cambios temporales de catálogo. No sobrescribir archivos de las demostraciones anteriores. El helper evidence.cjs impide sacar evidencias fuera de .local. Cada repetición crea fixtures nuevos.
8. Comprobar el resultado, actores restaurados y catálogo inicial. Para repetir pruebas, archivar antes la evidencia privada si debe conservarse el resultado anterior.

## Permisos y entorno

Comercial: CRUD comercial mínimo, catálogo de lectura, P10_Sell y acceso a la clase/Flow. Responsable: lectura comercial, P10_Supervise, P10_Review y pertenencia a P10_Supervisors; el grupo recibe lectura de oportunidades gestionadas y Quote hereda ese acceso. No recibe edición de Quote ni QuoteLineItem. Catálogo: mantenimiento de Product2, Pricebook2 y PricebookEntry sin autoridad comercial. Ninguno de estos conjuntos concede ViewAll o ModifyAll.

Opportunity es privado por definición de la scratch org. No se reemplazan perfiles, jerarquías ni reglas de otra organización. El manifiesto incluye Quotes habilitado, campos propios, servicios y guards, Flows, permisos, listas y acceso supervisado P10. No desplegar este manifiesto en una organización compartida.

La comprobación del 4/12/2026 mantiene dos licencias Salesforce, ambas ocupadas con cuenta técnica y una función activa. Las tres funciones se validan sucesivamente con identidades distintas, preservando solicitante y decisor. La restauración devuelve la actividad anterior, sin desactivar usuarios ajenos.

El primer acceso visual puede exigir configuración de contraseña y pregunta de seguridad del actor ficticio. Usar valores aleatorios privados en memoria, sin capturar el formulario ni guardar credenciales. Reutilizar exclusivamente la ventana y las pestañas ya conectadas a Playwright. No abrir Chrome desde CLI ni conectar otra ventana durante la demostración. No versionar enlaces de acceso ni sesiones.

Los valores activos nativos de Quote.Status son Borrador, En revisión, Aprobado y Rechazado. El servicio también reconoce los valores ingleses existentes; selecciona valores activos sin alterar la lista global. API fuente 66.0 e instancia inspeccionada 68.0.

El seguimiento local de Salesforce CLI permanece desactivado tras una incidencia anterior en su índice privado. Se despliega mediante el manifiesto explícito; ese seguimiento no es el índice Git.

Resultados actuales en [STATUS](STATUS.md) y [entrega 3](evidence/delivery-3.md). Las evidencias de [entrega 1](evidence/delivery-1.md) y [entrega 2](evidence/delivery-2.md) conservan fecha y alcance históricos.

## Resultado comercial y aplicación

El manifiesto incorpora P10_ApplicationService, los guards de evidencia, campos de resultado y vigencia, evidencia técnica con acceso heredado de Opportunity, listas de resultados/pendientes y P10_ApplicationHistory. No se conceden permisos de edición de evidencia. P10_Installer declara lectura del maestro Opportunity para satisfacer la dependencia de los objetos técnicos controlados por él; sigue sin permisos de función comercial.

Los conjuntos de comercial y responsable incluyen lectura de Discount, TotalPrice, Description y ServiceDate de OpportunityLineItem y de la procedencia aplicada. La aplicación controlada escribe Quantity, UnitPrice bruto y Discount estándar en SYSTEM_MODE después de autorización y validaciones; no necesita permitir edición directa de los campos técnicos ni borrado general de líneas.

La aplicación exige una oportunidad abierta, lista estándar compatible, EUR sin multimoneda y productos/entradas disponibles. No habilitar impuestos, gastos adicionales ni calendarios para usar esta V1. Los datos incompatibles provocan rechazo, sin limpiar condiciones silenciosamente. La etapa no cambia por registrar el resultado.

Las fórmulas presentan un resultado vacío anterior como Pendiente y lo incluyen en la vista correspondiente, sin actualizar hechos ni fechas anteriores. La primera aceptación puede partir de una propuesta aprobada existente; para pruebas se preparan fixtures nuevos, conservando las demostraciones anteriores.

El servicio admite una acción por transacción, hasta 200 líneas de presupuesto y 200 previas. La evidencia se consulta en páginas de 20 con enlace Siguiente página; el límite no trunca descripciones ni decimales. Los lotes de prueba permitidos y denegados se documentan aparte de las peticiones API individuales.

Conservar la ventana y las pestañas ya conectadas a Playwright. La autenticación, si necesita renovarse al alternar actores, debe utilizar esa pestaña sin abrir otro navegador; no mostrar ni guardar enlaces de sesión. El resultado efectivo de la demostración y sus límites se registra en STATUS.

La validación de instalación aislada y cierre de V1 es una revisión posterior; esta entrega reutiliza p10-dev comprobado y no recrea la organización.