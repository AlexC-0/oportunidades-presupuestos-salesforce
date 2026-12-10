# Decisiones técnicas

## Objetos e interfaz

Se utiliza Quote estándar. Quotes está habilitado en la scratch org comercial. La creación estándar desde la interfaz permite copiar productos de oportunidad [1]; una inserción Apex no ejecuta esa interacción visual. La copia explícita del servicio está cubierta por pruebas que comprueban dos líneas, cantidades y ausencia de duplicados. No se activa sincronización.

Screen Flows ejecutan acciones específicas. Las listas propias incorporan enlaces al espacio comercial e importes estándar. No se necesita LWC para el formulario secuencial. Cada ejecución de Flow modifica una vez y permite abrir de nuevo el espacio de trabajo; su clave estable es InterviewGuid. La selección de acción se resuelve mediante Decision y Assignment después de la pantalla inicial. Solo después se piden datos de línea, confirmación de catálogo o motivo, según la acción. No se depende de una fórmula reactiva que combine componentes condicionales de la misma pantalla.

## Autoridad monetaria y redondeo

UnitPrice es la referencia histórica almacenada en la línea. Salesforce calcula TotalPrice y los totales de Quote; el cliente no envía importes. Se utiliza Decimal en validación Apex. P10_Total__c referencia TotalPrice para presentarlo en listas, sin otra fórmula monetaria de negocio.

La documentación indica agregación antes del redondeo [2]. Las pruebas Apex observan tres líneas a 19,99 y descuento 20 %: SOQL devuelve 47,976; presentación monetaria 47,98; suma de tres cifras visibles 15,99 = 47,97. La pantalla explica la diferencia. HALF_UP a dos decimales se aplica únicamente al texto visible, sin escribir campos calculados ni sumar líneas previamente redondeadas.

## Catálogo e historia

Las líneas conservan nombre, código y descripción completos en campos almacenados y el precio en UnitPrice. No dependen exclusivamente de fórmulas sobre el catálogo actual. Cambiar catálogo no modifica borradores ni oportunidad. REFRESH compara una huella de las diferencias mostradas, exige confirmación y versión vigente y sustituye los valores de referencia explícitamente. Los campos históricos reflejan la última actualización confirmada; el registro técnico conserva la respuesta original de cada acción. La revisión comercial añade versiones enviadas protegidas; la aplicación del presupuesto incorpora evidencia y procedencia de la aplicación transaccional a Opportunity.

El catálogo operativo se identifica por códigos Product2.ProductCode con prefijo P10-. La selección del Flow excluye entradas ajenas a ese ámbito y el servicio revalida el prefijo. No se admiten nuevas incorporaciones de productos, entradas o listas inactivos o incompatibles. Una línea existente del presupuesto admite cambios de cantidad o descuento aunque el catálogo esté inactivo. REFRESH exige disponibilidad actual de todas las entradas. Las cantidades de oportunidad existentes conservan el precio previo cuando se repite su incorporación.

## Acceso y operaciones privilegiadas

Clases con contexto de compartición explícito. Lecturas comerciales WITH USER_MODE, permisos funcionales por acción y comprobación de propiedad antes de escribir o devolver una repetición. Los campos técnicos son de lectura para las funciones comerciales. Las escrituras SYSTEM_MODE están limitadas al servicio, que construye cada registro y no acepta SObjects arbitrarios. Los bloqueos técnicos usan WITH SYSTEM_MODE después de autorizar por USER_MODE y revalidan propiedad y estado tras bloquear.

Las oportunidades se crean con acceso privado. Quote hereda acceso del padre. El grupo público P10_Supervisors recibe lectura de oportunidades con P10_Managed__c mediante P10_Supervised. Se añaden únicamente los responsables propios al grupo. No se modifican jerarquías ni roles. Los conjuntos no conceden ViewAll ni ModifyAll. El permiso de catálogo no concede P10_Sell ni P10_Supervise. El conjunto de instalación habilita el identificador de sembrado para la cuenta técnica.

Los triggers cubren inserción, actualización, eliminación y restauración en los cuatro objetos gestionados. El presupuesto también se considera gestionado cuando su oportunidad está gestionada aunque una creación directa omita la marca. Las funciones comerciales tampoco pueden crear registros sin marca ni escribir sobre registros ajenos al protocolo para eludirlo. Se rechazan cambios directos de padre, propietario, estado, lista, precio, claves y versiones. Opportunity.SyncedQuoteId se rechaza para oportunidades o presupuestos gestionados. Las transiciones de revisión se permiten solo con autorizaciones internas acotadas por registro, valores y campos; el indicador de escritura del servicio de borrador no las autoriza.

