# Instalación P10

Solo se admite una organización aislada creada para P10. No usar destinos compartidos ni alias de otros proyectos como autorización. Los ejemplos requieren PowerShell, Node.js 24 y Salesforce CLI autenticada; los scripts API utilizan la sesión únicamente en memoria y la autenticación estándar de CLI.

1. Ejecutar `sf org list --json` sin publicar datos de autenticación. Elegir explícitamente el Dev Hub comprobado y consultar `sf org list limits --target-org <dev-hub>`.
2. Crear el entorno: `sf org create scratch --target-dev-hub <dev-hub> --definition-file config/project-scratch-def.json --alias p10-dev --duration-days 30 --wait 10`. No fijar destino global.
3. Contrastar el ID devuelto por `SELECT Id, Name FROM Organization` en p10-dev con `ScratchOrgInfo.ScratchOrg` en el Dev Hub. Registrar alias, ID y caducidad solo en `.local`. No continuar si los IDs no coinciden.
4. Inspeccionar edición, API, moneda, Quotes, objetos, licencias, automatizaciones y acceso. `node scripts/inspect.cjs` comprueba la moneda sin imprimir sesiones. Conservar recuperaciones de inspección en `.local`, separadas del código desplegable.
5. Ejecutar `npm ci`, `npm test` y `npm run convert`. La conversión no compila Apex ni acredita ejecución en Salesforce.
6. Desplegar: `sf project deploy start --manifest manifest/package.xml --target-org p10-dev --test-level RunSpecifiedTests --tests P10_CommercialServiceTest --wait 10`. El manifiesto incluye Quotes habilitado, campos propios, servicio, triggers, Flows, permisos, listas y acceso supervisado P10. No utilizar esta instalación en una organización compartida.
7. Dar a la cuenta técnica únicamente el permiso auxiliar de sembrado: `sf org assign permset --target-org p10-dev --name P10_Installer`.
8. Crear el comercial restringido con `node scripts/create-commercial.cjs`. Perfil Minimum Access - Salesforce y conjunto P10_Commercial. El script asigna permisos antes de autenticar: el comando de creación de CLI intenta autenticar antes y puede fallar por API deshabilitada. Solo se retira un intento incompleto si su identidad está comprobada como propia P10.
9. Ejecutar `node scripts/seed.cjs` dos veces. El catálogo incluye A 100, B 50, C/D/E 19,99 y T 0,05 EUR. Los nuevos productos operativos requieren código con prefijo P10-. Product2 tiene clave externa única P10; cada producto utiliza una entrada estándar. No se restablecen silenciosamente precios de entradas ya existentes. El sembrado verifica triggers y Flows activos antes de cargar datos.
10. Ejecutar `node scripts/acceptance.cjs` como comercial y `node scripts/actors.cjs` para responsable y catálogo. Consultar `.local/acceptance.json` y `.local/actors.json`. Estas pruebas generan datos ficticios; no son una limpieza de datos anteriores.

La organización inspeccionada dispone de dos licencias Salesforce, una ocupada por la cuenta técnica. Las funciones adicionales se validan sucesivamente, con identidades propias P10. El script de actores mantiene la cuenta técnica activa y restaura el comercial al finalizar. No permite desactivar identidades ajenas a este entorno. Los alias existentes se reutilizan. Los intentos incompletos propios conservados permanecen inactivos.

Comercial: CRUD comercial mínimo, catálogo de lectura, permiso de acción P10_Sell, acceso Apex, Lightning Experience y pestañas de oportunidades y presupuestos. Responsable: Lightning Experience, lectura comercial, permiso P10_Supervise y pertenencia al grupo P10_Supervisors. El grupo recibe lectura solo de oportunidades gestionadas y Quote hereda el acceso. Catálogo: mantenimiento de Product2, Pricebook2 y PricebookEntry, sin permisos de acción comercial. No se conceden ViewAll ni ModifyAll a estas funciones.

El primer acceso visual puede exigir contraseña y pregunta de seguridad del actor ficticio. Completar ese paso con valores aleatorios privados; no capturar ni versionar el formulario. La sesión de CLI permite después abrir el Flow sin publicar credenciales.

El acceso privado de Opportunity se configura al crear la scratch org. No se reemplazan perfiles, roles ni reglas de otras organizaciones. La configuración de Quotes utiliza QuoteSettings; no se añade otro objeto comercial ni licencias de pago.

El seguimiento local de Salesforce CLI está desactivado en la organización de validación tras un fallo de su índice privado. Se despliega explícitamente mediante el manifiesto; el índice Git del proyecto no se ha modificado. Una organización nueva puede mantener su seguimiento normal.

La evidencia y los pendientes efectivos están en STATUS y docs/evidence/delivery-1.md. No se incluyen IDs, credenciales ni identidades como dependencias del código.
