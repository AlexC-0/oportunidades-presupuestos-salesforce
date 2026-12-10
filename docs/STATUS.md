# Estado de la gestión comercial

## Cierre técnico del 4 de diciembre de 2026

Fecha histórica de comprobación: 4 de diciembre de 2026. Carpeta `oportunidades-presupuestos-salesforce`, rama main y remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.git. Referencia inicial de aquella comprobación: 7272ee3c78292bc99bffef63db3cffca9a1c74ca; árbol inicial limpio. Los resultados siguientes corresponden al cierre técnico y a sus evidencias originales.

La instalación adicional p10-validation se ha creado desde cero y contrastado por ID devuelto, identidad SOAP y registro concreto activo del Dev Hub. Caduca el 3 de enero de 2027. Developer Edition, EUR sin multimoneda, ES/es, Quotes, lista estándar y Opportunity privado. Tiene actores propios, autenticaciones nuevas, permisos mínimos y grupo de supervisión. No copia datos, identidades ni vinculación privada de p10-dev.

El arranque se automatiza separadamente en provision.cjs. Solo después de comprobar organización, actores, permisos y grupo crea la vinculación ordinaria completa. P10_ENV selecciona development o validation con alias/raíces distintos. connect.cjs conserva autorización por identidad y procedencia y la restricción de mutaciones User. Las evidencias nuevas están en .local/validation; .local/environment.json y alias originales se conservan.

| Comprobación histórica en p10-validation | Resultado del 4/12/2026 |
| --- | --- |
| Pruebas locales | 10 aprobadas: identidad, procedencia, caducidad, aislamiento, CLI, XML, manifiesto y documentación |
| Conversión | Correcta desde manifest/package.xml; no sustituye compilación |
| Compilación/despliegue final | Succeeded, destino técnico explícito y verificado |
| Apex | 38 aprobadas, cero fallos, sin advertencias; 437/440 líneas ejecutables, 99,32 % |
| Instalación repetida | Aprobada; mismos actores, actividad, asignaciones, pertenencia al grupo y catálogo |
| Cambios temporales del catálogo y sembrado | Precio 127, descripción y actividad modificados conservados por repetición; restauración posterior comprobada |
| Límite permitido por API | Aplicación 200 y sustitución 200; 10 retiradas, 10 incorporaciones, modificaciones y evidencia íntegra |
| Paginación completa por API | 400 filas en 20 páginas por aplicación, dos aplicaciones; descripciones extensas y precisión recuperadas |
| Regresión comercial API | 19 comprobaciones aprobadas, incluidas sus dos carreras HTTP |
| Regresión de funciones API | 7 comprobaciones aprobadas |
| Regresión de revisión API | 39 comprobaciones aprobadas, incluidas tres carreras HTTP |
| Regresión de aplicación API | 37 comprobaciones aprobadas, incluidas cinco carreras HTTP |
| Demostración A–H | Completada con actores nuevos en la misma pestaña; creación, revisión, aplicación, sustitución, no aceptación, listas, historial y páginas 1–2 |
| Preservación final de p10-dev | Configuración, alias, actores y hechos comparados intactos: 6 productos/entradas, 42 presupuestos, 34 oportunidades y 18 evidencias históricas |

La aplicación permitida de 200 conserva importes nativos 3994,002 EUR; la sustitución queda en 4025,986 EUR e incluye una base 47,976. Se conservan las 190 líneas coincidentes, se retiran 10 y se incorporan 10. Dos aplicaciones, 400 representaciones antes/después cada una y recibo histórico que no restaura la anterior. La prueba Apex comprueba además la primera/última página, exceso previo y línea 201 rechazada antes del DML. No se reduce el límite ni se introduce una API masiva.

Las correcciones incluyen parametrización de entorno y rutas privadas, arranque reproducible, conservación de datos de catálogo durante repetición, controles explícitos de 200 líneas y ajustes de consulta: fechas en la zona del actor, descuento ausente presentado como cero y nombre de la vigente. Aprobación y resultado comercial siguen separados; precios aprobados y precisión nativa conservan autoridad; la aceptación/aplicación continúa siendo una sola transacción.

Cuenta técnica y una función ocupan las dos licencias Salesforce. Las funciones se alternan con identidades distintas y restauración en finally. Las carreras internas usan conexiones HTTP independientes; no se atribuye simultaneidad a la alternancia de actores. Listas y Flows constituyen el acceso principal, sin depender de acciones rápidas sin colocación en diseños.

