# P10 · Oportunidades y presupuestos comerciales

Gestión comercial sobre objetos estándar de Salesforce, con catálogo ficticio, lista estándar y moneda EUR. Proyecto independiente en oportunidades-presupuestos-salesforce, rama main y remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.

El recorrido permite crear una oportunidad con productos y un presupuesto independiente, editar el borrador y resolver explícitamente diferencias de catálogo. La entrega 2 añade envío a revisión, aprobación o rechazo motivados por otra identidad, consulta del contenido protegido y creación de una revisión editable con precios actuales y enlace al origen. Aprobar no modifica la oportunidad.

Screen Flows, acciones y listas estándar forman la interfaz. Apex concentra autorización, integridad, transacciones, idempotencia persistente y concurrencia. El responsable decide sin edición general del presupuesto ni sus líneas.

- [Alcance](docs/PROJECT_BRIEF.md).
- [Estado real y pendientes](docs/STATUS.md).
- [Decisiones](docs/DECISIONS.md).
- [Instalación](docs/INSTALLATION.md).
- [Demostración](docs/DEMO.md).
- Evidencias: [entrega 1, 3/12/2026](docs/evidence/delivery-1.md) y [entrega 2, 4/12/2026](docs/evidence/delivery-2.md).

Requisitos locales: Node.js 24, npm y Salesforce CLI. Ejecutar `npm ci`, `npm test` y `npm run convert`. Antes de escribir en Salesforce, verificar el ID vivo, su procedencia en el Dev Hub y las identidades funcionales mediante configuración privada. Consultar instalación para los comandos y la vinculación necesaria.

Sesiones, IDs y resultados privados permanecen en .local, fuera de Git. La V1 sigue abierta: aceptación comercial y aplicación a la oportunidad corresponden a otra entrega.
