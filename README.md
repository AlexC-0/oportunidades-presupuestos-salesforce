# Gestión de oportunidades, productos y presupuestos comerciales en Salesforce

Gestión comercial sobre objetos estándar de Salesforce, con catálogo ficticio, lista estándar y moneda EUR. Proyecto independiente en oportunidades-presupuestos-salesforce, rama main y remoto https://github.com/AlexC-0/oportunidades-presupuestos-salesforce.

El recorrido permite crear una oportunidad con productos y un presupuesto independiente, revisar su contenido con otra identidad y registrar el resultado comercial por separado. Registrar aceptación y aplicar actualiza los productos de Opportunity en una única transacción, previa previsualización y confirmación de los cambios. No aceptado conserva la aprobación y no cambia Opportunity.

La propuesta aplicada vigente tiene una referencia única. Sus sustituciones se preparan como revisiones sucesoras, se aprueban de nuevo y conservan intactos los hechos anteriores. El contenido aprobado es la autoridad de precios; cambios posteriores del catálogo no lo revalorizan. La etapa de la oportunidad se conserva.

Screen Flows, acciones y listas estándar forman la interfaz. Apex concentra autorización, integridad, transacciones, idempotencia persistente y concurrencia. La evidencia técnica conserva el antes y después completos, sin sustituir los objetos comerciales ni reconstruir líneas eliminadas.

- [Alcance](docs/PROJECT_BRIEF.md).
- [Estado real y pendientes](docs/STATUS.md).
- [Decisiones](docs/DECISIONS.md).
- [Instalación](docs/INSTALLATION.md).
- [Demostración](docs/DEMO.md).
- [Ficha de evidencia técnica](docs/PROFESSIONAL_EVIDENCE.md).
- Evidencias: [oportunidad y presupuesto](docs/evidence/opportunity-and-quote.md), [revisión comercial](docs/evidence/commercial-review.md), [aplicación del presupuesto](docs/evidence/quote-application.md) y [instalación aislada](docs/evidence/isolated-installation.md).

Requisitos locales: Node.js 24, npm y Salesforce CLI. Ejecutar `npm ci`, `npm test` y `npm run convert`. Antes de escribir en Salesforce, verificar el ID vivo, su procedencia en el Dev Hub y las identidades funcionales mediante configuración privada. Consultar instalación para comandos y vinculación.

Sesiones, IDs y resultados privados permanecen en .local, fuera de Git. El cierre técnico de V1 corresponde al 4 de diciembre de 2026 y a la [matriz de nueve criterios](docs/evidence/acceptance-v1.md). La publicación posterior en GitHub está identificada por [21279c9](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/commit/21279c9f5c85bd9c12b389dd253ebc784dbc9b7e), commit del mismo día; su fecha de commit no prueba la hora de publicación.

La revisión editorial previa del 10 de diciembre de 2026 se preparó en local y quedó publicada en [735b894](https://github.com/AlexC-0/oportunidades-presupuestos-salesforce/commit/735b8944a457f63cc27286694ec8104f1794423b). La corrección local posterior y la comprobación del contenido real de la conversión se registran separadamente en [STATUS](docs/STATUS.md#corrección-local-de-conversión-errores-y-procedencia). Las 38 pruebas Apex del cierre histórico conservan su fecha y procedencia; no se han vuelto a ejecutar para esta revisión. No incluye facturación, firma ni comunicaciones. Los identificadores compatibles y las referencias históricas se explican en [nombres y compatibilidad](docs/NAMING.md).