La evidencia actual está en [instalación aislada](evidence/isolated-installation.md) y la [matriz de nueve criterios](evidence/acceptance-v1.md). Las evidencias de oportunidad, revisión y aplicación conservan fecha y contexto históricos. La [ficha técnica profesional](PROFESSIONAL_EVIDENCE.md) describe alcance, tecnologías, decisiones y límites con datos ficticios.

La V1 queda técnicamente cerrada el 4 de diciembre de 2026: los nueve criterios están comprobados en la instalación nueva y no quedan defectos impeditivos dentro del alcance. El cierre técnico precede a su publicación posterior en GitHub, descrita por separado más abajo. Límites de producto: EUR/lista estándar, una acción por transacción, hasta 200 líneas objetivo y previas, páginas de evidencia de 20; sin sincronización, impuestos/gastos/calendarios incompatibles, CPQ, firma, facturación, comunicaciones ni uso productivo.
La demostración crea por interfaz Opportunity a 250 y Quote a 230, obtiene aprobación de otra identidad y acepta/aplica conservando precio aprobado 100 aunque A esté a 125. La sucesora se crea a 275, se modifica y revisa de nuevo y sustituye la vigente por 387,50. El origen permanece aceptado por 230, ahora histórico. Otro fixture queda No aceptado, con Opportunity a 250. Responsable consulta evidencia y listas con menú de lectura. Se navega por origen/sucesora y por páginas 1–2 de la evidencia de 200; las 20 páginas completas de cada aplicación se comprueban por API.

La comprobación final confirma catálogo A activo a 100 y comercial activo, responsable/catálogo inactivos. Las cantidades, precios, descuentos, procedencia, aprobación, hash, etapa e historial persistidos son coherentes. La huella de las 136 fuentes/metadatos del manifiesto se conserva en final-proof.json; ninguna fuente desplegable se modificó después del comienzo del despliegue final correcto.

Diez carreras HTTP independientes en las regresiones: dos comerciales, tres de revisión y cinco de aplicación. En la de disponibilidad de esta ejecución gana la desactivación y la aplicación se rechaza sin efecto parcial; después se restaura la entrada. No se garantiza qué solicitud gana siempre ni disponibilidad permanente tras un commit. La alternancia de actores por licencias es sucesiva.

Límites de validación: DOM, formularios y accesibilidad con documento de visibilidad oculta; no acredita puntero en primer plano ni una campaña completa de accesibilidad/navegadores. El selector declarativo carga hasta 200 opciones nativas por consulta; no se acredita selección visual íntegra de un catálogo mayor. El límite de 200 líneas aplicadas sí está probado por Apex y API. Listas y Flows constituyen el acceso instalado; no se depende de colocar acciones rápidas.

Las caducidades comprobadas en el cierre eran 2/1/2027 para p10-dev y 3/1/2027 para p10-validation. No se ha consultado su disponibilidad viva en esta revisión.

## Publicación posterior al cierre

La referencia publicada del cierre es [21279c9f5c85bd9c12b389dd253ebc784dbc9b7e](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/commit/21279c9f5c85bd9c12b389dd253ebc784dbc9b7e), commit del 4/12/2026 a las 17:26:55 Europe/Madrid. La consulta previa del 10/12/2026 confirmó entonces que main apuntaba a esa referencia. La revisión editorial posterior quedó publicada en [735b8944a457f63cc27286694ec8104f1794423b](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/commit/735b8944a457f63cc27286694ec8104f1794423b), commit del 10/12/2026 a las 13:54:11 Europe/Madrid. Las fechas de commit no determinan la hora de publicación. Estas constataciones no acreditan CI ni un despliegue público.

## Comprobaciones locales del 10 de diciembre de 2026

En la comprobación previa se contrastaron carpeta, rama main, remoto y HEAD con la referencia del cierre. Los directorios entonces sin seguimiento `.playwright-mcp/` y `.vscode/` se conservaron intactos. Aquella revisión modificó fuentes y documentación en local antes de su publicación posterior en 735b894.

