---
id: "CU-003-001"
nombre: "Gestionar datos financieros mediante el chatbot"
componente: "003 Asistente por chat"
core: true
estado: borrador
---

# CU-003-001 Gestionar datos financieros mediante el chatbot

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se explicita CU-005-004 como extensión condicionada del registro o modificación de un movimiento; no de la confirmación manual de una ocurrencia.

- Antes "Registrar movimiento mediante el chatbot". Ahora cubre todo lo que el asistente puede crear, modificar o eliminar (reorganización del 14/12/2026).
- Caso de uso core 1 (se presenta en la primera etapa). Texto, audio, PDF o foto de ticket; ~~incluye la categorización automática~~ (14/12/2026: no hay categorización automática propiamente dicha, ver más abajo).
- Implementado: texto, audio, PDF e imágenes (fotos de tickets). La categorización la puede hacer el asistente, pero no tiene instrucciones específicas para hacerlo.
- Relevado contra el código (`release/0.0.5`) el 14/12/2026:
  - **Recepción:** `TelegramWebhookController` (y `TelegramUpdatePoller` en desarrollo) → `TelegramUpdateHandler` → `InboundMessageQueue.enqueue` (cola persistente; un `update_id` repetido se ignora). `InboundMessageDispatcher` (cada 5 s, al llegar un mensaje y al liberarse un hilo; 2 hilos) reclama mensajes; un mensaje por conversación a la vez, en orden (`InboundMessageInbox.claim`). `InboundMessageProcessor` llama a `ChatService.processInboundMessage`.
  - **Reintentos** (`InboxProperties`): esperas de 30 s, 2 min, 10 min, 30 min y 2 h (6 intentos en total). Tras el primer intento fallido se avisa una sola vez (`DELAY_NOTICE_MESSAGE`); al agotar los reintentos se responde `SYSTEM_ERROR_MESSAGE` ("System error"). Los rechazos (remitente desconocido, sin espacio, adjunto grande) no se reintentan.
  - **Remitente y espacio:** `TelegramChatIntegration.process`: busca al usuario por el ID del chat (`FindUserSettingsByTelegramIdQuery`); usa `defaultChatbotWorkspaceId` de la configuración del usuario y verifica que siga siendo miembro. Mensajes fijos: `notLinkedMessage`, `NO_DEFAULT_WORKSPACE_MESSAGE`, `NOT_A_WORKSPACE_MEMBER_MESSAGE`, `attachmentTooLargeMessage`.
  - **Adjuntos:** máximo `quickexpense.chat.attachments.max-size-bytes` = 5 MB. De cada mensaje se toman el documento, la nota de voz y la foto de mayor resolución. `DocumentProcessingService`: audio con Whisper (`VoiceProcessingService`, OpenAI = "API de transcripción") en el idioma de la interfaz del usuario, o si no el de su app de Telegram, o detección automática; imágenes JPEG/PNG/GIF/WebP con un modelo de visión de Anthropic (`ImageProcessingService`, prompt de transcripción de tickets que marca `[illegible]`); PDF con PDFBox; texto plano/JSON y CSV tal cual (Excel no: hay que exportarlo a CSV). Resumen de 2 oraciones con `SummaryService` (Anthropic). Si la extracción falla, el documento se guarda sin contenido y al asistente se le pasa "[The content of this attachment could not be read]". Si falla la descarga desde Telegram, se lanza excepción y se reintenta el mensaje.
  - **Documentos:** `ChatService.runTurn` despacha `SaveDocumentCommand` por cada adjunto (S3 + tabla), dentro de la transacción del turno, solo si el usuario tiene `WRITE_DATA` en el espacio (rol Solo lectura: no se guardan, pero el asistente lee el contenido). Con la preferencia de solo lectura sí se guardan. Decisión del autor: los documentos no son un CU propio, son un paso de este.
  - **Asistente:** `AssistantService.processMessage`. Modo de acceso de `AssistantAccessResolver`: el rol gana sobre la preferencia (`READ_ONLY_ROLE`, `READ_ONLY_SETTING`, `FULL`). En solo lectura no se ofrecen las herramientas de escritura y el `AuthorizationMiddleware` rechaza cualquier comando de una ejecución de solo lectura. El prompt de sistema pide: respuestas cortas, no inventar datos, no hacer cálculos, no responder temas no financieros, responder en el idioma del usuario, montos con moneda, usar nombres y no IDs, listas en lugar de tablas (formato Telegram), preguntar los campos ilegibles de una imagen en lugar de adivinar, avisar si un adjunto no se pudo leer.
  - **Herramientas de escritura** (`WriteAiToolAdapter`): cuentas (crear, modificar, eliminar), movimientos (crear, modificar, eliminar), categorías de cuentas y de movimientos (crear, modificar, eliminar), gastos recurrentes (crear, modificar, eliminar) y sus ocurrencias (crear, modificar: confirmar u omitir), recordatorio de conciliación (`setAccountReconciliationReminder`, 1 a 365 días, solo cuentas de activo o pasivo), conciliaciones (crear desde líneas, desde un resumen en un documento o texto, manual; agregar movimiento, ajuste de saldo, quitar ítem, fijar saldo de cierre, editar ítem, aplicar, descartar). Todas pasan por el `CommandBus` (permiso `WRITE_DATA`).
  - **Decisión del autor (15/12/2026):** la categorización automática no es un caso de uso aparte: es parte de este (y de CU-009-002). La regla de negocio dice que el asistente asigna la categoría que corresponde. **Brecha con el código:** hoy no hay ninguna instrucción que se lo pida (ver abajo); conviene agregarla al prompt o a la descripción de `createJournalEntry` para que CA-05.8 se cumpla de forma confiable.
  - **Categorización:** `createJournalEntry` tiene `categoryId` opcional y el asistente puede consultar las categorías (`getJournalEntryCategories`) o crear una. No hay ninguna instrucción en el prompt ni en las herramientas que pida categorizar automáticamente. En la ficha se describe solo que el asistente "puede asignar" una categoría existente.
  - **Errores de herramientas:** Spring AI 2.0.0-M6 (`DefaultToolExecutionExceptionProcessor`, `alwaysThrow=false`) devuelve el mensaje de la excepción al modelo, que sigue. `SpringTransactionRunner` evita que un comando rechazado marque como rollback-only la transacción del turno, así que los demás cambios se conservan.
  - **Transacción y respuesta:** todo el turno (documentos, cambios, memoria y `markDone` de la cola) va en una transacción; la respuesta se envía recién después del commit. Si falla el envío, solo se registra en el log. Si el modelo no devuelve texto: "Sorry, I couldn't process that.".
  - **Informe de cambios:** `AssistantRunContextHolder` marca cada comando con el `AssistantRunId`; `AuditMiddleware` lo guarda en el registro de auditoría (canal ASSISTANT, se ve con la insignia "Asistente" en la página de auditoría, CU-004-008). `GetAssistantRunChangesQuery` arma el `AssistantRunReport` (incluye cambios derivados, p. ej. la ocurrencia confirmada por un movimiento), que vuelve en `InboundMessageResult.Handled`, pero **hoy no se le envía al usuario**: solo se envía el texto del modelo.
  - **Memoria:** `AiMemory` (ChatMemory de Spring AI) guarda mensajes del usuario, del asistente y de herramientas por conversación = usuario + espacio de trabajo (`ChatConversationId`), y recupera los últimos 10.
  - **Gastos recurrentes:** la descripción de `createJournalEntry` dice que si el movimiento paga un gasto recurrente (mismas cuentas, monto esperado, cerca de su fecha) la ocurrencia se confirma sola → CU-005-004.
