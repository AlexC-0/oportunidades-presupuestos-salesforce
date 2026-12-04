# Estado P10 · Entrega 4

Fecha de comprobación: 4 de diciembre de 2026. Ruta: `C:\Users\kaosk\source\repos\oportunidades-presupuestos-salesforce`. Rama main; remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.git. Referencia inicial local y remota: 7272ee3c78292bc99bffef63db3cffca9a1c74ca; árbol inicial limpio. Las tres entregas anteriores estaban incorporadas a esa referencia. Los cambios de entrega 4 permanecen locales, sin staging, commit, push ni publicación.

La instalación adicional p10-validation se ha creado desde cero y contrastado por ID devuelto, identidad SOAP y registro concreto activo del Dev Hub. Caduca el 3 de enero de 2027. Developer Edition, EUR sin multimoneda, ES/es, Quotes, lista estándar y Opportunity privado. Tiene actores propios, autenticaciones nuevas, permisos mínimos y grupo de supervisión. No copia datos, identidades ni vinculación privada de p10-dev.

El arranque se automatiza separadamente en provision.cjs. Solo después de comprobar organización, actores, permisos y grupo crea la vinculación ordinaria completa. P10_ENV selecciona development o validation con alias/raíces distintos. connect.cjs conserva autorización por identidad y procedencia y la restricción de mutaciones User. Las evidencias nuevas están en .local/validation; .local/environment.json y alias originales se conservan.

| Comprobación en p10-validation | Resultado vigente |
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

La evidencia actual está en [entrega 4](evidence/delivery-4.md) y la [matriz de nueve criterios](evidence/acceptance-v1.md). Las evidencias de entregas 1, 2 y 3 conservan fecha y contexto históricos. La [ficha técnica profesional](PROFESSIONAL_EVIDENCE.md) describe alcance, tecnologías, decisiones y límites con datos ficticios.

La V1 queda técnicamente cerrada el 4 de diciembre de 2026: los nueve criterios están comprobados en la instalación nueva y no quedan defectos impeditivos dentro del alcance. El cierre se registra únicamente en el árbol local; no equivale a commit, publicación, CI ni despliegue público. Límites de producto: EUR/lista estándar, una acción por transacción, hasta 200 líneas objetivo y previas, páginas de evidencia de 20; sin sincronización, impuestos/gastos/calendarios incompatibles, CPQ, firma, facturación, comunicaciones ni uso productivo.
La demostración crea por interfaz Opportunity a 250 y Quote a 230, obtiene aprobación de otra identidad y acepta/aplica conservando precio aprobado 100 aunque A esté a 125. La sucesora se crea a 275, se modifica y revisa de nuevo y sustituye la vigente por 387,50. El origen permanece aceptado por 230, ahora histórico. Otro fixture queda No aceptado, con Opportunity a 250. Responsable consulta evidencia y listas con menú de lectura. Se navega por origen/sucesora y por páginas 1–2 de la evidencia de 200; las 20 páginas completas de cada aplicación se comprueban por API.

La comprobación final confirma catálogo A activo a 100 y comercial activo, responsable/catálogo inactivos. Las cantidades, precios, descuentos, procedencia, aprobación, hash, etapa e historial persistidos son coherentes. La huella de las 136 fuentes/metadatos del manifiesto se conserva en final-proof.json; ninguna fuente desplegable se modificó después del comienzo del despliegue final correcto.

Diez carreras HTTP independientes en las regresiones: dos comerciales, tres de revisión y cinco de aplicación. En la de disponibilidad de esta ejecución gana la desactivación y la aplicación se rechaza sin efecto parcial; después se restaura la entrada. No se garantiza qué solicitud gana siempre ni disponibilidad permanente tras un commit. La alternancia de actores por licencias es sucesiva.

Límites de validación: DOM, formularios y accesibilidad con documento de visibilidad oculta; no acredita puntero en primer plano ni una campaña completa de accesibilidad/navegadores. El selector declarativo carga hasta 200 opciones nativas por consulta; no se acredita selección visual íntegra de un catálogo mayor. El límite de 200 líneas aplicadas sí está probado por Apex y API. Listas y Flows constituyen el acceso instalado; no se depende de colocar acciones rápidas.

Próximos pasos operativos: revisar los cambios locales, conservar las evidencias privadas y autenticaciones fuera de Git y repetir las comprobaciones afectadas si cambian las fuentes. p10-dev sigue disponible hasta 2/1/2027 y p10-validation hasta 3/1/2027, según registros comprobados; no se elimina ninguna organización ni credencial.