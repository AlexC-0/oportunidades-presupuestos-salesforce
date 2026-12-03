# Decisiones técnicas

## Objetos e interfaz

Se utiliza Quote estándar. Quotes está habilitado en la scratch org P10. La creación estándar desde la interfaz permite copiar productos de oportunidad [1]; una inserción Apex no ejecuta esa interacción visual. La copia explícita del servicio está cubierta por pruebas que comprueban dos líneas, cantidades y ausencia de duplicados. No se activa sincronización.

Screen Flows ejecutan acciones específicas. Las listas propias incorporan enlaces al espacio comercial e importes estándar. No se necesita LWC para el formulario secuencial. Cada ejecución de Flow modifica una vez y permite abrir de nuevo el espacio de trabajo; su clave estable es InterviewGuid.

## Autoridad monetaria y redondeo

UnitPrice es la referencia histórica almacenada en la línea. Salesforce calcula TotalPrice y los totales de Quote; el cliente no envía importes. Se utiliza Decimal en validación Apex. P10_Total__c referencia TotalPrice para presentarlo en listas, sin otra fórmula monetaria de negocio.

La documentación indica agregación antes del redondeo [2]. Las pruebas Apex observan tres líneas a 19,99 y descuento 20 %: SOQL devuelve 47,976; presentación monetaria 47,98; suma de tres cifras visibles 15,99 = 47,97. La pantalla explica la diferencia. HALF_UP a dos decimales se aplica únicamente al texto visible, sin escribir campos calculados ni sumar líneas previamente redondeadas.

## Catálogo e historia

Las líneas conservan nombre, código y descripción completos en campos almacenados y el precio en UnitPrice. No dependen exclusivamente de fórmulas sobre el catálogo actual. Cambiar catálogo no modifica borradores ni oportunidad. REFRESH compara una huella de las diferencias mostradas, exige confirmación y versión vigente y sustituye los valores de referencia explícitamente. Los campos históricos reflejan la última actualización confirmada; el registro técnico conserva la respuesta original de cada acción. La auditoría completa de todas las versiones queda pendiente.

El catálogo operativo se identifica por códigos Product2.ProductCode con prefijo P10-. La selección del Flow excluye entradas ajenas a ese ámbito y el servicio revalida el prefijo. No se admiten nuevas incorporaciones de productos, entradas o listas inactivos o incompatibles. Una línea existente del presupuesto admite cambios de cantidad o descuento aunque el catálogo esté inactivo. REFRESH exige disponibilidad actual de todas las entradas. Las cantidades de oportunidad existentes conservan el precio previo cuando se repite su incorporación.

## Acceso y operaciones privilegiadas

Clases con contexto de compartición explícito. Lecturas comerciales WITH USER_MODE, permisos funcionales por acción y comprobación de propiedad antes de escribir o devolver una repetición. Los campos técnicos son de lectura para las funciones comerciales. Las escrituras SYSTEM_MODE están limitadas al servicio, que construye cada registro y no acepta SObjects arbitrarios. Los bloqueos técnicos usan WITH SYSTEM_MODE después de autorizar por USER_MODE y revalidan propiedad y estado tras bloquear.

Las oportunidades se crean con acceso privado. Quote hereda acceso del padre. El grupo público P10_Supervisors recibe lectura de oportunidades con P10_Managed__c mediante P10_Supervised. Se añaden únicamente los responsables propios al grupo. No se modifican jerarquías ni roles. Los conjuntos no conceden ViewAll ni ModifyAll. El permiso de catálogo no concede P10_Sell ni P10_Supervise. El conjunto de instalación habilita el identificador de sembrado para la cuenta técnica.

Los triggers cubren inserción, actualización, eliminación y restauración en los cuatro objetos gestionados. El presupuesto también se considera gestionado cuando su oportunidad es P10 aunque una creación directa omita la marca. Las funciones P10 tampoco pueden crear registros sin marca ni escribir sobre registros ajenos al protocolo para eludirlo. Se rechazan cambios directos de padre, propietario, estado, lista, precio, claves y versiones. Opportunity.SyncedQuoteId se rechaza para oportunidades o presupuestos P10. Las acciones de estados posteriores no están disponibles.

## Idempotencia y concurrencia

La clave SHA-256 combina actor, acción, padre y clave externa de solicitud. La huella del contenido incluye argumentos y versión esperada, con normalización decimal sin redondear ni descartar cifras significativas. Se ignoran solo ceros decimales finales; una diferencia de 0,00000001 sigue siendo otro contenido. Una clave única persistente limita las solicitudes; las líneas tienen clave única padre:entrada. La misma solicitud devuelve la respuesta original tras revalidar acceso; otro contenido con la misma clave se rechaza.

Se bloquea Opportunity o Quote con FOR UPDATE. La versión agregada se incrementa junto con las líneas. Una pantalla obsoleta no sobrescribe otra. Las creaciones simultáneas sin padre se protegen mediante la clave persistente: una colisión puede devolver un error de duplicado y debe reintentarse con exactamente la misma clave y contenido. Las acciones con padre serializan reintentos sobre el bloqueo.

Cada llamada establece un savepoint; cualquier fallo revierte cabecera, líneas, versión y solicitud. Se admite una acción de interfaz por transacción. La prueba masiva comprueba los triggers con 200 líneas en diez presupuestos; no equivale a una API pública de edición masiva.

## Referencias oficiales

1. [Crear y gestionar presupuestos](https://help.salesforce.com/s/articleView?id=sf.quotes_create.htm&language=en_US&type=0).
2. [Cálculo y agregación de importes](https://help.salesforce.com/s/articleView?id=000385918&language=en_US&type=1).
3. [Modos explícitos de acceso Apex](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexref/apex_classes_enforce_usermode.htm).
4. [Configuración de Quotes](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-quotesettings.html).
5. [Definición de scratch org](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-dev-scratch-orgs-def-file.html).
6. [Sincronización estándar](https://help.salesforce.com/s/articleView?id=sales.quotes_synch_overview.htm&language=en_US&type=5).

7. [Decimal y representación sin notación científica](https://developer.salesforce.com/docs/platform/apex-ref/references/apex-ref/apex-methods-system-decimal.html).

API fijada en 66.0, compatible con la instancia 68.0 inspeccionada. Se explicita siempre el modo de acceso para evitar depender de diferencias entre versiones.