- Relaciones actualizadas en 10.5.1 y en esta ficha: CU-005-004 extiende condicionalmente el guardado de movimientos, incluida la escritura por chatbot (corrección autorizada el 14/12/2026).
- Propuesta (no agregada): los pasos de recepción (cola, remitente, espacio, adjuntos, reintentos) son comunes a CU-003-001 y CU-003-002; podrían separarse en un caso de uso incluido («include»), por ejemplo "Recibir mensaje del chatbot".
- Propuesta (no agregada): las conciliaciones por chat siguen las reglas de CU-009-001 y CU-009-002; evaluar si corresponde una relación explícita.
- Duda: ¿se quiere que el informe de cambios (`AssistantRunReport`) se le muestre al usuario en el chat? Hoy solo queda en el registro de auditoría.
- Duda: los mensajes fijos del bot (remitente desconocido, sin espacio, adjunto grande, demora, "System error") están solo en inglés; el asistente sí responde en el idioma del usuario. ¿Se documenta así o se traduce antes de la entrega?
- Captura de Telegram tomada por el autor el 15/12/2026 en Android, con la cuenta de prueba vinculada (ver 10.5.4).

- **Plan gratuito (opción A, autorizada el 15/12/2026):** el tope no es un caso de uso propio, sino una regla y caminos alternativos de CU-003-001 y CU-003-002. El plan del usuario (gratuito o premium; el mes de prueba cuenta como premium) se toma como un dato del usuario: cómo se asigna (suscripción, prueba) queda fuera del alcance (10.4.5). **No está implementado** (relevamiento: "Suscripción / cobros (freemium): No encontrado").
  - Propuestas a confirmar: el día se cuenta en la zona horaria del espacio predeterminado del bot; cuentan los mensajes que el asistente procesa, aunque decline el pedido (consumen IA); no cuentan los que se descartan antes de procesarlos (cuenta no vinculada, tope alcanzado, adjunto no admitido); "cargar gastos" es solo registrar movimientos de gasto (no ingresos ni transferencias) y "consultar el saldo" es solo el saldo de las cuentas.

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. El título del caso de uso se arma con `id` y `nombre` del frontmatter. -->