| Comprobación local | Resultado del 10/12/2026 |
| --- | --- |
| Node.js y npm | v24.13.0 y 11.6.2 |
| npm ci | Correcto; 185 paquetes instalados, 186 auditados y cero vulnerabilidades notificadas |
| npm test | 22 aprobadas, cero fallos; 10 existentes y 12 focalizadas |
| npm run convert | Se informó como correcto por su código de salida; no se comprobó suficientemente el contenido. La corrección posterior detectó que el comando publicado podía dejar solo package.xml |
| git diff --check | Correcto, sin errores de espacios |
| Contratos declarativos | Coincidencia con la referencia publicada al excluir únicamente textos de presentación; APIs, relaciones, referencias, permisos y lógica conservados |
| Comparación local de servicios y scripts | Cambios acotados a mensajes y nombres nuevos; autorización, bloqueos, claves, versiones, precios, transacción, historial y límite de 200 conservados en las fuentes |
| Datos simulados | Seis productos con claves/precios iniciales; repetición sin duplicados ni cambios de valores mantenidos; entrada ausente completada y casos inválidos rechazados |
| Enlaces y nombres | Guías funcionales, enlaces y anclas locales comprobados; coincidencias restantes clasificadas en NAMING |

La conversión previa usó SF_DISABLE_LOG_FILE=true en el proceso para evitar la escritura del log global de Salesforce CLI, denegada por el entorno local. El lanzador informó avisos de acceso denegado a Get-CimInstance y terminó con código 0; ese resultado no acreditaba un paquete completo. No se modificaron valores predeterminados ni autenticaciones. Los registros de aquella comprobación permanecen privados en .local/editorial-review.

Compilación y despliegue en Salesforce: no se ejecutaron en aquella revisión local. Tampoco se ejecutaron pruebas Apex ni regresiones API, ni se repitió la demostración. Las 38 pruebas Apex y las cifras anteriores siguen siendo resultados históricos del 4/12/2026 en p10-validation. Los textos se verificaron en las fuentes y mediante simulaciones locales.

## Corrección local de conversión, errores y procedencia

La comprobación del 10/12/2026 partió de 735b8944a457f63cc27286694ec8104f1794423b. Se contrastaron carpeta oportunidades-presupuestos-salesforce, rama main y remoto esperado; el árbol estaba inicialmente limpio. Aquella corrección se preparó en local antes de su publicación en [2027c697e77ddbab76482ac3b473150ad241d558](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/commit/2027c697e77ddbab76482ac3b473150ad241d558).

| Comprobación | Resultado observado antes de publicar 2027c697 |
| --- | --- |
| Capturas versionadas | 43 copiadas fuera del repositorio y 43/43 coincidencias SHA-256 comprobadas antes de retirar; las 43 bajas quedaron preparadas para su publicación posterior |
| Exclusión de capturas | Directorio excluido por .gitignore; captura futura ignorada. Se conservaron 36 archivos locales adicionales sin seguimiento |
| Node.js y npm | v24.13.0 y 11.6.2 |
| npm ci | Correcto; 185 paquetes instalados, 186 auditados y cero vulnerabilidades notificadas |
| npm test | 32 aprobadas, cero fallos; incluye errores de los tres Flows, primera petición real con transporte simulado, procedencia de interfaz y fallos de conversión |
| npm run convert desde salida limpia | 55 archivos verificados frente a manifest/package.xml y colocados en .local/mdapi desde una carpeta temporal externa |
| Contenido del paquete | 7 clases y 7 triggers con sus 14 descriptores; 3 Flows, 9 objetos con 82 campos y 5 listas, 4 conjuntos de permisos, 4 permisos personalizados, 2 acciones, 1 pestaña, 1 grupo, 1 configuración, 1 archivo de compartición y package.xml |
| Conservación de salida | Pruebas de fallo CLI, paquete con solo manifiesto y fallo al sustituir conservan exactamente la salida válida anterior |
| Fórmulas y contrato declarativo | Motivos actuales e históricos extraídos sin prefijo ni envoltorio técnico; aviso genérico para fallos inesperados. La excepción de huella afecta solo a la expresión P10Error de los tres Flows |
| Nombre y clave de creación | Primera CREATE_OPP enviada por acceptance.cjs comprobada: nombre comercial sin p10-; clave de idempotencia conservada, con comprobación en minúsculas |
| Procedencia y enlaces | Pasajes de interfaz idénticos a los originales de 21279c9; etiquetas actuales documentadas por separado. Enlaces y anclas locales comprobados |
| git diff --check | Correcto, sin errores de espacios |

