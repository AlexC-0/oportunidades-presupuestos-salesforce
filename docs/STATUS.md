# Estado P10 · Entrega 2

Fecha de comprobación: 4 de diciembre de 2026. Ruta: `C:\Users\kaosk\source\repos\oportunidades-presupuestos-salesforce`. Rama main; remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.git. HEAD local y remoto contrastados: d4264708ef645d6aa874d19def0ce86d0b475642. El repositorio está publicado y contiene commits. Esta entrega no ejecuta staging, commit, push ni publicaciones; conserva el cambio previo de .forceignore y no modifica P09.

La entrega implementa envío de borrador propio a revisión, contenido comercial protegido, aprobación o rechazo motivados por otra identidad y nueva revisión editable vinculada al origen. Conserva el recorrido inicial, importes estándar, actualización explícita de catálogo, idempotencia y protección de entradas alternativas. Aprobar no aplica cambios a Opportunity.

Destino reutilizado y comprobado en vivo: p10-dev, ID de organización y cuenta técnica vinculados con su registro activo en el Dev Hub; caducidad 2 de enero de 2027. Los tres actores están vinculados por ID al mismo destino. Developer Edition, EUR, multimoneda desactivada, Quotes habilitado, instancia 68.0 y fuentes 66.0. No se han recreado organización ni identidades.

| Comprobación del 4/12/2026 | Resultado |
| --- | --- |
| Pruebas locales | 7 aprobadas; incluye identidad, procedencia, caducidad, XML y manifiesto |
| Conversión del manifiesto | Aprobada; no equivale a compilación |
| Compilación y despliegue final | Succeeded mediante manifest/package.xml y destino técnico comprobado |
| Apex | 22 aprobadas, cero fallos; cobertura 98,84 % (341/345), sin advertencias |
| Regresión comercial real | 19 comprobaciones aprobadas con comercial restringido |
| Regresión de funciones real | 7 comprobaciones aprobadas con responsable y catálogo; actividad restaurada |
| Aceptación API de revisión | 39 comprobaciones aprobadas; tres carreras reales; actores y catálogo restaurados |
| Interfaz de ambas funciones | Chrome conectado: envío, contenido histórico, lista y aprobación motivada, sucesor, edición y nuevo envío comprobados |
| Revisión editorial | Código, metadatos, scripts, instrucciones, documentación y propuestas revisados; redacción neutral |

Las pruebas Apex incluyen descripción íntegra de 4000 caracteres, separación de identidades incluso con permisos acumulados, replay tras transición, catálogo posterior sin alteración del contenido y reversión de envío, decisión y sucesor tras fallo intermedio. Los lotes de 200 comprueban denegación de estados/decisiones directas y registro idempotente; las regresiones mantienen el lote anterior de 200 líneas. El servicio conserva el contrato de una acción por transacción.

Comercial conserva la edición de borrador propio. Responsable dispone de lectura compartida y P10_Review para una decisión acotada, sin edición general de Quote/QuoteLineItem. Catálogo y cuenta técnica no reciben automáticamente autoridad de decisión. Los guards protegen cabecera, líneas, origen, evidencias y decisión, además del registro idempotente.

Dos licencias Salesforce, ambas ocupadas por la cuenta técnica y una función. Los actores se validan sucesivamente, conservando identidades distintas de solicitante y decisor. Las carreras HTTP usan conexiones independientes de la misma función; no se presenta la alternancia de actores como simultaneidad. La actividad original se restaura en finally.

La demostración del 4/12 conserva el origen aprobado en 230 EUR y versión 4. La revisión sucesora se creó en 275 EUR con A a 125; después se editó a cantidad 3 y se envió de nuevo por 387,50 EUR, versión 3, sin decisión heredada. Opportunity conserva 250 EUR. La consulta del origen mantiene contenido y motivo anteriores; los enlaces permiten navegar entre versiones. La verificación final confirma catálogo A restaurado a 100 y comercial activo, responsable y catálogo inactivos.

La prueba de interfaz utiliza formularios, DOM y capturas de accesibilidad en Chrome conectado. La ventana informa visibilidad oculta; no acredita puntero en primer plano. La aprobación está demostrada por interfaz; rechazo y creación desde rechazo se comprueban por Apex/API. Las acciones rápidas están desplegadas, pero su colocación en diseños estándar sigue sin configurarse; listas y Flow proporcionan el acceso funcional comprobado. No quedan bloqueos técnicos del alcance.

La [evidencia de entrega 1](evidence/delivery-1.md), fechada el 3/12/2026, conserva sus 4 comprobaciones locales, 12 pruebas Apex al 98,15 %, 19 comerciales y 7 de funciones, y el alcance visual entonces demostrado. Su inicialización sin commits/remoto describe aquel momento, no el estado Git actual. Los resultados nuevos se documentan aparte en [entrega 2](evidence/delivery-2.md).

La V1 sigue abierta. Próxima entrega: aceptación comercial y aplicación transaccional de una revisión aprobada a Opportunity, con revalidación de disponibilidad, versión e idempotencia y trazabilidad del resultado. Firma, facturación y comunicaciones permanecen fuera de alcance.