**Historial de revisión de la especificación**

| Versión | Responsable | Descripción de la Revisión | Fecha |
| --- | --- | --- | --- |
| 1.0 | Martín Luraschi | Versión inicial | 14/12/2026 |
| 1.1 | Martín Luraschi | Se agregan las restricciones del plan gratuito | 15/12/2026 |
| 1.2 | Martín Luraschi | Vocabulario unificado: movimiento y línea, y textos de la interfaz actualizados; categorización de los movimientos | 15/12/2026 |

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-003-001 |
| Nombre | Gestionar datos financieros mediante el chatbot |
| Componente | 003 Asistente por chat |
| Requerimientos | RF-05; RNF-06; RNF-08; RNF-09; RNF-13; RNF-15; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario registre, modifique o elimine sus datos financieros (movimientos, cuentas, categorías, gastos recurrentes, conciliaciones y recordatorios de conciliación) conversando con el asistente por Telegram, a partir de texto, notas de voz, fotos de tickets o archivos PDF, sin abrir la aplicación web. |
| Descripción | El usuario le escribe o le habla al bot de Telegram como lo haría con una persona: "gasté 15.000 en el súper con la Visa", una foto del ticket de la farmacia o el PDF de una factura. El asistente entiende el pedido, lo relaciona con las cuentas y categorías del espacio de trabajo y hace los cambios. Si le falta un dato o no puede leer algo, lo pregunta en lugar de suponerlo. Responde en el idioma del usuario recién cuando los cambios quedaron guardados. Los adjuntos quedan guardados como documentos del espacio de trabajo para consultarlos después. |
| Actores primarios | Usuario |
| Actores secundarios | Telegram; API de Anthropic; API de transcripción |
| Evento disparador | El Usuario envía un mensaje al bot de Telegram. |
| Precondición | La cuenta de Telegram del Usuario está vinculada (CU-003-003); el Usuario eligió un espacio de trabajo predeterminado del bot (CU-004-007) y es miembro de ese espacio; para que el asistente haga cambios, el Usuario tiene rol Miembro o superior en ese espacio y la preferencia "Permitir que el asistente de IA haga cambios" activada. |
| Poscondición | Los cambios pedidos quedan guardados en el espacio de trabajo predeterminado del bot; los adjuntos quedan guardados como documentos de ese espacio; cada cambio queda en el registro de auditoría identificado como realizado por el asistente y agrupado por el mensaje que lo originó; el mensaje y la respuesta quedan en la memoria de la conversación; el Usuario recibió la respuesta en Telegram. |
| Casos de uso relacionados | Extendido por («extend»): CU-005-004 Reconocer automáticamente el pago de un gasto recurrente, al guardar un movimiento compatible. |
| Puntos de extensión y condiciones | Paso 8 (registro de un movimiento): si el movimiento coincide con una ocurrencia pendiente de un gasto recurrente (mismas cuentas, monto esperado y fecha cercana), se ejecuta CU-005-004. Las conciliaciones creadas por chat siguen las reglas de CU-009-001 y CU-009-002. Si el pedido es solo una consulta, se resuelve con CU-003-002. El comando /start se resuelve con CU-003-003. |
| Reglas de negocio | Solo se atienden mensajes de cuentas de Telegram vinculadas a un usuario; el asistente trabaja solo en el espacio de trabajo predeterminado del bot del usuario; cada adjunto puede pesar hasta 5 MB; se leen imágenes JPEG, PNG, GIF y WebP, notas de voz, PDF, texto y CSV; el asistente solo hace cambios si el rol del usuario es Miembro o superior y la preferencia de escritura del asistente está activada, y el rol prevalece sobre la preferencia; con rol Solo lectura los adjuntos no se guardan como documentos; los mensajes de una conversación se procesan de a uno y en orden de llegada, y un mensaje repetido por Telegram se procesa una sola vez; los cambios de un mensaje se guardan juntos y la respuesta se envía después de guardarlos; un cambio rechazado por una regla no deshace los demás cambios del mismo mensaje; si el procesamiento falla se descartan todos los cambios del mensaje y se reintenta hasta cinco veces; el asistente no inventa datos ni hace cálculos propios y pregunta los campos ilegibles o faltantes de un ticket; el asistente considera los mensajes recientes de la conversación del usuario en ese espacio; el asistente asigna a cada movimiento que registra la categoría de movimientos del espacio que corresponde, si la hay; si el Usuario está en el plan gratuito, el asistente acepta hasta 15 mensajes por día, solo de texto o notas de voz, y solo registra gastos o consulta el saldo; los usuarios del plan premium, incluido el mes de prueba, no tienen esas restricciones; cada dato modificado respeta las reglas de su propio caso de uso (por ejemplo, un movimiento tiene al menos dos líneas con montos positivos que suman cero, salvo entre monedas distintas, y no repite cuentas). |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Envía al bot de Telegram un mensaje de texto, una nota de voz, una foto (por ejemplo, de un ticket) o un archivo (por ejemplo, un PDF), con el pedido de registrar, modificar o eliminar datos. |
| 2 | Telegram | Entrega el mensaje al Sistema. |
| 3 | Sistema | Recibe el mensaje y lo pone en la cola de mensajes entrantes, para procesar los mensajes de la conversación de a uno y en orden de llegada. |
| 4 | Sistema | Identifica al Usuario por su cuenta de Telegram vinculada y toma su espacio de trabajo predeterminado del bot. |
| 5 | Sistema | Obtiene el contenido de los adjuntos: transcribe las notas de voz en el idioma del Usuario mediante la API de transcripción, transcribe las fotos mediante la API de Anthropic y extrae el texto de los archivos PDF. |
| 6 | Sistema | Guarda cada adjunto como documento del espacio de trabajo, con su texto y un resumen. |
| 7 | Sistema | Interpreta el pedido mediante la API de Anthropic, junto con los mensajes recientes de la conversación, y consulta los datos del espacio de trabajo que necesita, como las cuentas y las categorías. |
| 8 | Sistema | Crea, modifica o elimina los datos pedidos: movimientos, cuentas, categorías de cuentas o de movimientos, gastos recurrentes y sus ocurrencias, conciliaciones o recordatorios de conciliación; al registrar un movimiento puede asignarle una de las categorías de movimientos existentes. |
| 9 | Sistema | Registra cada cambio en el registro de auditoría, identificado como realizado por el asistente y agrupado por el mensaje que lo originó. |
| 10 | Sistema | Guarda juntos todos los cambios del mensaje y la conversación. |
| 11 | Sistema | Envía al Usuario por Telegram, en el idioma de su mensaje, la respuesta con el resultado. |
| 12 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El mensaje es el comando /start*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Procesa el comando como parte de la vinculación de la cuenta de Telegram (CU-003-003), sin intervención del asistente. |
| 1.a.2 | — | Fin del caso de uso. |