## Idempotencia y concurrencia

La clave SHA-256 combina actor, acción, padre y clave externa de solicitud. La huella del contenido incluye argumentos y versión esperada, con normalización decimal sin redondear ni descartar cifras significativas. Se ignoran solo ceros decimales finales; una diferencia de 0,00000001 sigue siendo otro contenido. Una clave única persistente limita las solicitudes; las líneas tienen clave única padre:entrada. La misma solicitud devuelve la respuesta original tras revalidar acceso; otro contenido con la misma clave se rechaza.

Las operaciones sobre Quote bloquean primero Opportunity y después Quote con FOR UPDATE; las operaciones sobre Opportunity comienzan por ese padre. La versión agregada se incrementa junto con las líneas. Una pantalla obsoleta no sobrescribe otra. Las creaciones simultáneas sin padre se protegen mediante la clave persistente: una colisión puede devolver un error de duplicado y debe reintentarse con exactamente la misma clave y contenido. Las acciones con padre serializan reintentos sobre el bloqueo.

Cada llamada establece un savepoint; cualquier fallo revierte cabecera, líneas, versión y solicitud. Se admite una acción de interfaz por transacción. La prueba masiva comprueba los triggers con 200 líneas en diez presupuestos; no equivale a una API pública de edición masiva.

## Referencias oficiales

