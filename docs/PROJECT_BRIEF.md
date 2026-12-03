# Alcance P10

Objetivo de la entrega 1: catálogo ficticio → oportunidad con productos → presupuesto vinculado en borrador → edición controlada → consulta de importes coherentes.

Los objetos comerciales son Opportunity, OpportunityLineItem, Product2, Pricebook2, PricebookEntry, Quote y QuoteLineItem. P10_Request__c es un registro técnico de idempotencia; no sustituye objetos comerciales.

Una línea por entrada de precio y padre. Cada actualización expresa la cantidad final, entera y positiva. Precios positivos. Descuento de 0 a 20 %, con dos decimales como máximo; por encima de 10 % necesita justificación. Solo se admite el estado Draft.

Comercial trabaja sobre oportunidades propias y sus borradores. Responsable consulta los registros accesibles en su ámbito compartido, sin acciones de edición. Administración de catálogo mantiene productos y precios, sin permiso comercial de aprobación. La cuenta técnica instala y siembra; no sustituye los actores restringidos.

Incluye historial del contenido de líneas, detección y confirmación de diferencias de catálogo, versiones agregadas, bloqueo transaccional, repetición segura y rechazo de escrituras directas que eviten el protocolo.

Quedan para siguientes entregas revisión, aprobación, resultado comercial, aplicación transaccional de una versión aprobada, trazabilidad de esa aplicación y ampliación de la vista operativa. No hay sincronización continua ni otra sincronización paralela.

Fuera de alcance: CPQ, Revenue Cloud, impuestos complejos, multimoneda, comunicaciones, firma, facturación, ERP, infraestructura externa, datos personales y uso productivo.