*3.a · Telegram entrega otra vez un mensaje que ya se había recibido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Ignora el mensaje repetido, que se procesa una sola vez. |
| 3.a.2 | — | Fin del caso de uso. |

*4.a · La cuenta de Telegram no está vinculada a ningún usuario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Responde que la cuenta de Telegram todavía no está conectada a QuickExpense y envía el enlace a la página de Configuración para conectarla. |
| 4.a.2 | Sistema | Descarta el mensaje sin procesarlo. |
| 4.a.3 | — | Fin del caso de uso. |

*4.b · El Usuario no eligió un espacio de trabajo predeterminado del bot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Responde que no tiene un espacio de trabajo predeterminado del bot y le pide elegirlo en su configuración y volver a intentar. |
| 4.b.2 | Sistema | Descarta el mensaje sin procesarlo. |
| 4.b.3 | — | Fin del caso de uso. |

*4.c · El Usuario ya no es miembro de su espacio de trabajo predeterminado del bot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.c.1 | Sistema | Responde que ya no pertenece a ese espacio de trabajo y le pide elegir otro en su configuración y volver a intentar. |
| 4.c.2 | Sistema | Descarta el mensaje sin procesarlo. |
| 4.c.3 | — | Fin del caso de uso. |

*4.d · El Usuario está en el plan gratuito y ya envió 15 mensajes en el día*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.d.1 | Sistema | Responde que alcanzó el límite diario de mensajes del plan gratuito y le indica que puede seguir desde la aplicación web o pasar al plan premium. |
| 4.d.2 | Sistema | Descarta el mensaje sin procesarlo. |
| 4.d.3 | — | Fin del caso de uso. |

