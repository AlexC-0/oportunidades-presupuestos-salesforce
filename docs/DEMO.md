# Demostración de la gestión comercial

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
3. Activar sucesivamente p10-supervisor mediante una sesión de actores con restauración garantizada. Es otra identidad; conservar el solicitante original. Abrir Presupuestos → Pendientes de revisión. La lista muestra estado, importe, solicitante, fecha, revisión, origen y Abrir espacio comercial.
4. Abrir el enlace Abrir espacio comercial. El responsable ve Consultar contenido enviado, Aprobar y Rechazar. Elegir Aprobar o Rechazar y pulsar Siguiente: una pantalla específica exige motivo y no muestra confirmación de catálogo. Completar un motivo ficticio y continuar.
5. El resultado muestra decisión, motivo, responsable, fecha y versión revisada. Las líneas siguen bloqueadas. El responsable no puede editar el presupuesto ni usar la función comercial por tener lectura compartida.
6. Cambiar temporalmente A de 100 a 125. Consultar otra vez el contenido decidido: conserva nombres, descripción, precios e importe enviados, aunque el catálogo sea distinto.
7. Con p10-commercial, reabrir el origen aprobado o rechazado y elegir Crear nueva revisión. El resultado enlaza al borrador sucesor y a su origen. El nuevo borrador usa el catálogo actual, señala diferencias respecto al origen y conserva descuentos válidos. A × 2 al 10 % más B × 1 pasa de 230 a 275 EUR; el origen permanece en 230 y Opportunity en 250.
8. Repetir la solicitud o solicitar otra nueva sobre el mismo origen: devuelve el mismo sucesor. Editarlo y enviarlo otra vez a revisión. La nueva revisión no hereda la aprobación.
9. Si un producto está indisponible al crear sucesor, se explica el impedimento y no se crea una copia parcial. Restaurar catálogo y actividad inicial de actores al finalizar.

Las listas Mis oportunidades, Mis presupuestos y Pendientes de revisión ofrecen acceso mediante Abrir espacio comercial. También se puede abrir directamente `/flow/P10_Workspace?recordId=<id-propio>`. Las acciones rápidas están desplegadas; su colocación en diseños estándar sigue sin configurarse. El botón estándar Nuevo no evita el protocolo: utilizar el Flow Nueva oportunidad.

Las carreras HTTP reproducibles están en `node scripts/acceptance.cjs` y `node scripts/review-acceptance.cjs`: clientes independientes y Promise.all, resultados individuales y estado final persistido. No ejecutar a la vez dos sesiones que alternen actores. Las dos licencias obligan a demostrar funciones sucesivamente, sin presentar ese cambio como sesiones simultáneas.

Aprobación y rechazo expresan una decisión interna sobre el contenido conservado. El resultado comercial y su aplicación se demuestran en el recorrido siguiente, como hechos separados.

## Resultado comercial y aplicación del presupuesto

1. Preparar un fixture nuevo: Opportunity con A × 2 a 100 y B × 1 a 50, Amount 250. Quote independiente, descuento 10 % en A, total 230. Enviar y aprobar con otra identidad. Conservar su decisión, motivo y huella. El resultado comercial debe mostrar Pendiente.
2. Cambiar temporalmente el catálogo A a 125. Con comercial propietario, abrir el Quote aprobado y elegir Previsualizar aceptación y aplicación. La pantalla compara importe actual 250 con aprobado 230, cantidades, precios brutos, descuentos y líneas; conserva el precio aprobado 100.
3. Completar motivo o referencia ficticios y marcar la confirmación de los cambios concretos. Al continuar se confirma la aceptación junto con la aplicación. Quote.Status sigue Aprobado; el resultado es Aceptado y señala su aplicación vigente. Opportunity.Amount pasa a 230, A conserva UnitPrice 100 y Discount 10, y la etapa se mantiene.
4. Abrir la oportunidad: el espacio muestra productos e importes persistidos y enlace a la propuesta aplicada vigente. Ya no ofrece incorporar productos ni crear un presupuesto desde ellos. Para modificar la venta, abrir la vigente y crear su revisión sucesora.
5. En otro presupuesto aprobado preparado con datos separados, elegir Registrar resultado no aceptado. Introducir motivo ficticio. Se conserva la aprobación y no cambian productos, Amount, versión ni referencia vigente de su oportunidad.
6. Con responsable, consultar el presupuesto aplicado y elegir Consultar resultado y evidencia de aplicación. Debe mostrar quién aprobó y quién registró el resultado, fecha, motivo, importes anterior/posterior, huella y líneas conservadas. No ofrece registrar aceptación o no aceptación.
7. Si la evidencia supera 20 filas, usar Siguiente página de evidencia. Cada página conserva la descripción y los decimales completos; Volver al presupuesto abre el contexto comercial. La lista Resultados comerciales permite consultar aplicaciones históricas y resultados sin aplicación.
8. Crear una revisión sucesora de la vigente. Usa catálogo actual, conserva descuentos válidos y exige otra aprobación. Se puede retirar una línea del borrador mediante la acción específica, incluso si su entrada ya no está activa. Previsualizar la sustitución muestra incorporaciones, retiradas y cambios; la confirmación es nueva y concreta.
9. Aplicar la sucesora aprobada. Cambia la referencia vigente, conservando aceptación y evidencia anteriores. Consultar aplicaciones históricas y navegar por los enlaces de origen/sucesor. Un reintento de la aplicación anterior devuelve un recibo histórico y no deshace la sustitución.
10. Restaurar los valores de catálogo y actividad inicial de los actores mediante limpieza garantizada. No modificar fixtures ni evidencias de las ejecuciones previas.

