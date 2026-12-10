# Nombres comerciales y compatibilidad

Las pantallas utilizan Nueva oportunidad, Espacio comercial e Historial de aplicación del presupuesto. Las listas, acciones, campos, relaciones y permisos presentan su función comercial en español. Las etiquetas cambian sin modificar permisos efectivos, referencias ni nombres API.

## Identificadores que se conservan

| Coincidencia | Motivo de conservación |
| --- | --- |
| P10_ en archivos de metadatos, clases, Flows, campos, permisos, grupos y referencias | Contrato API instalado y dependencias del manifiesto. Los nombres de archivo de metadatos representan esas APIs. |
| relationshipName y referencias de Flow, fórmulas, permisos y compartición | Compatibilidad de relaciones, consultas y autorización; las etiquetas de relación son editables. |
| P10_ENV y P10_EVIDENCE_DIR | Selección y aislamiento de entornos y evidencias privadas. |
| p10-dev, p10-validation y alias de actores; alias y direcciones ficticias de las definiciones de usuario | Vinculación operativa existente. Los nombres visibles de las definiciones nuevas describen la función. Ningún alias acredita autorización por sí solo. |
| ProductCode con P10-, P10_SeedKey__c y claves de solicitudes | Búsqueda, pertenencia al catálogo e idempotencia. Se conservan también los prefijos de lotes existentes, incluido P10-L4-, para poder reanudar su estado persistido. |
| delivery-*, deploy-delivery-*, monetary-probe-delivery-* e history-delivery-* dentro de rutas .local citadas | Procedencia de recibos históricos. No se mueven, renombran ni sustituyen las evidencias originales. Las ejecuciones nuevas usan otra ruta funcional mediante P10_EVIDENCE_DIR. |
| Literales históricos de interfaz con P10 y rutas originales de documentos en enlaces al commit 21279c9 | Evidencia de lo observado entonces. Se distinguen de las etiquetas actuales y de las rutas locales funcionales. |

Los documentos de evidencia se llaman opportunity-and-quote.md, commercial-review.md, quote-application.md e isolated-installation.md. Conservan fechas, cifras y referencias a los archivos privados originales. La matriz acceptance-v1.md mantiene los nueve criterios y su procedencia. Los pasajes de interfaz conservan los literales observados, contrastados con los documentos originales de 21279c9; las tablas de correspondencia presentan por separado las etiquetas actuales en las fuentes, sin atribuirles otra demostración.

## Datos nuevos y registros instalados

El catálogo nuevo muestra nombres comerciales y descripciones ficticias comprensibles. Las claves A, B, C, D, E y T mantienen precios iniciales de 100, 50, 19,99, 19,99, 19,99 y 0,05 EUR. El sembrado busca por la misma clave y crea solo productos o entradas ausentes. Conserva nombre, código, precio, descripción y actividad mantenidos en registros existentes, incluso si todavía contienen denominaciones anteriores.

La creación de oportunidades conserva el nombre recibido; no añade un prefijo interno. Los presupuestos continúan copiando ese nombre. Los mensajes de los servicios y scripts utilizan el contexto Comercial. Los recibos ya persistidos permanecen inmutables y pueden devolver su texto histórico original.

## Alcance de la comprobación

La revisión de fuentes abarca nombres de archivo, textos de metadatos, datos ficticios, salidas de scripts y enlaces/anclas locales. Las coincidencias técnicas e históricas de la tabla son deliberadas. Se conservan literales oficiales, créditos, licencias y referencias técnicas legítimas. La verificación local no realiza migraciones, no cambia alias ni identidades instaladas y no despliega a Salesforce. Los resultados actuales y los históricos se separan en [STATUS](STATUS.md).
