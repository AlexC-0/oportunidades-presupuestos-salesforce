# Demostración P10

Consultar STATUS y las evidencias fechadas para distinguir lo ejecutado por API de lo demostrado en Chrome. Verificar primero la vinculación privada del entorno. Reutilizar exclusivamente la ventana y las pestañas que ya tienen la conexión de Playwright. No abrir Chrome desde CLI ni conectar otra ventana durante la demostración. Las credenciales no se copian a capturas ni archivos.

## Recorrido inicial y regresiones

1. Con p10-commercial, abrir `/flow/P10_Start`. Crear una oportunidad ficticia, incorporar A × 2 y B × 1 y crear un presupuesto independiente.
2. En su espacio comercial, elegir editar línea y pulsar Siguiente; introducir A, cantidad 2 y descuento 10 %. Quote muestra 230 EUR y Opportunity mantiene 250 EUR.
3. Un descuento de 11 % sin motivo, cantidad 0 o descuento 20,01 debe rechazarse. Descuento 11 con motivo válido se admite.
4. Abrir pantallas A/B del mismo borrador. Guardar A y después B: B recibe información obsoleta. Esta secuencia comprueba una pantalla antigua, no simultaneidad.
5. Cambiar temporalmente A de 100 a 120 con el actor de catálogo. El borrador conserva su precio y señala diferencias. Solo Actualizar precios exige confirmación; al confirmar, actualiza explícitamente el borrador. Restaurar el catálogo al terminar.
6. El ejemplo C/D/E, una unidad cada uno al 20 % con motivo, conserva base 47,976 y presenta 47,98 frente a suma visible 47,97. La explicación de redondeo permanece en pantalla.

## Revisión comercial y versiones

1. En un borrador propio válido elegir Enviar a revisión. Debe mostrarse esta acción al comercial y no las decisiones del responsable. No se exige la confirmación de actualización de catálogo. Si el catálogo difiere, resolver primero esas diferencias mediante Actualizar precios.
2. El resultado pasa a En revisión y muestra solicitante, fecha y versión. Reabrir: la edición de líneas ya no aparece. Consultar contenido enviado muestra cabecera y líneas históricas completas.
3. Activar sucesivamente p10-supervisor mediante una sesión de actores con restauración garantizada. Es otra identidad; conservar el solicitante original. Abrir Presupuestos → P10 Pendientes de revisión. La lista muestra estado, importe, solicitante, fecha, revisión, origen y Abrir P10.
4. Abrir el enlace Abrir P10. El responsable ve Consultar contenido enviado, Aprobar y Rechazar. Elegir Aprobar o Rechazar y pulsar Siguiente: una pantalla específica exige motivo y no muestra confirmación de catálogo. Completar un motivo ficticio y continuar.
5. El resultado muestra decisión, motivo, responsable, fecha y versión revisada. Las líneas siguen bloqueadas. El responsable no puede editar el presupuesto ni usar la función comercial por tener lectura compartida.
6. Cambiar temporalmente A de 100 a 125. Consultar otra vez el contenido decidido: conserva nombres, descripción, precios e importe enviados, aunque el catálogo sea distinto.
7. Con p10-commercial, reabrir el origen aprobado o rechazado y elegir Crear nueva revisión. El resultado enlaza al borrador sucesor y a su origen. El nuevo borrador usa el catálogo actual, señala diferencias respecto al origen y conserva descuentos válidos. A × 2 al 10 % más B × 1 pasa de 230 a 275 EUR; el origen permanece en 230 y Opportunity en 250.
8. Repetir la solicitud o solicitar otra nueva sobre el mismo origen: devuelve el mismo sucesor. Editarlo y enviarlo otra vez a revisión. La nueva revisión no hereda la aprobación.
9. Si un producto está indisponible al crear sucesor, se explica el impedimento y no se crea una copia parcial. Restaurar catálogo y actividad inicial de actores al finalizar.

Las listas P10 Mis oportunidades, P10 Mis presupuestos y P10 Pendientes de revisión ofrecen acceso mediante Abrir P10. También se puede abrir directamente `/flow/P10_Workspace?recordId=<id-propio>`. Las acciones rápidas están desplegadas; su colocación en diseños estándar sigue sin configurarse. El botón estándar Nuevo no evita el protocolo: utilizar el Flow P10 Nueva oportunidad.

Las carreras HTTP reproducibles están en `node scripts/acceptance.cjs` y `node scripts/review-acceptance.cjs`: clientes independientes y Promise.all, resultados individuales y estado final persistido. No ejecutar a la vez dos sesiones que alternen actores. Las dos licencias obligan a demostrar funciones sucesivamente, sin presentar ese cambio como sesiones simultáneas.

Aprobación y rechazo expresan una decisión sobre el contenido conservado. La aceptación comercial y su aplicación a Opportunity quedan para la siguiente entrega.
