# Alcance P10

La entrega 1 cubrió catálogo ficticio → oportunidad con productos → presupuesto vinculado en borrador → edición controlada → consulta de importes. La entrega 2 completa borrador → envío a revisión → aprobación o rechazo motivados → consulta histórica → nueva revisión editable.

Los objetos comerciales son Opportunity, OpportunityLineItem, Product2, Pricebook2, PricebookEntry, Quote y QuoteLineItem. P10_Request__c conserva resultados idempotentes; no sustituye objetos comerciales. El contenido sometido a revisión permanece en Quote y QuoteLineItem protegidos, con metadatos técnicos de solicitante, fechas, versión, decisión, origen e integridad.

Una línea por entrada de precio y padre. Cantidad final entera y positiva, precio positivo y descuento entre 0 y 20 %, con dos decimales como máximo. Por encima del 10 % se exige justificación. La edición comercial solo se permite en borrador. El catálogo debe estar vigente al enviar; sus diferencias requieren actualización explícita antes del envío.

Comercial trabaja sobre presupuestos propios y crea revisiones desde un origen finalizado. Responsable consulta su ámbito compartido y decide con permiso específico; se impide decidir una propuesta propia o solicitada por la misma identidad, incluso acumulando permisos. Administración de catálogo mantiene productos y precios sin autoridad de revisión. La cuenta técnica instala y diagnostica sin recibir automáticamente el permiso de decisión.

El envío bloquea contenido comercial, cabecera y líneas. La consulta utiliza valores persistidos, incluyendo descripciones completas e importes estándar precisos. La nueva revisión usa disponibilidad y precios actuales, conserva descuentos válidos y enlaza su origen. Se admite un único sucesor por origen; los reintentos y carreras no duplican ese borrador. Cada sucesor debe enviarse de nuevo a revisión.

Incluye versiones agregadas, bloqueo transaccional, repetición segura, rechazo de escrituras directas, vista de pendientes y opciones de interfaz según función y estado. Una aprobación no cambia productos ni Amount de Opportunity. No hay sincronización continua.

Pendiente para otra entrega: aceptación comercial, aplicación transaccional de una revisión aprobada, controles de disponibilidad en ese momento y trazabilidad de la aplicación. La V1 no queda cerrada.

Fuera de alcance: CPQ, Revenue Cloud, impuestos complejos, multimoneda, comunicaciones, firma, facturación, ERP, infraestructura externa, datos personales y uso productivo.
