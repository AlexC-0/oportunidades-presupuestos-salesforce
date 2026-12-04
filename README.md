# P10 · Oportunidades y presupuestos comerciales

Gestión comercial sobre objetos estándar de Salesforce, con catálogo ficticio, lista estándar y moneda EUR. Proyecto independiente en oportunidades-presupuestos-salesforce, rama main y remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.

El recorrido permite crear una oportunidad con productos y un presupuesto independiente, revisar su contenido con otra identidad y registrar el resultado comercial por separado. Registrar aceptación y aplicar actualiza los productos de Opportunity en una única transacción, previa previsualización y confirmación de los cambios. No aceptado conserva la aprobación y no cambia Opportunity.

La propuesta aplicada vigente tiene una referencia única. Sus sustituciones se preparan como revisiones sucesoras, se aprueban de nuevo y conservan intactos los hechos anteriores. El contenido aprobado es la autoridad de precios; cambios posteriores del catálogo no lo revalorizan. La etapa de la oportunidad se conserva.

Screen Flows, acciones y listas estándar forman la interfaz. Apex concentra autorización, integridad, transacciones, idempotencia persistente y concurrencia. La evidencia técnica conserva el antes y después completos, sin sustituir los objetos comerciales ni reconstruir líneas eliminadas.

- [Alcance](docs/PROJECT_BRIEF.md).
- [Estado real y pendientes](docs/STATUS.md).
- [Decisiones](docs/DECISIONS.md).
- [Instalación](docs/INSTALLATION.md).
- [Demostración](docs/DEMO.md).
- Evidencias: [entrega 1](docs/evidence/delivery-1.md), [entrega 2](docs/evidence/delivery-2.md) y [entrega 3](docs/evidence/delivery-3.md).

Requisitos locales: Node.js 24, npm y Salesforce CLI. Ejecutar `npm ci`, `npm test` y `npm run convert`. Antes de escribir en Salesforce, verificar el ID vivo, su procedencia en el Dev Hub y las identidades funcionales mediante configuración privada. Consultar instalación para comandos y vinculación.

Sesiones, IDs y resultados privados permanecen en .local, fuera de Git. La V1 sigue abierta: queda una revisión final de instalación aislada y cierre. No incluye facturación, firma ni comunicaciones.