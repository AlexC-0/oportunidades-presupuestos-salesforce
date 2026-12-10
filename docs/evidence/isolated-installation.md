# Evidencia de instalación aislada y validación V1

Fecha: 4 de diciembre de 2026. Referencia inicial local y remota: 7272ee3c78292bc99bffef63db3cffca9a1c74ca, rama main, repositorio oportunidades-presupuestos-salesforce. El árbol inicial estaba limpio. Al registrar este cierre, los cambios de instalación aislada eran locales, sin staging, commit, push ni publicación. Las evidencias anteriores conservan sus resultados y contexto histórico. La publicación posterior y las comprobaciones locales actuales se describen en [STATUS](../STATUS.md).

## Instalación nueva

Se crea p10-validation, adicional a p10-dev. La cuota viva anterior era una plaza libre de tres organizaciones activas y seis creaciones disponibles de seis diarias. La organización nueva usa Developer Edition, EUR sin multimoneda, ES/es, Quotes, Lightning y Opportunity privado. Caducidad contrastada: 3 de enero de 2027. La confianza procede del ID devuelto por la creación, contrastado con identidad SOAP y un registro concreto activo del Dev Hub de procedencia.

Los actores p10-validation-commercial, p10-validation-supervisor y p10-validation-catalog son identidades nuevas de ese destino. Se han contrastado autenticación, IDs y alias. Cuenta técnica y una función ocupan las dos licencias Salesforce disponibles. La actividad se alterna con restauración; no se desactivan usuarios ajenos. El grupo P10_Supervisors recibe únicamente al responsable propio.

La configuración privada nueva se conserva en .local/validation, separada de .local/environment.json y alias originales. provision.cjs realiza el arranque antes de existir una vinculación completa. connect.cjs ordinario conserva las comprobaciones y la prohibición de altas genéricas. environment.cjs rechaza mezcla de entornos e identidades; evidence.cjs impide sacar evidencias de la raíz seleccionada.

La creación inicial del comercial produjo una respuesta parcial tras crear y autenticar la identidad. Se conservó su ID y se completaron postcondiciones comprobables sin duplicarlo. El procedimiento separa creación/autenticación de asignación de permisos y refresca la caché después de comandos externos. Las siguientes identidades se crearon mediante ese procedimiento explícito.

## Correcciones y comprobaciones

- Selección explícita de entorno, alias, archivo de vinculación y raíz de evidencias, con compatibilidad de development.
- Rutas de inspección y de la prueba negativa de vinculación corregidas para no escribir en archivos de otro entorno.
- Sembrado que crea solo productos/entradas ausentes y conserva precios, descripciones y actividad existentes.
- Rechazo explícito previo al DML de la línea 201 y de copia de más de 200 líneas; aplicación revalida el límite independientemente.
- Fechas de consulta en la zona del actor, descuento nativo ausente presentado como cero y nombre de la propuesta vigente. No se alteran hashes ni hechos históricos.
- Pruebas de aislamiento y de argumentos CLI que rechazan separadores y saltos de línea antes de ejecutar procesos.

La suite Apex final desplegada aprueba 38 métodos, cero fallos, sin advertencias: 437/440 líneas ejecutables, 99,32 %. Incluye 200 líneas permitidas, 400 representaciones de evidencia, primera/última página, exceso de líneas anteriores y operaciones ordinarias fuera de límite, además de las regresiones anteriores. El despliegue procede exclusivamente de manifest/package.xml y del usuario técnico comprobado.

## Límite permitido por API

El lote real prepara una oportunidad mediante 200 acciones ordinarias ADD_OPP, sin una API masiva. Copia el presupuesto, modifica el descuento, envía y obtiene aprobación de otra identidad. La aplicación mantiene 200 líneas objetivo y 200 previas, con Amount nativo 3994,002 EUR. Una revisión sucesora aprobada retira 10 líneas, incorpora 10 y modifica cantidad/descuento, conservando 200 líneas y Amount 4025,986 EUR. El caso incluye una base de 47,976 y descripciones extensas recuperadas íntegramente.

