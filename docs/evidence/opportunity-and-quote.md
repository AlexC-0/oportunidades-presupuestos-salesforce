# Evidencia de oportunidad y presupuesto

Fecha: 3 de diciembre de 2026. Destino exclusivo p10-dev, contrastado de nuevo contra el registro ScratchOrgInfo del Dev Hub antes del cierre. Caducidad: 2 de enero de 2027. Identidades, IDs y logs se conservan exclusivamente en .local.

## Inspección y separación

CLI 2.158.7, Node.js 24.13.0 y npm 11.6.2. Antes de crear el entorno comercial, el Dev Hub tenía dos plazas scratch activas y seis creaciones diarias disponibles. Solo se utiliza como infraestructura de aprovisionamiento: no se reutiliza ninguna organización ni configuración comercial ajena.

El entorno es Developer Edition, API 68.0, moneda EUR y multimoneda desactivada. Componentes fijados en API 66.0. Quotes y los siete objetos estándar se comprobaron con describe. No había triggers activos ni Flows activos que interfiriesen antes de instalar. Opportunity.sharingModel es Private.

El repositorio local se inicializó sin remoto ni commits.

## Ejecución reproducible

- `sf org create scratch --target-dev-hub <dev-hub-verificado> --definition-file config/project-scratch-def.json --alias p10-dev --duration-days 30 --wait 10`.
- Consultas Organization y ScratchOrgInfo con destinos explícitos; consulta de UserLicense, describe de objetos e inspección de automatizaciones.
- `npm test`: cuatro comprobaciones de XML, integridad del manifiesto, exclusión de datos privados y documentación mínima.
- `npm run convert`: conversión correcta desde manifest/package.xml, separada de compilación y ejecución.
- `sf project deploy start --manifest manifest/package.xml --target-org p10-dev --test-level RunSpecifiedTests --tests P10_CommercialServiceTest --wait 10`: despliegue y pruebas reales en la organización aislada.
- `node scripts/seed.cjs`, dos ejecuciones: seis productos y seis entradas en ambas.
- `node scripts/acceptance.cjs`: 19 comprobaciones con el comercial mínimo autenticado.
- `node scripts/actors.cjs`: siete comprobaciones con responsable y catálogo distintos de la cuenta técnica; ejecución sucesiva por límite de licencias.

Suite final: 12 pruebas Apex, cero fallos y cobertura conjunta 98,15 % (159 de 162 líneas ejecutables).

## Matriz funcional y negativa

| Criterio | Evidencia y resultado |
| --- | --- |
| Recorrido completo | Apex, API y Flow en Chrome: oportunidad con A × 2 y B × 1; Quote vinculado con copia independiente |
| Importes | Quote 230 EUR tras descuento 10 % en A; oportunidad mantiene 250 EUR |
| Precisión y empates | Apex: 47,976 sin redondear; total mostrado 47,98; líneas visibles 47,97. Empate 0,045 mostrado como 0,05 |
| Cantidades y descuentos | Apex/API: cero, fracciones, negativos, más de 20 % y precisión inválida rechazados |
| Justificación | Apex/API/Flow: más de 10 % sin motivo rechazado; motivo válido admitido |
| Disponibilidad e incompatibilidad | Apex: producto, entrada y lista inactivos, precio no positivo y lista incompatible rechazados |
| Campos protegidos | Apex/API: precio directo, estado futuro, versión técnica y sincronización rechazados |
| Independencia | API/Apex: editar el borrador no cambia productos ni Amount de Opportunity |
| Cambio de catálogo | Precio original se conserva; lectura detecta diferencias; REFRESH exige confirmación, huella y versión vigentes |
| Actualización visual de precios | Chrome: diferencias 100 → 120 confirmadas, total 230 → 266; catálogo y borrador restaurados explícitamente a 100 y 230 |
| Repetición | Apex/API: mismo contenido devuelve respuesta original sin duplicar; mismo identificador con otro contenido se rechaza |
| Pantallas A/B | Dos pestañas reales: A guarda, B recibe información obsoleta; sin sobrescritura y restauración final del ejemplo a 230 |
| Permisos | Comercial propio y acceso ajeno, responsable de lectura y catálogo sin acceso al servicio; denegaciones efectivas mediante API |
| Estados futuros | Acción no disponible, edición directa Approved y SyncedQuoteId rechazados |
| 200 líneas | Apex: 200 líneas únicas en diez Quotes; escritura directa masiva rechazada sin cambios parciales y dentro de límites |
| Fallo intermedio | Apex: fallo al insertar líneas después de crear Quote revierte presupuesto, versión y solicitud |
| Restauración y cambio de padre | Suite Apex final: restauración, reparentado y retirada de marca gestionada deben rechazarse |
| Sembrado | Reejecución del catálogo sin duplicación; no restablece silenciosamente precios existentes |
| Editorial | Revisión de código, XML, Flows, permisos, instrucciones, documentación, scripts y propuestas de cambios locales |

## Carreras reales

Dos clientes independientes ejecutan peticiones HTTP concurrentes con Promise.all. No se presenta la secuencia A/B de la interfaz como prueba de simultaneidad.

