# Instrucciones del proyecto

- Este directorio corresponde exclusivamente a la gestión de oportunidades, productos y presupuestos comerciales. No reutilizar datos, identidades ni configuraciones de proyectos vecinos.
- Consultar docs/INSTALLATION.md e identificar en vivo el destino aislado antes de actuar sobre Salesforce. Usar destinos explícitos; no modificar valores predeterminados globales.
- Desplegar únicamente manifest/package.xml. Mantener inspecciones y resultados privados en .local, fuera de Git.
- Usar Opportunity, Product2, Pricebook2, PricebookEntry, OpportunityLineItem, Quote y QuoteLineItem como objetos comerciales.
- Mantener autorizaciones, bloqueos, claves persistentes y versiones en todas las entradas de escritura. Bloquear primero Opportunity y después Quote.
- Seleccionar explícitamente P10_ENV (development o validation), sin reasignar alias. Vincular IDs de organización, cuenta técnica, registro del Dev Hub y actores en el environment.json privado de su raíz; contrastarlos en vivo antes de mutar. Los alias y nombres no son autorización. No recrear recursos válidos.
- Conservar inmutables contenido enviado, decisión y origen. El permiso P10_Review exige otra identidad; no conceder edición general para decidir.
- Distinguir aprobación interna, resultado comercial y referencia aplicada vigente. La aceptación y aplicación comparten transacción; una sustitución no altera hechos históricos.
- Aplicar UnitPrice bruto, Quantity y Discount estándar, sin escribir TotalPrice simultáneamente ni calcular un precio neto redondeado. Comparar importes persistidos.
- Confirmar versiones de presupuesto y oportunidad, propuesta vigente esperada y huella de previsualización. Bloquear disponibilidad de catálogo necesaria antes de mutar.
- No habilitar borrado genérico mediante isControlledWrite. Solo admitir retiradas exactas de la operación o una línea de borrador autorizada; evidencia y recibos permanecen inmutables.
- Conservar evidencias anteriores. Usar P10_EVIDENCE_DIR para separar nuevas regresiones en .local.
- Alternar únicamente actores comerciales vinculados, con restauración garantizada por actor-session. Las pruebas sucesivas no acreditan simultaneidad.
- No enviar comunicaciones reales, modificar entornos compartidos ni actores ajenos.
- Si Playwright ya está conectado, utilizar exclusivamente su ventana y pestañas actuales. No abrir Chrome desde CLI ni conectar otras ventanas. Conservar esa conexión al continuar la demostración.
- Documentar comprobaciones locales, compilación, despliegue, pruebas y demostración por separado en docs/STATUS.md.
- Redacción técnica neutral en código, metadatos, interfaz, documentación y propuestas de cambios. Sin firmas, atribuciones de elaboración ni relatos internos.
- No almacenar secretos, sesiones, conversaciones, identidades ni evidencias privadas en archivos versionados.
- No ejecutar staging, commit ni push. No publicar repositorios ni otros artefactos remotos.
- Convención: tipo: descripción breve. Entregar título y descripción en bloques de texto separados.
- Verificación local: Node.js 24, npm ci, npm test, npm run convert y git diff --check. Pruebas Apex solamente en el destino comercial verificado.

- El aprovisionamiento inicial adicional se limita a validation mediante provision.cjs, con cuota, ID devuelto y procedencia comprobados. No reutilizar la vinculación de p10-dev para crear actores.
- Mantener evidencias y configuraciones de validation en .local/validation y conservar intacto el entorno original. Repetir aprovisionamiento no debe duplicar asignaciones, identidades ni catálogo.
- El acceso principal son listas y Flows; la demostración no depende de acciones rápidas sin colocación en diseños.
- Usar nombres del dominio en etiquetas, datos ficticios y mensajes. Conservar nombres API, relationshipName, claves persistentes, alias y selectores de entorno por compatibilidad. Documentar las referencias históricas sin renombrar evidencias privadas.
- Las revisiones locales no autorizan migraciones de datos o identificadores instalados, despliegues ni intervención en una org.
