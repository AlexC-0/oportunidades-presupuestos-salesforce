# Estado P10 · Entrega 1

Fecha: 3 de diciembre de 2026. Proyecto independiente en `C:\Users\kaosk\source\repos\oportunidades-presupuestos-salesforce`. Git inicializado, rama main sin commits, sin índice preparado y sin remoto. No se ha ejecutado staging, commit, push ni publicación. El código de P09 permanece sin cambios.

La entrega implementa catálogo ficticio P10, oportunidades con productos y presupuestos Quote independientes en borrador. Permite cantidades finales, descuentos controlados, justificaciones, importes estándar, detección de cambios de catálogo y actualización explícita confirmada. Incluye autorización, versiones agregadas, bloqueo, respuesta persistente para repetición segura y rechazo de escritura directa.

Entorno validado: scratch org p10-dev, ID vivo contrastado con ScratchOrgInfo del Dev Hub; caduca el 2 de enero de 2027. Developer Edition, EUR, multimoneda desactivada, Quotes habilitado, API de instancia 68.0 y componentes 66.0. Opportunity tiene acceso privado; el grupo P10_Supervisors recibe lectura de oportunidades gestionadas y Quote hereda el acceso.

| Comprobación | Resultado |
| --- | --- |
| Pruebas locales | 4 comprobaciones aprobadas con npm test |
| Conversión del manifiesto | Aprobada; no equivale a compilación |
| Compilación y despliegue | Ejecutados en p10-dev mediante manifest/package.xml |
| Apex | 12 pruebas aprobadas; cobertura 98,15 % (159 de 162 líneas ejecutables) |
| Comercial mínimo por API | 19 comprobaciones positivas y negativas aprobadas |
| Responsable y catálogo por API | 7 comprobaciones aprobadas con identidades distintas |
| Concurrencia HTTP real | Solicitudes idénticas: un cambio y misma respuesta; solicitudes competidoras: un cambio y rechazo obsoleto |
| Chrome existente | Creación, productos, presupuesto de 230 EUR, pantalla A/B, descuento sin motivo y confirmación de diferencias comprobados |
| Sembrado repetido | Dos ejecuciones: seis productos y seis entradas, sin duplicados |
| Revisión editorial | Archivos propios locales revisados; sin atribuciones, firmas ni conversaciones |

Se comprobó la diferencia entre total sin redondear 47,976, presentación 47,98 y suma visible de líneas 47,97, además de un empate 0,045 → 0,05 en la presentación. El servidor conserva los importes estándar; no suma cifras previamente redondeadas.

Las dos licencias Salesforce disponibles obligan a activar sucesivamente las funciones restringidas además de la cuenta técnica. Al terminar queda activo el comercial; responsable y catálogo quedan inactivos. Los intentos incompletos propios anteriores se conservan inactivos. Los alias se reutilizan.

Límites de validación: las interacciones en Chrome se comprobaron mediante formularios, DOM y capturas de accesibilidad; la ventana informaba visibilidad oculta y no se acredita automatización de puntero en primer plano. No se ha realizado revisión visual con responsable o catálogo; sus permisos se comprobaron por API. Las acciones rápidas están desplegadas, pero su colocación en diseños estándar no se ha configurado; los enlaces de listas y Flows proporcionan el acceso probado.

No hay bloqueo de instalación o del recorrido en borrador. El remoto continúa sin crear, sin visibilidad supuesta. La V1 sigue abierta: revisión, aprobación, aceptación, aplicación a oportunidad y auditoría completa de versiones corresponden a entregas posteriores. El siguiente paso es implementar la revisión con transiciones autorizadas, trazabilidad y pruebas de responsable restringido.

Consultar [evidencia de entrega](evidence/delivery-1.md) y [decisiones](DECISIONS.md). Los IDs, identidades, sesiones y logs privados permanecen en .local, fuera de Git.