*5.a · Un adjunto supera los 5 MB*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Responde que el adjunto es demasiado grande, indica el tamaño máximo y le pide enviar un archivo más chico. |
| 5.a.2 | Sistema | Descarta el mensaje sin procesarlo. |
| 5.a.3 | — | Fin del caso de uso. |

*5.b · No se puede leer el contenido de un adjunto (formato no admitido o falla de la transcripción)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Continúa con el adjunto marcado como no legible. |
| 5.b.2 | Sistema | En la respuesta del paso 11, informa al Usuario que no pudo leer ese adjunto. |
| 5.b.3 | — | Vuelve al paso 6. |

*5.c · El Usuario está en el plan gratuito y el mensaje incluye un adjunto que no es una nota de voz*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.c.1 | Sistema | Responde que en el plan gratuito el asistente solo recibe texto y notas de voz, y que las fotos y los archivos están disponibles en el plan premium. |
| 5.c.2 | Sistema | Descarta el mensaje sin procesarlo. |
| 5.c.3 | — | Fin del caso de uso. |

*6.a · El Usuario tiene rol Solo lectura en el espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | No guarda los adjuntos como documentos, pero usa su contenido para responder. |
| 6.a.2 | — | Vuelve al paso 7. |

*7.a · El Usuario tiene rol Solo lectura y pide cambiar datos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | No hace ningún cambio y le explica que su rol en el espacio de trabajo solo le permite consultar los datos. |
| 7.a.2 | — | Vuelve al paso 11. |

*7.b · El Usuario desactivó la preferencia "Permitir que el asistente de IA haga cambios" y pide cambiar datos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Sistema | No hace ningún cambio y le explica que desactivó en su configuración el permiso del asistente para hacer cambios. |
| 7.b.2 | — | Vuelve al paso 11. |

*7.c · Falta un dato necesario o un campo del ticket es ilegible*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.c.1 | Sistema | No supone el dato y le pregunta al Usuario por él en la respuesta. |
| 7.c.2 | Usuario | Responde con un nuevo mensaje, que el Sistema interpreta junto con la conversación anterior. |
| 7.c.3 | — | Vuelve al paso 2. |

*7.d · El mensaje solo pide consultar información*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.d.1 | Sistema | Responde la consulta según CU-003-002 Consultar información financiera mediante el chatbot. |
| 7.d.2 | — | Fin del caso de uso. |

