# Evidencia técnica · Gestión comercial en Salesforce

## Problema y solución

Una propuesta comercial necesita conservar los productos y condiciones revisados, separar aprobación interna de resultado y aplicar lo aceptado sin dejar importes o productos incoherentes. La solución utiliza Opportunity, Quote y sus líneas estándar, con aplicación explícita y una sola propuesta vigente por oportunidad.

## Tecnologías utilizadas

Salesforce Platform, Apex, SOQL, DML en modos explícitos, Screen Flows, permisos personalizados, Permission Sets, grupos y compartición, reglas de validación mediante triggers, Metadata API y Salesforce CLI. Node.js automatiza aprovisionamiento y pruebas API; la interfaz se comprueba en Chrome conectado. Git mantiene el código y los manifiestos.

## Decisiones relevantes

- Quote.Status conserva revisión interna; el resultado comercial tiene identidad, fecha y motivo propios.
- Los precios aprobados, cantidades y descuentos estándar son la autoridad. La comprobación posterior al DML conserva precisión y agregación nativa.
- Bloqueo de Opportunity antes de Quote, versiones esperadas y huella de previsualización para rechazar pantallas obsoletas.
- Aceptación, productos, evidencia, referencia vigente y recibo comparten transacción y reversión.
- Revisiones sucesoras aprobadas sustituyen la vigente sin alterar aceptaciones anteriores. Los recibos históricos nunca vuelven a aplicar.
- Permisos mínimos, acceso por ámbito y capacidades internas exactas para cambios controlados; sin borrado genérico de contenido ni evidencia.
- Instalación nueva con procedencia contrastada en el Dev Hub, actores propios y configuración privada separada.

## Pruebas y demostración

Las evidencias fechadas distinguen comprobaciones locales, compilación/despliegue, Apex, API, carreras HTTP independientes e interfaz. Incluyen 250 → 230 EUR, precio aprobado 100 frente a catálogo 125, agregación de 47,976, aprobación por otra identidad, aceptación, no aceptación, sustitución y protección de historia. La validación final comprueba el límite declarado y la instalación aislada; sus resultados efectivos se consultan en STATUS y la matriz final, sin trasladar resultados anteriores a un entorno nuevo por suposición.

La demostración parte del Flow de nueva oportunidad y de listas operativas; muestra revisión y resultado separados, propuesta vigente, evidencia paginada y cadena de revisiones. Solo utiliza datos ficticios.

## Alcance profesional y límites

Es un proyecto técnico de validación en entornos propios de desarrollo. No acredita clientes, implantaciones productivas ni experiencia laboral. No utiliza Salesforce CPQ ni Revenue Cloud. EUR y lista estándar, una acción por transacción, aplicación explícita sin sincronización continua; quedan fuera firma, comunicaciones, facturación, contabilidad e integraciones externas. La caducidad de las scratch orgs limita la disponibilidad de la demostración viva.

## Descripción técnica reutilizable

Implementación de un recorrido comercial sobre objetos estándar de Salesforce con revisión por otra identidad, contenido inmutable, aceptación y aplicación transaccional a Opportunity. Incluye autorización por función y ámbito, idempotencia persistente, control de versiones, sustitución de propuesta vigente e historial protegido, junto con aprovisionamiento aislado y pruebas de integridad, precisión y concurrencia.
Resultado histórico del 4/12/2026: instalación limpia y repetición verificadas en p10-validation; 10 comprobaciones locales, 38 pruebas Apex al 99,32 %, 102 comprobaciones registradas de regresión API con diez carreras reales incluidas, aplicación y sustitución permitidas de 200 líneas y 20 páginas completas de evidencia por aplicación. Recorrido visual A–H completado y entorno original preservado. La V1 se cerró técnicamente antes de su publicación posterior en GitHub. Las comprobaciones editoriales locales del 10/12/2026 se distinguen en [STATUS](STATUS.md); no renuevan los resultados históricos de Salesforce. El selector declarativo conserva su límite nativo de 200 opciones; no se atribuye selección visual completa de un catálogo mayor.