En la carrera de la misma solicitud, ambas respuestas son correctas y devuelven la misma versión. Solo se produce un incremento de versión y queda una línea con cantidad final 2. En la carrera de claves distintas con la misma versión esperada, una operación guarda y la otra se rechaza por obsoleta. La cantidad final se compara con el contenido de la solicitud ganadora.

Última carrera idéntica: 3/12/2026, 18:38:33 (Europe/Madrid). Ambas respuestas devolvieron versión 4 y la cantidad real quedó en 2. La carrera competidora terminó en versión 5 y cantidad 3, coincidentes con la petición ganadora. Este presupuesto es distinto del ejemplo visual de 230 EUR.

Los tiempos, resultados de cada petición y estado final están en .local/acceptance.json. El resumen agregado, sin identidades, queda en .local/delivery-summary.json.

Las nuevas comprobaciones rechazan la creación directa de Opportunity sin marca y de Quote bajo un padre propio fuera del protocolo, sin depender de campos ya bloqueados por FLS. La huella también distingue cambios de 0,00000001 y conserva la equivalencia de ceros finales.

## Actores y denegaciones

Los tres actores usan Minimum Access - Salesforce y conjuntos funcionales diferentes. Responsable pertenece al grupo P10_Supervisors, con lectura del ámbito comercial. Consulta un Quote supervisado y recibe denegación al editar o aprobar. Catálogo modifica y restaura un precio y una descripción ficticios, no puede aprobar ni acceder a P10_CommercialService. Comercial no puede fijar directamente precio, estado ni campos técnicos, ni activar sincronización o consultar un registro ajeno.

Los resultados están en .local/actors.json y .local/acceptance.json. Las pruebas runAs complementan estas operaciones reales, sin sustituirlas. La función comercial queda restaurada al finalizar; no se mantienen tres funciones activas a la vez por falta de licencias.

## Demostración visual y límites

La extensión de Playwright del Chrome ya abierto se reutilizó mediante su conector HTTP local, tras fallar la conexión del conector inicial. No se creó otro navegador. Se comprobaron los formularios y sus resultados mediante DOM y capturas de accesibilidad. La ventana estaba oculta: no se atribuye al resultado una prueba de puntero en primer plano.

Se comprobaron también las listas P10 Mis oportunidades y P10 Mis presupuestos en Lightning, con importes, estado y enlace Abrir P10; el enlace abrió correctamente el Flow protegido. Los resultados están en .local/ui-opportunity-list-ready.json, .local/ui-quote-list.json y .local/ui-list-link.json.

La descripción anterior conserva los literales observados el 3/12/2026 y se ha contrastado con el [documento original de 21279c9](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/blob/21279c9f5c85bd9c12b389dd253ebc784dbc9b7e/docs/evidence/delivery-1.md). La correspondencia siguiente describe las fuentes actuales; no acredita otra demostración en Salesforce.

| Literal observado entonces | Etiqueta actual en las fuentes |
| --- | --- |
| P10 Mis oportunidades | [Mis oportunidades](../../force-app/main/default/objects/Opportunity/listViews/P10_Mine.listView-meta.xml) |
| P10 Mis presupuestos | [Mis presupuestos](../../force-app/main/default/objects/Quote/listViews/P10_Mine.listView-meta.xml) |
| Abrir P10 | [Abrir espacio comercial](../../force-app/main/default/objects/Quote/fields/P10_Workspace__c.field-meta.xml) |

Los resultados de creación, recorrido, errores A/B y actualización confirmada están en .local/ui-journey-result.json, .local/ui-negative-version.json y .local/ui-refresh.json. Se excluyeron los formularios de seguridad de las evidencias; sus valores temporales se renovaron y la captura privada afectada se retiró.

No se ha comprobado visualmente el trabajo de responsable o catálogo, ni se ha añadido la acción rápida a diseños estándar. Sus servicios, permisos y metadatos están comprobados por despliegue y API. El acceso funcional probado utiliza enlaces de las listas y resultados de Flow.

## Incidencias resueltas y alcance pendiente

Se corrigieron metadatos, permisos de lectura estándar del perfil mínimo, ámbito de catálogo y presentación monetaria a partir de compilación, API e interfaz reales. El aprovisionamiento asigna permisos antes de autenticar y clona cabeceras para no heredar una longitud de petición del SDK. La resolución de alias permite reutilizar las identidades existentes.

El seguimiento privado de Salesforce CLI quedó desactivado tras un error en su índice interno de seguimiento. No se modificó el índice Git del proyecto. Los despliegues utilizan siempre el manifiesto explícito. La alternativa de roles se retiró al requerir acceso a objetos fuera del alcance; el grupo propio limita la supervisión a lectura comercial.

Esta fase no implementa revisión, aprobación, aceptación, aplicación final ni auditoría completa de versiones. No se publica remoto, PR, release ni contenido de portfolio. La revisión editorial cubre archivos propios locales; no reescribe historial, dependencias legítimas ni contenido remoto o externo.
