# Evidencia de aplicación del presupuesto

Fecha: 4 de diciembre de 2026. Resultado comercial y aplicación transaccional. Las evidencias de [oportunidad y presupuesto](opportunity-and-quote.md) y [revisión comercial](commercial-review.md) conservan sus resultados históricos. Respuestas, IDs, identidades y estados privados se conservan en .local, fuera de Git; no se guardan enlaces de sesión.

## Repositorio y entorno

Ruta `oportunidades-presupuestos-salesforce`, rama main, remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.git. Referencia inicial local y remota contrastada: ea0515ad69959233361a26bd637b5451a3353c59. La implementación posterior permanece local, sin staging, commit, push, PR ni publicación. .forceignore se conserva sin cambios.

p10-dev se contrasta mediante identidad SOAP, ID de organización/cuenta técnica, Dev Hub de procedencia, registro exacto activo de ScratchOrgInfo y caducidad 2/1/2027. Los tres actores existentes se contrastan con sus IDs autenticados y registros User. Solo se encuentran automatizaciones propias con prefijo técnico P10_ relevantes. Developer Edition, EUR, multimoneda desactivada, Quotes habilitado, instancia 68 y fuentes 66. Dos licencias Salesforce y dos ocupadas obligan a alternar funciones; no se presenta esa alternancia como concurrencia.

## Comandos y resultados

| Comando | Resultado |
| --- | --- |
| `node scripts/verify-environment.cjs` | Destino, procedencia, caducidad y tres actores comprobados |
| `npm test` | 7 comprobaciones locales aprobadas |
| `npm run convert` | Conversión correcta de manifest/package.xml |
| `node scripts/deploy.cjs` | Succeeded; 36 pruebas Apex, cero fallos y sin advertencias |
| `node scripts/acceptance.cjs` | Regresión: 19 comprobaciones comerciales aprobadas |
| `node scripts/actors.cjs` | Regresión: 7 comprobaciones de funciones aprobadas |
| `node scripts/review-acceptance.cjs` | Regresión: 39 comprobaciones aprobadas, incluidas tres carreras |
| `node scripts/application-acceptance.cjs` | 37 comprobaciones registradas aprobadas; cinco carreras HTTP reales |

Antes de las cuatro pruebas API se fija `$env:P10_EVIDENCE_DIR='delivery-3'`. Se ejecutan sucesivamente; no se solapan sesiones que alternan actores. Cobertura final: 435/438 líneas ejecutables, 99,32 %. Las 22 pruebas anteriores se mantienen y se añaden 14 métodos de aplicación. Compilación, Apex y operaciones API se ejecutan solamente en el destino contrastado; XML y conversión no los sustituyen.

## Matriz de los 22 criterios

| Criterio | Validación ejecutada |
| --- | --- |
| 1. Recorrido e identidades | Apex/API e interfaz: aprobación del responsable y aceptación del comercial propietario, identidades distintas |
| 2. Ejemplo 250 → 230 | Apex/API/interfaz; líneas persistidas A×2 a 100, descuento 10 %, neto 180; B×1 a 50, descuento 0 %, neto 50 |
| 3. Catálogo posterior | API e interfaz con A a 125; aplica precio aprobado 100; catálogo restaurado después |
| 4. Precisión | Prueba monetaria nativa con rollback y Apex/API persistidos: tres bases 15,992, Amount 47,976; regresión anterior de redondeos |
| 5. No aceptación | Apex/API/interfaz: aprobación conservada, sin aplicación ni cambios en productos, Amount o versión de Opportunity |
| 6. Estados y destino | Apex/API: borrador, pendiente, rechazado, resultado terminal; Apex: destino incorrecto, oportunidad cerrada y caducidad |
| 7. Disponibilidad | Apex: producto, entrada y lista inactivos, sin efectos parciales; compatibilidad de libro, moneda, impuestos, gastos y calendarios comprobada en servidor |
| 8. Permisos y ámbito | Apex/API: propietario autorizado; responsable lector, ámbito ajeno rechazado, catálogo sin clase y cuenta técnica sin autoridad de negocio |
| 9. Contenido revisado | Hash, productos, decisión y motivo anteriores conservados después de resultado y sustitución; protección anterior regresada |
| 10. Resultado y evidencia | API rechaza edición de resultado, referencia y Amount por FLS; Apex prueba guards y capacidades acotadas; evidencia inmutable incluso para cuenta técnica |
| 11. Reintento | Misma solicitud devuelve aplicación original, sin nuevos productos, eventos ni efectos |
| 12. Clave distinta | Reutilizar la misma clave con otro motivo/contenido se rechaza |
| 13. Confirmación obsoleta | Apex: versiones de ambos registros, referencia vigente, digest, confirmación y destino; carreras API rechazan información obsoleta |
| 14. Sustitución | Apex y API: sucesora aprobada cambia la vigente, retira B e incorpora C; versión anterior conserva aceptación, revisión y evidencia |
| 15. Recibo histórico | API tras sustitución: respuesta histórica y referencia vigente consultada ahora; no restaura el presupuesto anterior |
| 16. Edición y descuento | ADD_OPP y CREATE_QUOTE bloqueados tras aplicar; reintento legítimo anterior permitido sin duplicar; sucesor conserva descuento, borrador puede retirar una línea mediante acción exacta |
| 17. Reversión | Apex inyecta fallo después de mutar líneas y antes de recibo; revierte productos, resultado, evidencia, versiones, referencias y recibo |
| 18. Lote real | Apex: 50 líneas aplicadas, 100 evidencias antes/después recuperadas en cinco páginas; 50 cambios contradictorios rechazados; se mantienen lotes anteriores de 200 |
| 19. Concurrencia | Cinco carreras HTTP con conexiones independientes, respuestas y estado persistido final en evidencia privada |
| 20. Regresión | 22 pruebas Apex anteriores y 19 comerciales, 7 funciones y 39 revisión API aprobadas |
| 21. Demostración | Misma pestaña conectada: comercial confirma aceptación y no aceptación; responsable consulta aprobación, resultado, evidencia y lista de resultados |
| 22. Editorial | Fuentes, metadatos, permisos, scripts, instrucciones y documentación afectados revisados con redacción técnica neutral |

