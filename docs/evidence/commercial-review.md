# Evidencia de revisión comercial

Fecha: 4 de diciembre de 2026. Documento de validación de revisión comercial; la [oportunidad y presupuesto](opportunity-and-quote.md) conserva separadamente sus resultados del 3/12/2026. IDs, identidades, sesiones y respuestas individuales permanecen exclusivamente en .local, excluidos de Git.

## Repositorio y destino

Ruta oportunidades-presupuestos-salesforce, rama main y remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.git. HEAD local y remoto comprobados: d4264708ef645d6aa874d19def0ce86d0b475642. El repositorio ya está publicado; la inicialización sin remoto ni commits de la evidencia anterior es histórica. Se conserva .forceignore modificado previamente. No se modifican proyectos ajenos, no se recrean recursos válidos y no se ejecuta staging, commit, push, PR ni publicación de materiales.

Se contrasta p10-dev mediante identidad SOAP viva, ID esperado de organización/cuenta técnica, Dev Hub de procedencia, registro exacto de ScratchOrgInfo activo y caducidad. Los actores se contrastan con sus IDs autenticados y registros User en el mismo destino. Configuración de confianza solo en .local/environment.json; caducidad viva 2/1/2027. EUR, multimoneda desactivada, Developer Edition, Quotes habilitado, instancia API 68 y fuentes 66.

La inspección previa solo encuentra automatizaciones propias con prefijo técnico P10_ activas. La consulta UserLicense devuelve dos licencias Salesforce y dos ocupadas. Los actores son los existentes y se alternan con restauración de la actividad inicial en finally, sin desactivar identidades ajenas.

## Comandos y resultados

| Comando | Resultado real |
| --- | --- |
| `node scripts/verify-environment.cjs` | Destino, procedencia y tres actores comprobados |
| `npm test` | 7 comprobaciones locales aprobadas |
| `npm run convert` | Conversión correcta desde manifest/package.xml |
| `node scripts/deploy.cjs` | Despliegue Succeeded; 22 pruebas Apex, cero fallos, sin advertencias |
| `node scripts/acceptance.cjs` | 19 comprobaciones comerciales aprobadas el 4/12, incluidas las dos carreras anteriores |
| `node scripts/actors.cjs` | 7 comprobaciones aprobadas; responsable y catálogo distintos; actividad restaurada |
| `node scripts/review-acceptance.cjs` | 39 comprobaciones registradas aprobadas; actores y catálogo restaurados |

Cobertura del despliegue final: 341 de 345 líneas ejecutables, 98,84 %. Suite inicial de 12 pruebas conservada y 10 métodos de revisión añadidos. Las pruebas Apex se ejecutan solamente en el destino identificado; XML y conversión no sustituyen compilación ni operaciones API.

## Matriz de aceptación

| Criterio | Comprobación |
| --- | --- |
| Recorrido completo | Apex: envío, decisión con otra identidad, consulta, sucesor editable y nuevo envío; origen y Opportunity intactos |
| Envío inválido | Apex: presupuesto sin líneas, diferencias y entrada inactiva; regresión de disponibilidad/lista incompatible, descuento y justificación |
| Ámbito | Apex: consulta/decisión sin acceso y envío por otro comercial; responsable sin función comercial |
| Identidad distinta | Apex: autoaprobación y autorrechazo con P10_Commercial y P10_Supervisor acumulados |
| Inmutabilidad | Apex: bandera de escritura de borrador no permite editar cabecera/línea enviada; recibos inalterables y no eliminables; regresiones de restauración y cambio de padre |
| Contenido íntegro | Apex: descripción Product2 de 4000 caracteres copiada y recuperada exactamente, junto con cabecera e importes precisos; catálogo posterior no modifica hash ni total |
| Nueva revisión | Apex: precios actuales, origen y decisión intactos; producto indisponible no crea copia parcial; un sucesor por origen |
| Replay y clave | Apex: misma solicitud devuelve resultado original tras transición; otra huella con la misma clave se rechaza; nueva decisión incompatible se rechaza |
| Versiones | Apex y API inicial: lectura antigua no sobrescribe otra; nueva revisión conserva revisión propia |
| Fallo intermedio | Apex: envío, decisión y copia fallidos revierten estado, identidad, versión, registros y recibo |
| Lotes | Apex: 200 presupuestos con transición/decisión directa rechazados y 200 recibos directos rechazados; se mantiene regresión de 200 líneas. No acredita API masiva permitida |
| Regresión monetaria | Suite inicial: base 47,976, presentación 47,98 frente a suma de líneas 47,97; empate 0,045 → 0,05 |
| Entorno | Local: IDs, registro activo y caducidad; API: comprobación de discrepancia antes de cualquier petición mutante |

