# Instrucciones del proyecto

- Este directorio corresponde exclusivamente a P10. No reutilizar datos, identidades ni configuraciones de proyectos vecinos.
- Consultar docs/INSTALLATION.md e identificar en vivo el destino aislado antes de actuar sobre Salesforce. Usar destinos explícitos; no modificar valores predeterminados globales.
- Desplegar únicamente manifest/package.xml. Mantener inspecciones y resultados privados en .local, fuera de Git.
- Usar Opportunity, Product2, Pricebook2, PricebookEntry, OpportunityLineItem, Quote y QuoteLineItem como objetos comerciales.
- Mantener autorizaciones, bloqueos, claves persistentes y versiones en todas las entradas de escritura.
- No enviar comunicaciones reales, modificar entornos compartidos ni actores ajenos.
- Documentar comprobaciones locales, compilación, despliegue, pruebas y demostración por separado en docs/STATUS.md.
- Redacción técnica neutral en código, metadatos, interfaz, documentación y propuestas de cambios. Sin firmas, atribuciones de elaboración ni relatos internos.
- No almacenar secretos, sesiones, conversaciones, identidades ni evidencias privadas en archivos versionados.
- No ejecutar staging, commit ni push. No publicar repositorios ni otros artefactos remotos.
- Convención: tipo: descripción breve. Entregar título y descripción en bloques de texto separados.
- Verificación local: npm test y conversión del manifiesto. Pruebas Apex solamente en el destino P10 verificado.
