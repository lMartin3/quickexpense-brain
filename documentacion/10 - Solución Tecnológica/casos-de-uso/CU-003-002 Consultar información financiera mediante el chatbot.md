---
id: "CU-003-002"
nombre: "Consultar información financiera mediante el chatbot"
componente: "003 Asistente por chat"
core: false
estado: borrador
---

# CU-003-002 Consultar información financiera mediante el chatbot

## Notas internas

- Relevado contra el código (`release/0.0.5`) el 14/12/2026.
- La recepción del mensaje es la misma que en CU-003-001 (cola `InboundMessageQueue`, `TelegramChatIntegration.process`, reintentos de `InboundMessageProcessor`, transcripción de notas de voz, guardado de adjuntos). Ver las notas de CU-003-001.
- Herramientas de lectura (`ReadAiToolAdapter`), todas con permiso `READ_DATA` (`WorkspaceQuery`), salvo inflación y cotización (`RequiredAccess.AnyUser`):
  - Cuentas: `getAccounts`, `getAccount`; saldos: `getAccountBalance`, `getAccountBalances`.
  - Evolución de saldos: `getAccountBalanceHistoryReport` (solo cuentas de activo; falla con otras), `getTotalBalanceHistoryReport` (todas las de activo, con total por moneda al final del rango).
  - Reporte de gastos: `getExpenseReport` (semana actual o anterior, mes en curso, mes actual por defecto, mes anterior, año actual o rango libre; compara con el período anterior y con la inflación).
  - Movimientos: `getLatestJournalEntries` (50 más recientes), `getJournalEntriesBetweenDates` (hasta 100; si hay más, `truncated` y el asistente debe usar la búsqueda paginada), `searchJournalEntries` (texto, fechas, hasta 20 cuentas y 20 categorías, rango de montos, páginas de hasta 100), `getJournalEntry`.
  - Búsqueda global: `searchEverything` (hasta 10 resultados por tipo).
  - Categorías: `getAccountCategories`, `getAccountCategory`, `getJournalEntryCategories`, `getJournalEntryCategory`.
  - Gastos recurrentes: `getRecurringExpenses`, `getRecurringExpense`, `getRecurringExpenseInstances` (filtro por estado), `getRecurringExpenseInstance`.
  - Conciliaciones: `getReconciliations`, `getReconciliation`, `getAccountReconciliationReminder`.
  - Auditoría: `getAuditLog` (quién cambió qué, cuándo y por qué canal: API, ASSISTANT o SYSTEM).
  - Documentos guardados: `getDocuments` (búsqueda por nombre, resumen y contenido, tipo y fecha de carga) y `getDocument` (texto completo o transcripción). Decisión del autor: volver a consultar un documento adjunto guardado es un camino de este caso de uso (4.a).
  - Indicadores: `calculateArsInflation` (inflación acumulada en pesos entre dos meses y monto ajustado) y `getArsUsdExchangeRate` (cotización ARS/USD al cierre de un día, en ambos sentidos; solo aproximadamente el último mes). **El asistente sí consulta la cotización**, no solo la inflación. Ambas descripciones le piden al modelo que, si no hay datos, se lo diga al usuario en lugar de estimar.