Las denegaciones API se atribuyen al mecanismo efectivo: acceso a clase, CRUD/FLS, ámbito o guard. Las pruebas Apex de DML comprueban además los guards sin adjudicarles rechazos previos de la plataforma. Los fallos inyectados existen solo como opciones privadas de prueba; no son parámetros de la API operativa.

## Dinero, atomicidad y sustitución

Se concede lectura mínima del descuento nativo de OpportunityLineItem; su presencia en FieldDefinition no bastaba para afirmar acceso. Una prueba Apex nativa con savepoint y rollback confirmó la escritura de Quantity, UnitPrice bruto y Discount y la agregación estándar. No se escribe TotalPrice a la vez ni se calcula un precio neto redondeado. La autoridad es el contenido aprobado, conservado por hash; disponibilidad activa y compatibilidad se revalidan independientemente del precio actual.

PREVIEW_APPLY devuelve productos anteriores y resultantes, incorporaciones, retiradas y cambios de cantidad, precio y descuento. ACCEPT_AND_APPLY exige motivo ficticio, confirmación, versiones de Quote y Opportunity, referencia vigente y digest. La operación bloquea Opportunity antes de Quote y luego Pricebook2, Product2 y PricebookEntry necesarios. Comprueba en servidor propietario, función, acceso USER_MODE, aprobación, integridad, estado, caducidad, libro, EUR sin multimoneda, ausencia de sincronización, impuestos, gastos y calendarios. Tras el DML contrasta líneas y Amount nativos y conserva la etapa.

La misma transacción persiste resultado, aplicación, representación íntegra anterior/posterior, procedencia por línea, referencia vigente, versiones y recibo. Los valores canónicos de evidencia conservan precisión y descripciones completas; no dependen de recuperar líneas borradas. Quote.Status, revisor, fecha, motivo y huella de aprobación permanecen intactos. Una fórmula distingue vigencia de aceptación histórica sin reescribir los presupuestos anteriores; otra presenta el resultado previo vacío como Pendiente sin inventar hechos.

La sustitución API deja Amount 244,99: A×2 a 125 con 10 % = 225 más C a 19,99; retira B. El origen permanece aceptado por 230 con su evidencia original. La sucesora está aprobada por otra identidad. Se devuelve el recibo original como histórico junto a la referencia actual; no se ejecuta una nueva aplicación. Los servicios mantienen una acción por transacción.

## Permisos y entradas alternativas

Comercial necesita P10_Sell y propiedad tanto de Quote como de Opportunity para registrar resultado. Responsable tiene lectura supervisada y P10_Review para la revisión interna, sin permisos generales de edición de Quote/QuoteLineItem ni aceptación comercial. Catálogo mantiene sus objetos sin acceso a las acciones comerciales. P10_Installer permite lectura diagnóstica y catálogo, sin P10_Sell/P10_Review. La actividad original se restaura en finally; no se crean identidades ni se desactivan usuarios ajenos.

Lecturas USER_MODE preceden a bloqueos y escrituras técnicas SYSTEM_MODE de alcance fijo. Los permisos privados vinculan registros y campos exactos calculados para una operación; la bandera antigua no permite borrar genéricamente ni cambiar resultado, vigencia o procedencia. Se protegen líneas aplicadas, Amount, sincronización, resultados, eventos, representaciones e idempotencia. REMOVE_LINE solo retira una línea de borrador propietario dentro del protocolo de versión/clave; no permite eliminar evidencia ni contenido revisado.

## Cinco carreras nuevas

Horas siguientes en UTC; las respuestas completas, solicitudes y consultas finales están en application-acceptance.json. Cada par se lanza conjuntamente mediante Promise.all y clientes independientes.