1. [Crear y gestionar presupuestos](https://help.salesforce.com/s/articleView?id=sf.quotes_create.htm&language=en_US&type=0).
2. [Cálculo y agregación de importes](https://help.salesforce.com/s/articleView?id=000385918&language=en_US&type=1).
3. [Modos explícitos de acceso Apex](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexref/apex_classes_enforce_usermode.htm).
4. [Configuración de Quotes](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-quotesettings.html).
5. [Definición de scratch org](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-dev-scratch-orgs-def-file.html).
6. [Sincronización estándar](https://help.salesforce.com/s/articleView?id=sales.quotes_synch_overview.htm&language=en_US&type=5).

7. [Decimal y representación sin notación científica](https://developer.salesforce.com/docs/platform/apex-ref/references/apex-ref/apex-methods-system-decimal.html).

API fijada en 66.0, compatible con la instancia 68.0 inspeccionada. Las lecturas comerciales y las escrituras sensibles explicitan el modo de acceso; los contextos de compartición están declarados. Los valores predeterminados documentados para API posteriores no se aplican por suposición a fuentes 66.0.

## Revisión comercial e inmutabilidad

El contenido es el propio Quote y sus QuoteLineItem protegidos, con nombre de oportunidad conservado, moneda, revisión, solicitante y fecha. No se sustituye por un hash ni por un resumen JSON. La descripción histórica usa LongTextArea, se copia íntegra y se consulta explícitamente con READ_REVIEW. La prueba copia la longitud completa admitida por Product2.Description, sin recortes en producción. Los importes estándar se conservan con su precisión; el texto monetario se redondea solo para presentación.

La huella SHA-256 ordena cabecera, identificación, solicitante, fecha y líneas persistidas; excluye los campos que cambian mediante la decisión. Se comprueba antes de decidir, consultar o crear sucesor. El resultado idempotente es un recibo breve; la consulta completa se obtiene de los registros protegidos, evitando truncar contenido dentro de P10_Request__c.

P10_ReviewService mantiene with sharing, autoriza acceso mediante USER_MODE, bloquea y revalida. La decisión necesita P10_Review, motivo, estado pendiente, versión vigente y una identidad distinta de propietario comercial, propietario del presupuesto y solicitante. Un responsable con acceso compartido solo de lectura no puede actualizar el registro desde una clase with sharing aunque use SYSTEM_MODE. Por ello una clase privada without sharing realiza exclusivamente la actualización de decisión construida internamente: exige permiso, capacidad privada del registro, transición/versión y lista fija de campos. No expone un escritor genérico, no recibe SObjects del cliente ni concede CRUD de edición al responsable [3, 8].

Las capacidades de transición son privadas, limitadas a ID y valores concretos, y se retiran en finally. El guard compara todos los campos comerciales no derivados; no acepta cambios colaterales de padre, propietario, lista, marca ni claves. La protección cubre insert/update/delete/undelete de cabeceras y líneas, incluyendo cambios de padre. El registro idempotente admite únicamente inserciones exactas del servicio y queda bloqueado frente a alteración, eliminación y restauración.

SUBMIT valida todas las líneas y el catálogo actual, exige resolver diferencias con REFRESH confirmado, conserva contenido/solicitante/versión y cambia estado en la misma transacción que el recibo. Una decisión posterior utiliza el contenido conservado: no necesita que el catálogo siga igual para aprobar o rechazar. Esa aprobación no aplica la propuesta a Opportunity.

Los estados nativos comprobados están en castellano. El servicio reconoce valores ingleses y castellanos, elige valores activos y no modifica valores globales de Quote.Status. La interfaz ofrece acciones según función y estado; solo REFRESH exige confirmación de actualización de catálogo.

NEW_REVISION exige origen aprobado o rechazado, integridad y disponibilidad actual de todas las entradas. Crea otro Quote en borrador con origen, número de revisión, precios y descripciones actuales, manteniendo cantidades y descuentos válidos. La consulta señala diferencias respecto al origen. Un producto indisponible impide toda la copia. P10_SuccessorKey__c es único por origen y se consulta bajo el mismo bloqueo: un reintento o una segunda solicitud concurrente devuelve el sucesor existente. El origen nunca se reabre ni se sobrescribe. La nueva revisión debe enviarse de nuevo.

Envío, decisión y sucesor extienden el protocolo de clave por actor/acción/raíz, huella de argumentos y versión esperada. Se revalida acceso antes del replay y se resuelve una repetición legítima antes de exigir el estado nuevo. Todos los cambios y recibos comparten savepoint. El contrato sigue siendo una acción por transacción; los lotes de 200 comprueban denegación de entradas alternativas, no una API masiva permitida.

## Vinculación de entorno

La configuración privada fija IDs de organización, cuenta técnica, Dev Hub, registro scratch y actores. La sesión viva, la procedencia y la caducidad se contrastan antes de escribir. Cada actor se contrasta con la misma organización, la autenticación local y User.Id. Una discrepancia bloquea la petición antes de enviarla. El despliegue deriva el usuario técnico de esa sesión comprobada y pasa destino explícito; no depende del alias global. La prueba API cambia temporalmente el ID privado por uno sintético, comprueba el rechazo previo y restaura el archivo exacto.

Solo se alternan actores vinculados y se restaura su actividad inicial en finally. Las carreras usan dos conexiones HTTP independientes de una misma función; el cambio entre comercial y responsable es sucesivo por licencias. No se presenta ese cambio de función como simultaneidad.

8. [Compartición y modos de acceso](https://developer.salesforce.com/docs/platform/apex-dev/references/apex-dev/apex-security-sharing-chapter.html).
9. [Bloqueo de registros](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexref/langCon_apex_locking_statements.htm).
10. [QuoteLineItem estándar](https://developer.salesforce.com/docs/platform/object-reference/references/standard-objects/object-quotelineitem.html).

Referencias 3, 8, 9 y 10 consultadas el 4/12/2026; decisiones verificadas mediante compilación, pruebas Apex y operaciones reales en la versión fuente indicada.

La demostración detectó que la fórmula de selección de la primera implementación mostraba la opción elegida pero enviaba una acción no válida. El servidor rechazó la llamada sin cambiar el borrador. Se sustituyó por asignaciones explícitas y pantallas de datos separadas, conservando el servicio y sus comprobaciones. La [documentación de visibilidad de Flow](https://help.salesforce.com/s/articleView?id=sf.flow_considerations_design_conditional_visibility.htm&language=en_US&type=5) recoge las restricciones de los recursos usados en una misma pantalla; la validación efectiva del recorrido se registra en la evidencia de revisión comercial.

## Resultado comercial y aplicación del presupuesto

Quote.Status sigue representando revisión interna. P10_Outcome__c registra Pendiente, Aceptado o No aceptado, con identidad, nombre conservado, fecha y motivo propios. Un valor anterior vacío se presenta como pendiente mediante fórmulas, sin rellenar identidades ni alterar la aprobación. Las listas distinguen revisión, resultado y vigencia.

P10_ApplicationService conserva with sharing, autoriza acceso mediante USER_MODE, exige P10_Sell y propiedad tanto de Quote como de Opportunity. Registrar el resultado es una acción específica; los campos técnicos permanecen de lectura. Para aplicar exige además permisos comerciales de oportunidad y productos. Supervisor consulta evidencia heredando el acceso de la oportunidad, sin recibir escritura general.

OpportunityLineItem.Discount figuraba en FieldDefinition, pero no era accesible en la sesión técnica. Conceder lectura en los conjuntos propios hizo disponible el campo en Apex/REST. Se declaró también lectura de TotalPrice, Description y ServiceDate para los actores que consultan el antes/después. No se modifican perfiles.

Una prueba real con rollback verificó UnitPrice 100, Quantity 2, Discount 10 → TotalPrice 180; con B 50, Amount 230. Tres líneas a 19,99 y Discount 20 conservan 15,992 por línea y Amount 47,976. La aplicación escribe precio bruto, cantidad y descuento estándar; nunca escribe TotalPrice junto con UnitPrice, ni usa un precio neto previamente redondeado. Después del DML compara cada línea, sus referencias y Opportunity.Amount con el neto estándar aprobado [11, 12].

La disponibilidad actual no cambia la autoridad del precio aprobado. La operación revalida producto, entrada y lista activos y compatibles, EUR y organización sin multimoneda, caducidad, oportunidad abierta y ausencia de sincronización. Detecta impuestos, gastos y calendarios incompatibles. Conserva StageName y comprueba su valor tras el DML.

## Confirmación, bloqueo y sustitución

El orden comienza por Opportunity y después Quote. Se comprueba acceso antes de bloquear y se revalidan propiedad y estado. La confirmación recibe versión de Quote, versión de Opportunity, propuesta vigente esperada y SHA-256 de los datos previsualizados, incluyendo líneas actuales y huella aprobada. Un cambio relevante obliga a recargar; la operación no reemplaza silenciosamente lo confirmado.

Para disponibilidad se comprueba lectura y luego se bloquean Pricebook2, Product2 y PricebookEntry necesarios, volviendo a consultar los productos actuales antes de comprobar la huella. Los bloqueos de esos registros impiden cambios de disponibilidad durante la transacción. No garantizan disponibilidad permanente después del commit: una desactivación posterior no borra una aceptación histórica. Una contención de bloqueo puede producir un error y exigir reintento; no se afirma ausencia universal de interbloqueos de operaciones externas [9].

Se conservan los IDs de las líneas coincidentes, se actualizan sus datos y procedencia, se incorporan las nuevas y se retiran solo las ausentes en el objetivo. Las capacidades privadas comparan IDs y valores calculados de la operación; el indicador de escritura ordinaria no autoriza borrados. Los totales derivados nativos se verifican después de persistir, sin sustituirlos por una fórmula propia.

P10_CurrentQuote__c y P10_CurrentApplication__c definen la única propuesta vigente. Una sustitución requiere que la nueva propuesta aprobada descienda de la vigente en la cadena de revisiones. Se admiten revisiones intermedias no aplicadas; no se puede regresar a un antecesor. La confirmación vincula la referencia vigente concreta. Las anteriores conservan resultado, actor, fecha, motivo y aplicación.

ADD_OPP y CREATE_QUOTE quedan bloqueados después de aplicar y el Flow ofrece abrir la propuesta vigente y preparar su revisión. Antes de aplicar, CREATE_QUOTE copia también el descuento y justificación disponibles, evitando reiniciarlos a cero. REMOVE_LINE permite retirar una línea de un borrador propio con versión, bloqueo y clave persistente; no habilita eliminación directa ni de líneas revisadas.

## Evidencia y recibos

P10_Application__c registra presupuesto/versión y huella aplicados, oportunidad, propuesta vigente anterior, identidad, fecha, motivo e importes precisos anterior/posterior. Sus registros hijos conservan cada línea Antes y Después, ID de línea resultante y de origen, entrada, nombres, códigos, descripción íntegra, cantidad, precio bruto, descuento, neto, justificación, descripción estándar, fecha y orden. Los decimales de evidencia se representan como texto canónico sin pérdida de cifras; son evidencia, no otro motor monetario.

Ambos objetos heredan acceso de Opportunity mediante relaciones maestro-detalle y solo conceden lectura a las funciones comerciales y técnicas pertinentes. Sus guards permiten únicamente inserciones exactas del servicio y bloquean cambios, eliminación y restauración. Se conserva el antes de la primera sustitución sin depender de recuperar registros borrados.

La consulta se pagina en bloques de 20 líneas; no corta descripciones ni omite silenciosamente el resto. P10_ApplicationHistory permite continuar y volver al presupuesto. La operación mantiene un límite explícito de 200 líneas objetivo y 200 previas, acorde con el ámbito del presupuesto; la evidencia puede contener hasta 400 filas. Un lote representativo permitido no convierte la interfaz en una API masiva de acciones.

Aceptación, productos, evidencia, resultado, versiones, referencia vigente y recibo comparten savepoint. No aceptado solo modifica el resultado del presupuesto y su versión, preservando Opportunity. Los reintentos se resuelven tras revalidar permiso/acceso y antes de exigir el estado nuevo. El recibo conserva su aplicación original; en una repetición se etiqueta como histórico y se consulta por separado la referencia vigente actual. Nunca vuelve a aplicar ni deshace sustituciones.

11. [OpportunityLineItem y reglas de UnitPrice, TotalPrice y Discount](https://developer.salesforce.com/docs/platform/object-reference/references/standard-objects/object-opportunitylineitem.html).
12. [Agregación de Amount y TotalPrice antes de redondear](https://help.salesforce.com/s/articleView?id=000385918&language=en_US&type=1).
13. [Moneda predeterminada y organización con multimoneda](https://developer.salesforce.com/docs/platform/apex-ref/references/apex-ref/apex-methods-system-userinfo.html).

Referencias de aplicación consultadas el 4/12/2026. La prueba monetaria temporal se conserva en .local/monetary-probe-delivery-3.json; resultados completos y límites efectivos en la evidencia de aplicación del presupuesto.
## Instalación aislada y límite

P10_ENV selecciona development o validation con alias, vínculo y raíz de evidencias distintos. Un valor desconocido o una configuración de otro entorno se rechazan. La selección no reasigna alias existentes. La comprobación negativa que altera temporalmente un vínculo utiliza únicamente el archivo seleccionado y lo restaura en finally.

El aprovisionamiento inicial utiliza provision.cjs, separado de connect.cjs. Antes de existir actores, la confianza se obtiene del ID devuelto por la creación, contrastado con identidad SOAP y registro activo concreto del Dev Hub. Solo después de comprobar los tres actores propios se crea el vínculo completo ordinario. Las operaciones ordinarias conservan sus controles y no habilitan altas genéricas de usuarios. No se copian datos ni configuración privada del entorno anterior.

La cuota se consulta antes de crear; una instalación ya vinculada se verifica y reutiliza. No se eliminan recursos para liberar cuota. La creación del actor y su autenticación/asignación son pasos distintos: se conserva el ID creado para completar postcondiciones comprobables tras una respuesta parcial, sin crear otra identidad. Se refresca la caché local de alias después de una operación CLI externa. Los permisos y la pertenencia al grupo se comprueban antes de insertar, y el sembrado solo crea productos/entradas ausentes sin reiniciar cambios existentes.

El límite de 200 líneas se expresa también en las entradas ordinarias: una incorporación número 201 y una copia de más de 200 líneas se rechazan antes del DML. La aplicación conserva su revalidación independiente de 200 objetivo y 200 previas. La prueba Apex permitida de 200 y la prueba API persistida se diferencian de los lotes denegados y de la preparación de fixtures; sus resultados efectivos se registran en la evidencia final.

Las fechas de consulta se presentan en la zona del actor de forma consistente. Un descuento nativo ausente se presenta como cero en la comparación, preservando el valor original en las huellas y evidencia. La oportunidad muestra el nombre de la propuesta vigente además del enlace. Estos ajustes de presentación no reescriben hechos históricos.

El acceso operativo principal utiliza listas y Screen Flows. Las acciones rápidas desplegadas no son una dependencia del procedimiento ni se presupone su colocación en diseños estándar. La validación visual conserva la ventana/pestaña ya conectadas y evita almacenar enlaces de sesión.

Referencias oficiales de aprovisionamiento consultadas el 4/12/2026:

- [Definición de scratch org](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-dev-scratch-orgs-def-file.html).
- [Usuarios y licencias de scratch org](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-dev-scratch-orgs-users.html).
- [Definiciones de usuario](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-dev-scratch-orgs-users-def-file.html).

El cierre técnico depende de los nueve criterios y de la instalación limpia realmente comprobada. No equivale a commit, publicación, CI ni despliegue público. La ficha de evidencia profesional describe un proyecto propio de validación con datos ficticios.

El selector de catálogo usa FlowDynamicChoiceSet, con máximo nativo de 200 opciones por consulta. La demostración operativa usa los seis productos base; el lote con catálogo adicional se prepara y comprueba por API. No se atribuye a esa prueba selección visual íntegra de más de 200 entradas ni se reduce el límite de aplicación de 200 líneas. Referencia: [FlowDynamicChoiceSet y su límite](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-flow.html), consultada el 4/12/2026.
