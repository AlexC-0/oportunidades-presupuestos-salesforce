# Alcance de la gestión comercial

Recorrido: catálogo ficticio → oportunidad con productos → presupuesto independiente → revisión por otra identidad → resultado comercial → aceptación y aplicación transaccional → consulta de propuesta vigente e historial.

Los objetos comerciales son Opportunity, OpportunityLineItem, Product2, Pricebook2, PricebookEntry, Quote y QuoteLineItem. P10_Request__c conserva recibos idempotentes. P10_Application__c y sus líneas son evidencia técnica inmutable del antes/después; no forman otro modelo de venta ni calculan importes comerciales.

Una línea por entrada de precio y padre. Cantidad final entera y positiva, precio positivo y descuento entre 0 y 20 %, con dos decimales como máximo. Por encima del 10 % se exige justificación. La edición y retirada de líneas se permiten únicamente en borrador mediante acciones controladas. Enviar exige disponibilidad y resolver explícitamente las diferencias de catálogo.

Quote.Status conserva la revisión interna. El resultado comercial es Pendiente, Aceptado o No aceptado en campos específicos. Una aprobación anterior no inventa identidad, fecha ni aceptación comercial. Comercial propietario registra el resultado con una referencia ficticia. Responsable consulta dentro del ámbito compartido y revisa sin edición general. Catálogo y cuenta técnica no reciben automáticamente autoridad comercial.

Registrar aceptación y aplicar exige propuesta aprobada íntegra, resultado pendiente, oportunidad abierta, destino correcto, EUR sin multimoneda, lista estándar compatible, disponibilidad actual y caducidad válida cuando exista. Impuestos, gastos y calendarios no se eliminan silenciosamente: los datos incompatibles impiden aplicar. Los precios aprobados se mantienen aunque cambie el catálogo.

La previsualización compara productos e importes actuales y resultantes, altas, retiradas y cambios. La confirmación vincula versiones del presupuesto y oportunidad, referencia vigente y huella de datos concretos. Los productos, importes, evidencia, resultado, referencia y recibo se confirman juntos o se revierten por completo.

Una oportunidad tiene una sola propuesta aplicada vigente. Se actualizan líneas coincidentes, se incorporan las nuevas y se retiran solo las ausentes en el objetivo. La sustitución exige una revisión aprobada descendiente de la vigente y nueva confirmación. No altera las aceptaciones anteriores ni la etapa de Opportunity. Un recibo histórico nunca vuelve a establecer la propuesta anterior como vigente.

Después de aplicar, ADD_OPP y CREATE_QUOTE se encauzan a abrir la propuesta vigente y preparar una revisión sucesora. No se permite reiniciar descuentos al copiar productos aplicados. No aceptado registra identidad, fecha y motivo sin modificar productos, importe, versión ni referencia de Opportunity.

La operación admite hasta 200 líneas de presupuesto y hasta 200 líneas previas de oportunidad. La consulta de evidencia se pagina en bloques de 20, conservando descripciones y decimales completos. El servicio mantiene una acción por transacción; la aplicación de varias líneas no constituye una API masiva de acciones.

La V1 queda técnicamente cerrada el 4/12/2026 tras instalar desde cero en p10-validation y comprobar los nueve criterios; resultados y límites efectivos en STATUS y la matriz final. El cierre técnico, la publicación posterior en GitHub y las comprobaciones editoriales locales del 10/12/2026 se registran por separado en [STATUS](STATUS.md). Fuera de alcance: CPQ, Revenue Cloud, impuestos complejos, multimoneda, comunicaciones, firma, facturación, contabilidad, ERP, infraestructura externa, datos personales y uso productivo. No hay sincronización continua.
El acceso principal son listas y Screen Flows. El selector de catálogo presenta hasta 200 opciones nativas por consulta; la instalación base usa seis productos y las pruebas de frontera con catálogo adicional se ejecutan por API. La validación no atribuye selección visual completa de catálogos mayores.