| Carrera | Intervalo del 4/12/2026 | Respuestas y estado final |
| --- | --- | --- |
| Dos aceptaciones idénticas | 13:46:07.383–13:46:09.345 | Ambas correctas, mismo evento, una aplicación; Amount 230, versión Opportunity 5 |
| Aceptación frente a no aceptación | 13:46:15.017–13:46:16.296 | Gana no aceptación; aceptación rechazada por resultado definitivo; Amount 250, versión 4, sin aplicación |
| Dos propuestas aprobadas | 13:46:19.666–13:46:21.705 | Una aplicada y otra rechazada por pantalla obsoleta; Amount 230, versión 6, una vigente |
| Aplicación frente a ADD_OPP admitido inicialmente | 13:46:24.239–13:46:25.839 | Gana aplicación; edición rechazada; Amount 230, versión 5 |
| Aplicación frente a desactivar entrada | 13:46:28.406–13:46:30.332 | Ambas correctas, aplicación anterior a desactivación; Amount 230, versión 5; entrada restaurada después |

Los bloqueos de catálogo protegen la disponibilidad durante la aplicación. No impiden una desactivación posterior ni revierten hechos históricos por cambios posteriores. Estos resultados describen el orden realmente observado, no garantizan que siempre gane la misma solicitud. Las carreras anteriores de revisión permanecen diferenciadas en review-acceptance.json.

## Interfaz demostrada y límites

En la pestaña Chrome ya conectada se preparan fixtures independientes, se previsualiza 250 → 230, se confirma con motivo ficticio y se consulta resultado/evidencia. La oportunidad muestra precios brutos, descuentos, netos y enlace a la vigente; su menú ya no ofrece añadir productos ni crear un presupuesto contradictorio. Otro fixture registra No aceptado y conserva Opportunity a 250. Responsable consulta los mismos hechos con menú de lectura, sin aceptar ni registrar resultados, y abre P10 Resultados comerciales con columnas separadas de estado interno, resultado, importe, identidad, fecha y vigencia. Se comprueba acceso a P10 Aprobados pendientes de resultado.

Los nombres anteriores son los observados el 4/12/2026, contrastados con el [documento original de 21279c9](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/blob/21279c9f5c85bd9c12b389dd253ebc784dbc9b7e/docs/evidence/delivery-3.md). La correspondencia siguiente informa de las fuentes actuales, sin repetir ni actualizar retroactivamente la demostración histórica.

| Literal observado entonces | Etiqueta actual en las fuentes |
| --- | --- |
| P10 Resultados comerciales | [Resultados comerciales](../../force-app/main/default/objects/Quote/listViews/P10_Results.listView-meta.xml) |
| P10 Aprobados pendientes de resultado | [Aprobados pendientes de resultado](../../force-app/main/default/objects/Quote/listViews/P10_OutcomePending.listView-meta.xml) |

Se abre P10_ApplicationHistory con cuatro filas y enlace de retorno. La navegación completa de cinco páginas y 100 filas del lote se acredita por Apex; no se atribuye esa paginación completa a la demostración visual. La sustitución se acredita por Apex/API. La interacción utiliza DOM, formularios y accesibilidad; documento con visibilidad oculta no acredita puntero en primer plano. Se mantienen las seis pestañas preexistentes, sin crear otra ventana ni pestaña.

Actores y catálogo se restauran: comercial activo, responsable/catálogo inactivos y A activo a 100. Las demostraciones anteriores permanecen intactas. Límite operativo: una acción por transacción, 200 líneas objetivo y 200 previas, páginas de evidencia de 20; EUR y lista estándar. No se habilitan multimoneda, impuestos, gastos, calendarios, sincronización, firma, facturación ni comunicaciones. Las acciones rápidas requieren todavía colocación en diseños estándar; listas y Flow son el acceso comprobado.

## Archivos de evidencia

- .local/deploy-delivery-3.json: despliegue final, pruebas y cobertura.
- .local/monetary-probe-delivery-3.json: prueba nativa con rollback.
- .local/delivery-3/acceptance.json, actors.json y review-acceptance.json: nuevas ejecuciones de las regresiones, sin sustituir sus evidencias anteriores.
- .local/delivery-3/application-acceptance.json: 37 comprobaciones, cinco carreras, sustitución y precisión persistida.
- .local/delivery-3/ui-commercial-*.json, ui-supervisor-*.json y ui-final-state.json: pantallas y comprobación persistida de fixtures visuales nuevos.
- .local/delivery-3/final-proof.json y summary.json: estado final, catálogo y actores restaurados; conservación de fixtures anteriores y coincidencia SHA-256 de 18 evidencias previas.
- .local/history-delivery-2: copia privada adicional de resultados previos; los originales se conservan.

La revisión editorial cubre los materiales actuales accesibles del proyecto; los documentos históricos conservan su contexto, y el historial Git y los materiales externos no se reescriben.

No quedan bloqueos técnicos del alcance. La V1 continúa abierta: revisión final de instalación en otro entorno aislado y cierre posteriores. Este despliegue reutiliza el entorno comercial contrastado y no acredita una instalación nueva desde cero.
