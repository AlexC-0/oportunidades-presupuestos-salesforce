# P10 · Oportunidades y presupuestos comerciales

Gestión de borradores comerciales sobre objetos estándar de Salesforce. Proyecto independiente, con catálogo exclusivamente ficticio, lista estándar y moneda EUR.

El recorrido crea una oportunidad, incorpora productos con cantidades finales y genera un Quote independiente. Los borradores permiten editar cantidades, descuentos y justificaciones, consultar importes estándar y actualizar precios de catálogo tras confirmar diferencias. La revisión, aprobación y aplicación a la oportunidad corresponden a siguientes entregas.

Screen Flows, acciones y listas estándar forman la interfaz. Apex concentra autorización, idempotencia persistente, bloqueo, control de versión y rechazo de escrituras directas.

- [Alcance](docs/PROJECT_BRIEF.md).
- [Estado real y pendientes](docs/STATUS.md).
- [Decisiones](docs/DECISIONS.md).
- [Instalación](docs/INSTALLATION.md).
- [Demostración](docs/DEMO.md).
- [Evidencia de entrega](docs/evidence/delivery-1.md).

Requisitos locales: Node.js 24, npm y Salesforce CLI. Ejecutar `npm ci`, `npm test` y `npm run convert`. Los comandos Salesforce requieren el destino aislado P10 verificado. Sesiones y resultados privados permanecen fuera de Git.

Esta entrega no cierra la V1. Consultar STATUS antes de atribuir una comprobación al despliegue, a las pruebas API o a la demostración visual.
