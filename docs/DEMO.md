# Demostración P10

Consultar STATUS para distinguir pasos comprobados visualmente de los comprobados por API. Utilizar solo p10-commercial para acciones comerciales y p10-dev para cambios de catálogo de prueba.

1. Abrir la organización aislada con `sf org open --target-org p10-commercial --path /flow/P10_Start` en el navegador existente. Crear una oportunidad con nombre ficticio y fecha de cierre.
2. Abrir el enlace de espacio de trabajo. Elegir incorporar producto, seleccionar Servicio A y cantidad final 2. Reabrir y añadir Servicio B con cantidad 1.
3. Reabrir, elegir crear presupuesto independiente y continuar al Quote resultante.
4. Elegir editar línea, seleccionar Servicio A, cantidad 2 y descuento 10. Total: 230 EUR; la oportunidad mantiene 250 EUR.
5. Probar descuento 11 sin motivo, cantidad 0 y descuento 20,01: denegación. Con 11 y motivo ficticio debe aceptar.
6. Abrir el mismo presupuesto en pestañas A/B. Guardar una cantidad en A y después en B: B debe recibir información obsoleta. Recargar antes de reintentar.
7. Con la cuenta de catálogo de prueba, cambiar A de 100 a 120. Reabrir: aparecen precio histórico y diferencias. Elegir actualización de precios, confirmar y guardar. La oportunidad conserva su precio anterior.
8. Crear otro borrador con C, D y E, una unidad cada uno y descuento 20 con motivo. Comprobar total 47,98 frente a suma visible 47,97 y explicación del redondeo.

Las listas P10 Mis oportunidades y P10 Mis presupuestos muestran estado, importe y enlace Abrir P10. Están disponibles en las pestañas comerciales de Lightning Experience. El botón estándar Nuevo no admite creación fuera del protocolo: utilizar el Flow P10 Nueva oportunidad. Las acciones rápidas P10 Espacio comercial están desplegadas; si no se añaden al diseño de página, el acceso funcional permanece en el enlace de la lista y los resultados del Flow.

La carrera reproducible entre peticiones HTTP está en `node scripts/acceptance.cjs`; la secuencia manual A/B no se presenta como prueba de simultaneidad.