Las vistas Mis presupuestos, Pendientes de revisión, Aprobados pendientes de resultado y Resultados comerciales distinguen revisión, resultado, importe y vigencia. Mis oportunidades muestra su propuesta aplicada. Los enlaces del Flow mantienen acceso funcional sin requerir colocar acciones rápidas en diseños estándar.

Las carreras reproducibles de aplicación están en `node scripts/application-acceptance.cjs`: aceptaciones idénticas, aceptación contra no aceptación, dos propuestas sobre la misma oportunidad, aplicación contra modificación admitida y disponibilidad concurrente. Son solicitudes independientes; el cambio entre comercial y responsable es sucesivo por licencias.

La instalación aislada y el cierre técnico de V1 se documentan en la instalación aislada y en la matriz final. Facturación, firma y comunicaciones permanecen fuera del recorrido.
## Demostración final en instalación nueva

Seleccionar P10_ENV=validation y comprobar la vinculación nueva. Los datos y las identidades de p10-dev permanecen separados. El acceso principal es `/flow/P10_Start`, las listas comerciales y sus enlaces Abrir espacio comercial; no requiere colocar acciones rápidas en diseños estándar.

Para instalaciones nuevas, A es Asesoría comercial, B es Formación de equipos comerciales, C es Guía de ventas, D es Plantillas de presupuestos, E es Material de formación y T es Muestra de material comercial. Las letras son las claves de catálogo conservadas para reproducir los importes; los registros ya instalados pueden conservar sus nombres históricos. Esta guía describe el recorrido previsto con los textos actuales; la demostración del 4/12/2026 mantiene su procedencia y no se repite en la revisión local.

Para una repetición manual con dos licencias, mantener `node scripts/demo-session.cjs` abierto. Los comandos commercial, supervisor y catalog alternan solo actores propios; close restaura la actividad inicial. Autenticar la función activa en la misma pestaña Chrome. El primer acceso puede exigir seguridad personal del actor ficticio; no registrar valores ni capturar el formulario cumplimentado.

A. Comercial crea una oportunidad ficticia, añade A×2 y B×1 y crea el presupuesto. Edita A al 10 % y envía a revisión. Debe conservar Opportunity a 250 y Quote a 230.
B. Supervisor abre la propuesta enviada, consulta su contenido y aprueba con motivo ficticio. No debe mostrar edición ordinaria ni acciones comerciales.
C. Comercial previsualiza la aprobación, confirma productos/importes concretos y registra aceptación. Un catálogo A posterior a 125 no revaloriza el precio aprobado 100.
D. La oportunidad conserva etapa y queda a 230 con descuento nativo, enlace a la vigente y menú sin incorporación/copia contradictorias.
E. Supervisor consulta aprobación, resultado, identidades, fechas y evidencia separados; abre las listas de resultados y pendientes pertinentes.
F. Comercial crea la sucesora, modifica una cantidad y vuelve a enviarla. Otra identidad la aprueba. Comercial confirma y sustituye la propuesta vigente. El origen mantiene aceptación, contenido y evidencia.
G. Otro fixture aprobado registra No aceptado mediante el comercial y conserva productos e importe de Opportunity.
H. En el fixture de 200 líneas, consultar la evidencia y usar Siguiente página y Volver al presupuesto. Consultar el historial de la oportunidad y navegar por origen/sucesor. Las 20 páginas completas de cada aplicación se verifican además por API.

Al terminar, restaurar catálogo y actividad inicial, contrastar preservación del entorno original y consultar la matriz final. STATUS y la evidencia de instalación aislada distinguen pasos realmente demostrados por interfaz de los comprobados por Apex/API.