Se conservan IDs de las 190 líneas coincidentes y procedencia por línea, la aceptación/hash anteriores y dos aplicaciones. El reintento histórico conserva la sucesora vigente. Cada aplicación conserva 400 filas antes/después, recuperadas en 20 páginas de 20. El exceso se rechaza sin efecto parcial. Esta ejecución permitida se distingue de los lotes denegados y de --prepare-only, que no acredita aplicación.

## Comandos

Con `$env:P10_ENV='validation'` y `$env:P10_EVIDENCE_DIR='delivery-4'`:

```powershell
node scripts/provision.cjs create --dev-hub $p10DevHub
node scripts/provision.cjs install
node scripts/verify-environment.cjs
node scripts/seed.cjs
node scripts/deploy.cjs
node scripts/acceptance.cjs
node scripts/actors.cjs
node scripts/review-acceptance.cjs
node scripts/application-acceptance.cjs
node scripts/limit-acceptance.cjs
```

La guía de instalación especifica requisitos, fases iniciales y recuperación. Los comandos de pruebas se ejecutan sucesivamente cuando alternan actores; las carreras internas usan peticiones HTTP independientes. La conversión local y XML no sustituyen Apex, API ni demostración.

## Evidencias y estado de validación

- .local/delivery-4/original-baseline.json y preflight.json: estado inicial original y capacidad/procedencia.
- .local/validation/provision.json y environment.json: registro de creación y vinculación completa, sin secretos.
- .local/validation/bootstrap-deployment.json: instalación y repetición del manifiesto.
- .local/validation/delivery-4/deployment-final.json: repetición final con las fuentes entregadas, 38 pruebas y cobertura. Se conserva además .local/validation/delivery-4-final/deployment.json, del despliegue anterior con las mismas fuentes.
- .local/validation/delivery-4/limit-acceptance.json: aplicación y sustitución permitidas de 200, importes, procedencia y todas las páginas.
- .local/validation/delivery-4/repetition.json: comprobación de repetición y conservación de cambios.
- .local/validation/delivery-4/acceptance.json, actors.json, review-acceptance.json y application-acceptance.json: regresiones independientes en el destino nuevo.

Validación completada: instalación y repetición aprobadas; regresiones API 19 + 7 + 39 + 37, diez carreras independientes, demostración A–H y preservación original contrastada. Los nueve criterios están aprobados. Se formaliza el cierre técnico de V1 en el árbol local el 4/12/2026, sin commit ni publicación. La [matriz de nueve criterios](acceptance-v1.md) y STATUS recogen el resultado vigente.

El acceso principal utiliza listas y Flows, sin depender de acciones rápidas sin colocación en diseños. La interacción mantiene exclusivamente la pestaña Chrome ya conectada y no guarda enlaces de sesión ni formularios de seguridad cumplimentados. Solo datos ficticios; no hay firma, comunicaciones, facturación, CPQ, Revenue Cloud ni uso productivo.
## Resultado final, interfaz y preservación

La repetición completa vuelve a desplegar las fuentes finales y ejecutar las 38 pruebas. Conserva exactamente identidades, actividad, asignaciones y pertenencia al grupo. Dos sembrados sucesivos mantienen un precio temporal 127, descripción y actividad modificados; la limpieza devuelve los valores iniciales y la comparación final coincide. El catálogo base conserva seis productos y seis entradas; el lote añade 210 productos ficticios y sus 210 entradas identificados sin duplicados.

La interfaz demuestra creación de oportunidad/productos y presupuesto, edición al 10 %, envío y aprobación motivada por otra identidad, aceptación/aplicación 250 → 230 con catálogo a 125, consulta del responsable, sucesora creada a 275 y modificada/revisada/aplicada a 387,50, no aceptación separada con Opportunity a 250, historial y navegación de origen a sucesora. El origen conserva aceptación por 230 y queda histórico. La primera creación inválida muestra el error de datos obligatorios sin registro parcial; en el documento oculto se confirman eventos de cambio de campos para completar el formulario.

