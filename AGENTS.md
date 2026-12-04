# Instrucciones del proyecto

- Este directorio corresponde exclusivamente a P10. No reutilizar datos, identidades ni configuraciones de proyectos vecinos.
- Consultar docs/INSTALLATION.md e identificar en vivo el destino aislado antes de actuar sobre Salesforce. Usar destinos explícitos; no modificar valores predeterminados globales.
- Desplegar únicamente manifest/package.xml. Mantener inspecciones y resultados privados en .local, fuera de Git.
- Usar Opportunity, Product2, Pricebook2, PricebookEntry, OpportunityLineItem, Quote y QuoteLineItem como objetos comerciales.
- Mantener autorizaciones, bloqueos, claves persistentes y versiones en todas las entradas de escritura. Bloquear primero Opportunity y después Quote.
- Vincular IDs de organización, cuenta técnica, registro del Dev Hub y actores en .local/environment.json; contrastarlos en vivo antes de mutar. Los alias y nombres no son autorización. No recrear recursos válidos.
- Conservar inmutables contenido enviado, decisión y origen. El permiso P10_Review exige otra identidad; no conceder edición general para decidir.
- Alternar únicamente actores P10 vinculados, con restauración garantizada por actor-session. Las pruebas sucesivas no acreditan simultaneidad.
- No enviar comunicaciones reales, modificar entornos compartidos ni actores ajenos.
- Si Playwright ya está conectado, utilizar exclusivamente su ventana y pestañas actuales. No abrir Chrome desde CLI ni conectar otras ventanas. Conservar esa conexión al continuar la demostración.
- Documentar comprobaciones locales, compilación, despliegue, pruebas y demostración por separado en docs/STATUS.md.
- Redacción técnica neutral en código, metadatos, interfaz, documentación y propuestas de cambios. Sin firmas, atribuciones de elaboración ni relatos internos.
- No almacenar secretos, sesiones, conversaciones, identidades ni evidencias privadas en archivos versionados.
- No ejecutar staging, commit ni push. No publicar repositorios ni otros artefactos remotos.
- Convención: tipo: descripción breve. Entregar título y descripción en bloques de texto separados.
- Verificación local: npm test y conversión del manifiesto. Pruebas Apex solamente en el destino P10 verificado.