*7.e · El mensaje no está relacionado con las finanzas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.e.1 | Sistema | No hace cambios y declina responder el pedido. |
| 7.e.2 | — | Vuelve al paso 11. |

*7.f · El Usuario está en el plan gratuito y pide un cambio distinto de registrar un gasto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.f.1 | Sistema | No hace ese cambio y le explica que en el plan gratuito el asistente solo registra gastos y consulta el saldo, y que el resto puede hacerlo desde la aplicación web o con el plan premium. |
| 7.f.2 | — | Vuelve al paso 11. |

*8.a · Un cambio no cumple una regla del dominio o el dato a modificar no existe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.a.1 | Sistema | No hace ese cambio y conserva los demás cambios del mensaje. |
| 8.a.2 | Sistema | Corrige el pedido cuando puede (por ejemplo, buscando la cuenta correcta) o informa al Usuario el motivo en la respuesta. |
| 8.a.3 | — | Vuelve al paso 9. |

*8.b · El movimiento registrado paga una ocurrencia pendiente de un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.b.1 | Sistema | Confirma la ocurrencia con ese movimiento, según CU-005-004 Reconocer automáticamente el pago de un gasto recurrente. |
| 8.b.2 | — | Vuelve al paso 9. |

*8.c · El Usuario pide conciliar una cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.c.1 | Sistema | Crea un borrador de conciliación a partir de un resumen bancario o de tarjeta (adjunto o guardado), de las líneas que indica el Usuario o del saldo que el Usuario informa, con los movimientos y ajustes propuestos. |
| 8.c.2 | Sistema | Deja la cuenta sin cambios hasta que se aplica la conciliación, o la descarta si el Usuario lo pide. |
| 8.c.3 | — | Vuelve al paso 9. |

*10.a · Falla el procesamiento del mensaje en alguno de los pasos 4 a 10 (por ejemplo, la API de Anthropic no responde o no se puede descargar un adjunto de Telegram)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.a.1 | Sistema | Descarta todos los cambios del mensaje y no envía respuesta. |
| 10.a.2 | Sistema | Después del primer intento fallido, avisa una única vez al Usuario que tiene problemas para procesar su mensaje y que lo seguirá intentando. |
| 10.a.3 | Sistema | Reintenta el mensaje a los 30 segundos, 2 minutos, 10 minutos, 30 minutos y 2 horas. |
| 10.a.4 | — | Vuelve al paso 4. |

*10.b · El mensaje sigue fallando después del último reintento*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.b.1 | Sistema | Informa al Usuario que ocurrió un error del sistema y deja de intentar procesar el mensaje. |
| 10.b.2 | — | Fin del caso de uso. |

*11.a · El asistente no produce texto de respuesta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 11.a.1 | Sistema | Envía un mensaje genérico que indica que no pudo procesar el pedido. |
| 11.a.2 | — | Fin del caso de uso. |

*11.b · No se puede enviar la respuesta por Telegram*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 11.b.1 | Sistema | Mantiene guardados los cambios y no reenvía la respuesta. |
| 11.b.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-003-001 · Registro de un gasto en Telegram, con confirmación previa](../../imagenes/prototipo/cu-003-001-pantalla.jpg){height=11cm}

Ejemplo ilustrativo de conversación en Telegram:

**Usuario:** Gasté 15.000 en el súper con la Visa

**Sistema:** Listo, registré el gasto: Supermercado, **15.000 ARS**, pagado con la Tarjeta Visa, con fecha de hoy.

**Usuario:** *(envía la foto de un ticket)*

**Sistema:** Leí el ticket de Farmacia Central por **8.450 ARS**, pero la fecha no se lee bien. ¿De qué día es y con qué cuenta se pagó?

Los mensajes de una conversación se procesan en orden y la respuesta llega recién cuando los cambios están guardados; si el procesamiento se demora, el Sistema avisa al Usuario en lugar de dejarlo esperando. Las respuestas usan el idioma del Usuario, listas en lugar de tablas por el formato de Telegram, montos siempre con su moneda y nombres en lugar de identificadores.