Aquella comprobación conservó la exclusión .local/** de .forceignore y verificó el rechazo de componentes ausentes, descriptores incorrectos, campos incompletos y permisos alterados. El contenido se contrastó con las fuentes permitidas, sin dar por válido únicamente un código de salida 0. Se ejecutó en Windows con rutas sin espacios; no acreditaba Linux ni rutas con espacios. Los resultados privados de aquella ejecución permanecen en .local/correction-review; de las capturas solo se documentaron cantidades y verificaciones.

En aquella comprobación no se ejecutaron compilación, acceso a organizaciones, despliegues, pruebas Apex, regresiones API ni demostración en Salesforce. La prueba local de fórmulas evaluó las expresiones de las fuentes con las funciones de texto utilizadas; no sustituyó su ejecución en Salesforce. La matriz de nueve criterios, sus cifras, fechas y recibos históricos permanecieron intactos. No se reescribió el historial Git.

## Lanzamiento local de Salesforce CLI con rutas con espacios

Validación realizada el 10/12/2026 desde 2027c697e77ddbab76482ac3b473150ad241d558. Se comprobaron carpeta, rama main, remoto y HEAD antes de editar; el árbol estaba limpio. La corrección afectó únicamente al lanzador de la conversión local y a sus regresiones y registro. El helper de comandos de organización scripts/salesforce-cli.cjs conservó íntegramente sus restricciones.

La conversión pasó a usar scripts/conversion-cli.cjs. En Windows, el lanzador resolvió la entrada Node declarada por la instalación npm y la ejecutó directamente; también se cubrieron mediante pruebas las disposiciones del instalador Windows y del ejecutable nativo. En Linux se comprobó mediante simulación el lanzamiento directo de sf. Todos los argumentos se transmitieron como elementos separados, con shell desactivado; no se concatenó una orden. El lanzador local solo admitió project convert source con sus opciones de manifiesto y salida.

| Comprobación | Resultado de esta ejecución |
| --- | --- |
| Plataforma ejecutada realmente | Windows win32-x64; Linux no ejecutado |
| Versiones | Node.js v24.13.0, npm 11.6.2 y Salesforce CLI 2.158.7 |
| npm ci en el repositorio | Correcto; 185 paquetes instalados, 186 auditados y cero vulnerabilidades notificadas |
| npm test | 39 aprobadas, cero fallos; incluyó npm run convert con CLI simulada y rutas de repositorio, instalación y temporal con espacios |
| Lanzadores simulados | Windows npm, instalador y ejecutable nativo; Linux sf directo; argumentos separados y shell:false comprobados |
| npm ci en copia limpia externa | Correcto; copia de fuentes sin .git, configuración privada, node_modules ni salida de conversión previa; dependencias instaladas desde el lockfile |
| npm run convert literal con CLI real | Correcto en Windows desde esa copia, con repositorio y directorio temporal externos con espacios |
| Paquete generado y vuelto a validar | 55 archivos: 7 clases y 7 triggers con sus 14 descriptores; 3 Flows, 9 objetos con 82 campos y 5 listas, 4 conjuntos de permisos, 4 permisos personalizados, 2 acciones, 1 pestaña, 1 grupo, 1 configuración, 1 archivo de compartición y package.xml |
| Conservación del conversor | Permanecieron la conversión temporal externa, la validación del manifiesto y las pruebas de recuperación de la última salida válida |
| git diff --check | Correcto, sin errores de espacios |

Los comandos de comprobación fueron npm ci, npm test, git diff --check y npm run convert. Para la ejecución con CLI real se preparó una copia externa limpia con las fuentes actualizadas y se fijaron TEMP, TMP y TMPDIR al mismo directorio externo con espacios antes de invocar el comando literal. El contenido de .local/mdapi se verificó contra manifest/package.xml y las fuentes de esa copia, incluidos los tres Flows, los descriptores Apex, los objetos y los permisos. Los registros privados de esta ejecución quedaron en .local/launcher-validation.

No se ejecutó Salesforce CLI en Linux; esa plataforma quedó cubierta por pruebas del lanzamiento y transmisión de argumentos, no por una conversión real. No se accedió a organizaciones, no se desplegó ni se ejecutaron pruebas Apex. Las capturas, los Flows, los datos, las evidencias históricas y las reglas de negocio quedaron fuera de esta corrección. No se ejecutaron staging, commit ni push durante la comprobación.

Una migración de nombres o identificadores instalados, cualquier despliegue y toda intervención en una org requieren una decisión expresa posterior. Las cargas nuevas conservan las claves existentes; repetir el sembrado no renombra registros instalados ni restablece precios, descripciones o estados mantenidos. Consultar [nombres y compatibilidad](NAMING.md).
