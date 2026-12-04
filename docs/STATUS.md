# Estado P10 · Entrega 3

Fecha de comprobación: 4 de diciembre de 2026. Ruta: `C:\Users\kaosk\source\repos\oportunidades-presupuestos-salesforce`. Rama main; remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.git. Referencia inicial local y remota comprobada: ea0515ad69959233361a26bd637b5451a3353c59. Los cambios de esta entrega permanecen locales, sin staging, commit, push ni publicación. Se conservan el contenido y las evidencias anteriores; .forceignore no cambia en esta entrega.

El recorrido aprobado → previsualización → aceptación y aplicación transaccional → consulta está implementado. Quote.Status conserva la revisión interna; el resultado comercial tiene campos propios y no convierte aprobaciones anteriores en aceptaciones. No aceptado conserva aprobación, productos e importe de Opportunity. Una oportunidad mantiene una propuesta aplicada vigente y permite sustituirla únicamente por una revisión sucesora aprobada, conservando aceptaciones y evidencias anteriores.

Destino reutilizado y comprobado en vivo: p10-dev, con ID de organización, cuenta técnica y registro activo del Dev Hub contrastados con la vinculación privada. Caducidad: 2 de enero de 2027. Tres actores existentes contrastados por ID. Developer Edition, EUR sin multimoneda, Quotes habilitado, instancia API 68 y fuentes 66. No se recrean recursos. La inspección encuentra solo automatizaciones propias P10 en los objetos afectados.

| Comprobación del 4/12/2026 | Resultado |
| --- | --- |
| Pruebas locales | 7 aprobadas; identidad, procedencia, caducidad, XML, manifiesto y documentación |
| Conversión del manifiesto | Aprobada; no sustituye compilación |
| Compilación y despliegue | Succeeded mediante manifest/package.xml, destino técnico contrastado |
| Apex | 36 aprobadas, cero fallos; cobertura 99,32 % (435/438), sin advertencias |
| Regresión comercial real | 19 comprobaciones aprobadas |
| Regresión de funciones real | 7 comprobaciones aprobadas |
| Regresión de revisión real | 39 comprobaciones aprobadas; incluye sus tres carreras reales |
| Aplicación API real | 37 comprobaciones registradas aprobadas, incluidas cinco carreras reales |
| Interfaz comercial | Previsualización, confirmación y aplicación 250 → 230, evidencia, oportunidad vigente e historial; no aceptación en fixture separado |
| Interfaz responsable | Consulta de aprobación y resultado con identidades distintas, evidencia, lista de resultados y acceso a pendientes |
| Revisión editorial | Materiales afectados revisados: fuentes, metadatos, permisos, scripts, instrucciones, documentación y propuestas; redacción neutral |

La aplicación escribe Quantity, UnitPrice bruto y Discount estándar. La prueba nativa previa y las pruebas persistidas confirman A×2 a 100 con 10 % más B a 50 = 230, y tres bases de 15,992 = 47,976. No escribe TotalPrice junto a UnitPrice, ni redondea un precio neto intermedio. El precio aprobado es la autoridad aunque el catálogo posterior sea 125. Se comprueba Amount y cada línea después del DML; la etapa permanece Prospecting en los fixtures.

La confirmación vincula versiones de presupuesto y oportunidad, referencia vigente y huella de productos concretos. Los bloqueos siguen Opportunity, Quote y catálogo necesario; las capacidades de escritura y retirada se limitan a los registros y cambios calculados. Un fallo después de mutar productos o antes del recibo revierte líneas, resultado, evidencia, referencias y versiones. Las pruebas incluyen 50 líneas permitidas, 100 filas de evidencia recuperadas en cinco páginas y 50 cambios contradictorios denegados, además de los lotes anteriores de 200. No existe una API masiva nueva.

Las cinco carreras de aplicación usan peticiones HTTP simultáneas con conexiones independientes. Dos aceptaciones idénticas obtienen una sola aplicación; no aceptación gana al intento de aceptación; una de dos propuestas competidoras gana; aplicación gana a la edición admitida; aplicación y desactivación de catálogo se serializan dejando una aplicación válida anterior a la desactivación. Esta última garantía cubre disponibilidad durante la transacción, no disponibilidad perpetua. La sustitución API cambia 230 → 244,99, retira B e incorpora C. Repetir el recibo original conserva la sucesora vigente.

Comercial registra resultados solo cuando es propietario del presupuesto y oportunidad. Responsable consulta dentro de su ámbito y conserva P10_Review para la revisión interna, sin autoridad de aceptación ni edición general. Catálogo y cuenta técnica carecen de autoridad comercial. CRUD/FLS rechazan algunas entradas directas; Apex comprueba además los guards incluso con la bandera antigua de escritura. Evidencia y recibos no pueden editarse, borrarse ni restaurarse indebidamente.

La demostración usa la misma pestaña de Chrome conectada, sin crear ventanas ni pestañas; se mantienen las seis preexistentes. Se preparan dos fixtures nuevos con presupuesto aprobado de 230 y oportunidad inicial de 250. Con catálogo A a 125, el positivo queda aceptado, vigente y aplicado a 230; el negativo queda No aceptado y su oportunidad a 250. Las identidades del responsable y comercial son distintas. Se consulta la evidencia desde ambas funciones, los productos actuales y la lista P10 Resultados comerciales. El Flow separado de evidencia muestra la primera página y el enlace de retorno; el avance entre las cinco páginas del lote se comprueba por Apex, no por interfaz.

Dos licencias Salesforce, ambas ocupadas por cuenta técnica y una función. Los actores se alternan sucesivamente y se restaura su actividad inicial en finally. Al terminar queda comercial activo, responsable y catálogo inactivos; A vuelve a 100 y activo. La interacción visual utiliza formularios, DOM y capturas de accesibilidad; visibilidad oculta del documento no acredita puntero en primer plano. La sustitución y las carreras se acreditan por Apex/API, sin atribuirles demostración visual completa.

Las evidencias privadas nuevas están separadas en .local/delivery-3; el despliegue se conserva en .local/deploy-delivery-3.json y la prueba monetaria nativa en .local/monetary-probe-delivery-3.json. Los resultados históricos de [entrega 1](evidence/delivery-1.md) y [entrega 2](evidence/delivery-2.md) conservan fecha, referencia y alcance. No se sobrescriben sus respuestas ni sus fixtures de demostración. La matriz y los límites actuales se detallan en [entrega 3](evidence/delivery-3.md).

No quedan bloqueos técnicos del alcance implementado. La V1 sigue abierta: queda pendiente la revisión final de instalación en otro destino aislado, con vinculación y permisos propios. Las acciones rápidas están desplegadas; su colocación en diseños estándar sigue sin configurarse. Listas y Flows proporcionan el acceso funcional comprobado. Límites: una acción por transacción, hasta 200 líneas de presupuesto y 200 previas, evidencia en páginas de 20, EUR y lista estándar; impuestos, gastos adicionales, calendarios, sincronización continua, firma, facturación y comunicaciones quedan fuera de alcance.