- Datos de inflación y cotización: API de indicadores del autor (`CurrencyApiClient`); si no responde o no está configurada, los proveedores devuelven "sin datos".
- Errores de las consultas (dato inexistente, parámetros inválidos): Spring AI devuelve el mensaje al modelo, que lo informa o reintenta.
- El rol Solo lectura alcanza para todo este caso de uso: el modo de solo lectura (rol o preferencia) solo quita las herramientas de escritura.
- Propuesta (no agregada): separar la recepción del mensaje en un caso de uso incluido común con CU-003-001.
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

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-003-002 |
| Nombre | Consultar información financiera mediante el chatbot |
| Componente | 003 Asistente por chat |
| Requerimientos | RF-06; RNF-06; RNF-08; RNF-09; RNF-13; RNF-15; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario obtenga por Telegram, con una pregunta en lenguaje natural, información de su espacio de trabajo (saldos, movimientos, gastos, gastos recurrentes, conciliaciones, cambios realizados y documentos guardados) y de los indicadores económicos, sin abrir la aplicación web. |
| Descripción | El usuario le pregunta al bot de Telegram, por texto o con una nota de voz, cosas como "¿cuánto tengo en la cuenta del banco?", "¿cuánto gasté este mes en comida?", "¿qué gastos recurrentes tengo pendientes?" o "¿cuánto valen hoy 100.000 pesos de enero?". El asistente busca la información en el espacio de trabajo, en los documentos que el usuario envió antes o en los indicadores económicos, y responde en el idioma del usuario con los datos que encontró, sin inventarlos ni hacer cálculos propios. |
| Actores primarios | Usuario |
| Actores secundarios | Telegram; API de Anthropic; API de transcripción; API de indicadores |
| Evento disparador | El Usuario envía una pregunta al bot de Telegram. |
| Precondición | La cuenta de Telegram del Usuario está vinculada (CU-003-003); el Usuario eligió un espacio de trabajo predeterminado del bot (CU-004-007) y es miembro de ese espacio con rol Solo lectura o superior. |
| Poscondición | El Usuario recibió la respuesta en Telegram; la pregunta y la respuesta quedan en la memoria de la conversación; los datos del espacio de trabajo no cambian. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | La recepción del mensaje (cola, identificación del remitente, espacio de trabajo, adjuntos y reintentos) es la misma que en CU-003-001, con sus mismos caminos alternativos. Si el mensaje pide cambiar datos, se resuelve con CU-003-001. |
| Reglas de negocio | Solo se consultan datos del espacio de trabajo predeterminado del bot del usuario; alcanza con el rol Solo lectura; el asistente no inventa datos ni hace cálculos propios: usa los que devuelve el Sistema; los montos se informan siempre con su moneda; se usan nombres en lugar de identificadores, salvo que el usuario los pida; la respuesta está en el idioma del usuario y usa listas en lugar de tablas; el asistente no responde temas no financieros ni preguntas que el usuario no hizo; la evolución de saldos solo está disponible para cuentas de activo; la consulta de movimientos recientes devuelve los 50 últimos, la de un rango de fechas hasta 100 y la búsqueda devuelve páginas de hasta 100; la inflación solo se calcula con meses publicados; la cotización ARS/USD solo está disponible para aproximadamente el último mes y no para fechas futuras; si el Usuario está en el plan gratuito, el asistente acepta hasta 15 mensajes por día, contados junto con los de CU-003-001, y solo responde consultas del saldo de las cuentas; los usuarios del plan premium, incluido el mes de prueba, no tienen esas restricciones. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Envía al bot de Telegram una pregunta por texto o con una nota de voz. |
| 2 | Telegram | Entrega el mensaje al Sistema. |
| 3 | Sistema | Recibe el mensaje, identifica al Usuario por su cuenta de Telegram vinculada, toma su espacio de trabajo predeterminado del bot y, si es una nota de voz, la transcribe en el idioma del Usuario mediante la API de transcripción. |
| 4 | Sistema | Interpreta la pregunta mediante la API de Anthropic, junto con los mensajes recientes de la conversación, y consulta la información necesaria: cuentas y saldos, evolución de saldos, reporte de gastos, movimientos, categorías, gastos recurrentes y sus ocurrencias, conciliaciones y recordatorios, registro de auditoría o indicadores económicos. |
| 5 | API de indicadores | Devuelve la inflación mensual o la cotización ARS/USD, cuando la pregunta las requiere. |
| 6 | Sistema | Envía al Usuario por Telegram, en el idioma de su mensaje, la respuesta con la información encontrada. |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El mensaje incluye adjuntos (por ejemplo, un PDF o la foto de un ticket)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Obtiene el contenido de los adjuntos y los guarda como documentos, según los pasos 5 y 6 de CU-003-001. |
| 1.a.2 | Sistema | Usa ese contenido para responder la pregunta. |
| 1.a.3 | — | Vuelve al paso 4. |