Las denegaciones API pueden producirse por CRUD/FLS, acceso a clase o guard. Las pruebas DML de Apex comprueban además los guards y las capacidades internas, sin atribuir a los triggers rechazos que ya realiza la plataforma por permisos.

## Permisos y contextos

P10_Commercial: crea/edita contenido propio únicamente en borrador, envía y crea sucesor. P10_Supervisor: consulta por compartición y decide con P10_Review; no edita generalmente Quote ni sus líneas. P10_CatalogAdmin mantiene catálogo sin acceso al servicio comercial. P10_Installer permite sembrado y lectura diagnóstica, sin P10_Review.

El servicio usa with sharing y lecturas USER_MODE. Los bloqueos técnicos se obtienen después de autorizar, primero Opportunity y después Quote. La decisión escribe mediante una clase privada without sharing con permiso, capacidad por registro y lista fija de campos, tras verificar acceso de lectura y separación de identidad. Esta operación acotada permite decidir con compartición de lectura sin ampliar permisos generales. Los guards permanecen activos para todas las entradas.

## Carreras reales y API de revisión

La ejecución final registra 39 comprobaciones positivas y negativas. Incluye envío inválido por diferencias e inactividad, replay tras transición y clave con otro contenido; congelación de cabecera y líneas, inserción y eliminación directas; intento de alterar/borrar recibos con cuenta técnica; ausencia de permiso de decisión del comercial y cuenta técnica; autoaprobación/autorrechazo con permisos acumulados; consulta de contenido tras cambiar el catálogo; responsable obsoleto o sin motivo; ámbito ajeno; decisión final incompatible; sucesor sin producto disponible; sucesor editable enviado de nuevo; creación desde rechazo; catálogo sin acceso a la clase. Al finalizar quedan restaurados catálogo y actividad inicial de los actores.

Las solicitudes se lanzan con Promise.all desde conexiones independientes preparadas antes de iniciar cada carrera, con versión esperada común. Las respuestas individuales y estado persistido se conservan en .local/review-acceptance.json. Las funciones se alternan sucesivamente; no se simula concurrencia mediante una secuencia manual A/B.

| Carrera del 4/12/2026, Europe/Madrid | Respuestas y estado final |
| --- | --- |
| Edición contra envío, 13:04:40–13:04:42 | Envío confirmado; edición rechazada por información obsoleta. Versión 2, cantidad 2 y total enviado 200 EUR, coincidentes con el contenido validado |
| Aprobación contra rechazo, 13:05:36–13:05:38 | Aprobación confirmada; rechazo obsoleto. Versión 3, total histórico 200 EUR, identidad y motivo de la petición ganadora y hash conservado |
| Creación de sucesor, 13:06:01–13:06:06 | Ambas solicitudes correctas devuelven el mismo registro. Un sucesor, versión inicial 1 y total actual 250 EUR; origen y decisión intactos, Opportunity conserva 200 EUR |

La regresión inicial repite el 4/12 las carreras de solicitudes idénticas y de claves competidoras: en la primera ambas devuelven versión 4 con una única línea de cantidad 2; en la segunda solo una guarda, queda versión 5 y cantidad 3 según la petición ganadora. Estos fixtures son distintos del ejemplo visual de 230 EUR.

Las comprobaciones de discrepancia de entorno cambian el ID privado por uno sintético antes de intentar una actualización. La vinculación lo rechaza y el precio permanece en 100 EUR; el archivo privado se restaura con sus bytes originales. Las pruebas locales complementan esa comprobación con ID de registro/organización incorrectos y registro inactivo/caducado.

## Interfaz

Se ha demostrado en Chrome conectado, con funciones sucesivas e identidades distintas:

1. Responsable consulta borrador de otro propietario y solo dispone de Consultar.
2. Comercial envía el borrador de 230 EUR a revisión; no se exige confirmación de catálogo. Tras enviar desaparecen las acciones de edición y solo quedan consultas.
3. La consulta completa muestra cabecera, líneas, descripciones históricas, solicitante, fecha y versión sometida.
4. La lista P10 Pendientes de revisión muestra estado, importe, solicitante, fecha, revisión, origen y Abrir P10. Su enlace abre el Flow correcto.
5. Responsable dispone de Aprobar propuesta revisada y Rechazar propuesta revisada. Aprobar abre una pantalla de motivo obligatorio, sin confirmación de catálogo ni edición de líneas. La operación confirma Aprobado en versión 4.
6. Tras cambiar A a 125, la consulta mantiene el precio enviado 100, total 230, contenido y motivo de decisión. No reconstruye la revisión a partir del catálogo actual.
7. Comercial crea y abre un sucesor en borrador, revisión 2 y total 275. Se muestra diferencia 100 → 125 y enlace al origen aprobado.
8. Solo REFRESH abre la pantalla de confirmación de catálogo. Se comprueba su checkbox y se vuelve atrás sin ejecutar actualización. SAVE_LINE abre datos de producto, cantidad, descuento y motivo.
9. La edición de A de 2 a 3 unidades al 10 % confirma total 387,50 y versión 2. Un nuevo envío confirma En revisión, versión 3, sin heredar decisión anterior.
10. La navegación al origen conserva Aprobado, 230 EUR, versión 4 y motivo; muestra enlace al sucesor. La verificación API final confirma Opportunity en 250, catálogo restaurado a 100 y actividad inicial restaurada.

Los literales de interfaz anteriores conservan lo observado el 4/12/2026 y se han contrastado con el [documento original de 21279c9](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/blob/21279c9f5c85bd9c12b389dd253ebc784dbc9b7e/docs/evidence/delivery-2.md). Las etiquetas actuales se verifican en fuentes y no se atribuyen a aquella demostración.

| Literal observado entonces | Etiqueta actual en las fuentes |
| --- | --- |
| P10 Pendientes de revisión | [Pendientes de revisión](../../force-app/main/default/objects/Quote/listViews/P10_Pending.listView-meta.xml) |
| Abrir P10 | [Abrir espacio comercial](../../force-app/main/default/objects/Quote/fields/P10_Workspace__c.field-meta.xml) |

La primera demostración detectó una fórmula de selección de acción no resuelta correctamente. La denegación del servidor dejó el borrador intacto. Se reemplazó por Decision/Assignment después de la pantalla inicial y pantallas específicas de datos; se volvió a desplegar por manifiesto y a ejecutar las 22 pruebas Apex. El recorrido anterior se comprobó sobre esa versión corregida.

La comprobación de UI utiliza DOM, formularios y capturas de accesibilidad. La ventana informa visibilidad oculta; no se afirma prueba de puntero en primer plano. Las interacciones del Flow se ejecutan en la ventana conectada; las siguientes sesiones deben conservar esa ventana. No se capturan formularios de seguridad con valores introducidos. La aprobación está demostrada por UI; el rechazo y la creación desde un origen rechazado están comprobados por Apex/API.

Las acciones rápidas están desplegadas, pero no se ha configurado su colocación en diseños estándar. Las listas y los enlaces del Flow proporcionan el acceso funcional probado. La V1 sigue abierta.

## Archivos de evidencia y límites

- .local/deploy-delivery-2.json: despliegue y 22 resultados Apex, cobertura y ausencia de advertencias.
- .local/acceptance.json y .local/actors.json: nuevas regresiones del 4/12/2026.
- .local/history-2026-12-03: copia privada de resultados API anteriores antes de sobrescribir sus nombres de trabajo.
- .local/inspection-delivery-2.json y status-inspection-delivery-2.json: inspección previa y estados activos.
- .local/review-acceptance.json: 39 comprobaciones aprobadas, solicitudes concurrentes y estado final; restauración de actores y catálogo confirmada.
- .local/ui-review-supervisor-draft.json, ui-review-submit.json y ui-review-commercial-history.json: consulta restringida, envío y contenido enviado.
- .local/ui-review-pending-list.json, ui-review-approve.json y ui-review-decision-history.json: pendientes, aprobación con motivo y consulta tras cambio de catálogo.
- .local/ui-review-successor.json, ui-review-action-details.json y ui-review-successor-edited-submit.json: origen, precios actuales, confirmación específica, edición y nuevo envío.
- .local/ui-review-linked-versions.json y final-proof-delivery-2.json: navegación entre versiones y comprobación final persistida de importes, estados, identidades y restauración.
- .local/browser-delivery-2: copias privadas de capturas y registros auxiliares del conector correspondientes a esta sesión.

La revisión editorial cubre archivos propios afectados, instrucciones, documentación, scripts, metadatos y propuestas de cambios. No modifica historial, dependencias legítimas ni materiales externos. No se publica portfolio, CV ni redes.

Esta fase no cierra la V1. La aceptación comercial y la aplicación a Opportunity requieren una fase posterior con controles de versión, disponibilidad, autorización, idempotencia y trazabilidad de aplicación. No se implementan facturación, firma ni comunicaciones.