Se mantienen una sola pestaña y la ventana ya conectada, sin crear otras. Se navega por las páginas 1–2 de evidencia de 200 y se vuelve al presupuesto; las 20 páginas de cada aplicación se verifican por API y se contrastan con las 400 claves fase/línea nativas, únicas y completas. Se conserva la descripción extensa íntegra, incluido su marcador final. Documento con visibilidad oculta: no acredita puntero en primer plano ni campaña completa de accesibilidad o navegadores.

El selector de catálogo presenta hasta 200 opciones nativas por consulta. La demostración usa los productos base; no acredita selección visual íntegra de un catálogo mayor. Esta limitación se diferencia del límite de 200 líneas aplicadas comprobado por Apex/API. No se añade búsqueda ni otro componente opcional como condición de cierre.

La comprobación persistida final confirma Opportunity a 387,50 con A×3 a 125 y 10 %, más B a 50; su anterior aceptación de 230 permanece inmutable. El fixture No aceptado mantiene dos productos originales, Amount 250, versión 4 y ausencia de aplicación. A vuelve a 100 y activo; comercial activo, responsable/catálogo inactivos. La huella SHA-256 de las 136 fuentes/metadatos y su correspondencia temporal con el despliegue final se conserva en final-proof.json.

p10-dev conserva la configuración privada por SHA-256, los cuatro alias, actividad de actores y hechos iniciales contrastados: 6 productos, 6 entradas, 42 presupuestos y 34 oportunidades. Dieciocho evidencias históricas coinciden por SHA-256 con sus copias anteriores. No se eliminan organizaciones ni credenciales. p10-dev mantiene caducidad 2/1/2027; p10-validation, 3/1/2027.

Evidencias adicionales finales: capabilities-confirmed.json, final-proof.json, summary.json, original-preserved.json, demo-session-proof.json y los archivos ui-*.json. Las recuperaciones y registros auxiliares permanecen privados. La revisión editorial contextual cubre archivos propios actuales, instrucciones, documentación, comentarios, interfaz, metadatos, nombres, plantillas/automatizaciones existentes y propuestas. No se reescriben historial ni materiales externos; se conservan créditos legítimos e identificadores necesarios.

No quedan bloqueos ni defectos impeditivos dentro del alcance. El cierre técnico es local y no equivale a commit, publicación, CI ni despliegue público. La ficha profesional es un material local descriptivo; no se modifican perfiles profesionales ni se publican materiales.
## Carreras de la ejecución final

Todas se ejecutan el 4/12/2026 en p10-validation mediante peticiones HTTP conjuntas de conexiones independientes. Las solicitudes, respuestas y consultas finales completas se conservan en los tres archivos API indicados. Los resultados siguientes describen el orden observado, no un ganador garantizado.

| Carrera | Resultado persistido observado | Archivo |
| --- | --- | --- |
| Edición idéntica repetida | Ambas correctas, una modificación; versión 4, cantidad final 2 | acceptance.json |
| Ediciones con misma versión esperada | Una correcta y otra obsoleta; versión 5, cantidad final 3 | acceptance.json |
| Edición frente a envío | Envío correcto, edición obsoleta; una revisión enviada íntegra | review-acceptance.json |
| Aprobación frente a rechazo | Una decisión final correcta, la otra obsoleta | review-acceptance.json |
| Creación simultánea de sucesora | Ambas respuestas correctas, una sola sucesora | review-acceptance.json |
| Aceptaciones idénticas | Ambas correctas, misma aplicación; Amount 230 | application-acceptance.json |
| Aceptación frente a no aceptación | Gana no aceptación; aceptación rechazada, Amount 250 sin aplicación | application-acceptance.json |
| Propuestas aprobadas competidoras | Una aplicada y otra obsoleta; una vigente, Amount 230 | application-acceptance.json |
| Aplicación frente a edición admitida | Gana aplicación; edición obsoleta, Amount 230 | application-acceptance.json |
| Aplicación frente a disponibilidad | Gana desactivación; aplicación rechazada sin efectos, Amount 250; entrada restaurada después | application-acceptance.json |

No se extrapola disponibilidad permanente del catálogo ni ausencia universal de contención de bloqueos. Los intentos previos de preparación del lote se conservan en previousAttempts; la ejecución final permitida y su consulta íntegra están aprobadas.