*3.a · La cuenta de Telegram no está vinculada, el Usuario no eligió un espacio de trabajo predeterminado del bot o ya no es miembro de ese espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Responde con el aviso correspondiente y descarta el mensaje, según los caminos 4.a, 4.b y 4.c de CU-003-001. |
| 3.a.2 | — | Fin del caso de uso. |

*3.b · El Usuario está en el plan gratuito y ya envió 15 mensajes en el día*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Responde con el aviso de límite diario y descarta el mensaje, según el camino 4.d de CU-003-001. |
| 3.b.2 | — | Fin del caso de uso. |

*4.a · El Usuario pregunta por un documento que envió antes*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Busca entre los documentos guardados del espacio de trabajo por nombre, resumen, contenido, tipo o fecha de carga. |
| 4.a.2 | Sistema | Lee el texto o la transcripción del documento encontrado y lo usa para responder. |
| 4.a.3 | — | Vuelve al paso 6. |

*4.b · El Usuario pregunta qué cambios se hicieron en el espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Consulta el registro de auditoría, que indica quién hizo cada cambio, cuándo y por qué canal (aplicación, asistente o proceso del sistema). |
| 4.b.2 | — | Vuelve al paso 6. |

*4.c · El dato consultado no existe o la consulta no es válida*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.c.1 | Sistema | Reintenta la consulta con otros criterios cuando puede (por ejemplo, buscando la cuenta por su nombre) o le informa al Usuario que no encontró la información. |
| 4.c.2 | — | Vuelve al paso 6. |

*4.d · El mensaje pide crear, modificar o eliminar datos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.d.1 | Sistema | Resuelve el pedido según CU-003-001 Gestionar datos financieros mediante el chatbot. |
| 4.d.2 | — | Fin del caso de uso. |

*4.e · La pregunta no está relacionada con las finanzas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.e.1 | Sistema | Declina responder la pregunta. |
| 4.e.2 | — | Vuelve al paso 6. |

*4.f · El Usuario está en el plan gratuito y pregunta algo distinto del saldo de sus cuentas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.f.1 | Sistema | No responde la consulta y le explica que en el plan gratuito el asistente solo informa el saldo, y que el resto puede consultarlo en la aplicación web o con el plan premium. |
| 4.f.2 | — | Vuelve al paso 6. |

*5.a · No hay datos del indicador para el período pedido (mes no publicado, fecha anterior al último mes o futura) o la API de indicadores no responde*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Le informa al Usuario que no hay datos disponibles, sin estimar el valor. |
| 5.a.2 | — | Vuelve al paso 6. |

*6.a · Falla el procesamiento del mensaje (por ejemplo, la API de Anthropic no responde)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | No envía respuesta, avisa una única vez al Usuario que tiene problemas para procesar su mensaje y lo reintenta, según los caminos 10.a y 10.b de CU-003-001. |
| 6.a.2 | — | Vuelve al paso 3. |

**Prototipo de la interfaz de usuario**

![CU-003-002 · Consulta de un saldo por texto y de las cuentas por nota de voz en Telegram](../../imagenes/prototipo/cu-003-002-pantalla.jpg){height=11cm}

Ejemplo ilustrativo de conversación en Telegram:

**Usuario:** ¿Cuánto tengo en las cuentas?

**Sistema:** Saldos actuales: Banco Nación: **352.400 ARS**; Efectivo: **18.000 ARS**; Caja de ahorro en dólares: **1.200 USD**.

**Usuario:** ¿Qué gastos recurrentes tengo pendientes?

**Sistema:** Hay dos pagos pendientes: Alquiler, **450.000 ARS**, previsto para el 15/12/2026; Internet, **25.000 ARS**, previsto para el 20/12/2026.

Las respuestas usan el idioma del Usuario, listas en lugar de tablas por el formato de Telegram, montos siempre con su moneda y nombres en lugar de identificadores; cuando no hay datos, el Sistema lo dice en lugar de estimarlos.
