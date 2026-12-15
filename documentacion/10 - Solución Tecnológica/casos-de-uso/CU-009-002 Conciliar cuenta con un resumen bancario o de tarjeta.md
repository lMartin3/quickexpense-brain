---
id: "CU-009-002"
nombre: "Conciliar cuenta con un resumen bancario o de tarjeta"
componente: "009 Conciliación"
core: false
estado: borrador
---

# CU-009-002 Conciliar cuenta con un resumen bancario o de tarjeta

## Notas internas

- Antes CU-009-001. Ahora es «extend» de CU-009-001 Conciliar cuenta (conciliación manual, caso base). Junto con CU-009-001 forma el caso de uso core 4 (reorganización del 14/12/2026).
- **Caso de uso core 4 (14/12/2026)**, se presenta en la segunda etapa. Agregado como componente nuevo (009) en la numeración de [[10.5.1 Diagrama general de casos de uso]].
- Implementado en `release/0.0.5` (backend `da1963e` y `d2a4cce`; frontend `2309347`, `0c44259` y `30e974b`), todavía no integrado en `master`.
- Flujo según el código (contrastado con el código el 14/12/2026; las correcciones van marcadas):
  - El usuario sube el resumen (PDF, imagen, CSV o texto, hasta 10 MB) o envía las líneas ya interpretadas. Un modelo de lenguaje solo transcribe las líneas; el archivo se guarda como documento. Aclaración (14/12/2026): también se puede pegar el texto del resumen; el modelo, además de transcribir, escribe un nombre legible por línea, lee el período y los saldos inicial y final si figuran, y sugiere contrapartida y categoría entre las cuentas y categorías del espacio. Las líneas ya interpretadas (JSON) solo entran por la API (`POST /reconciliations`) y por la herramienta `createReconciliation` del asistente; la web no lo ofrece.
  - Un comparador sin IA empareja líneas y movimientos: primero mismo monto dentro de 4 días, después descripciones parecidas con montos hasta 30 % distintos. Correcto (`StatementMatcher.kt`: `dateToleranceDays = 4`, `amountTolerance = 0.3`, similitud por trigramas ≥ 0,5; entre los de igual monto, primero los días más cercanos). Además compara la descripción con los textos de resúmenes anteriores con los que se concilió cada movimiento.
  - Propone ítems: crear un movimiento que falta, actualizar uno con monto o fecha distintos, eliminar uno del período que no está en el resumen (propuesto como rechazado, porque puede no haberse acreditado todavía) o marcar uno que coincide. Los movimientos nuevos toman la contrapartida y la categoría del movimiento pasado más parecido o de la sugerencia del modelo. Correcto. Aclaraciones (14/12/2026): el movimiento pasado tiene que tener similitud ≥ 0,7 y la contrapartida tiene que ser otra cuenta de la misma moneda compatible con el sentido (no un ingreso del lado del débito ni un gasto del lado del crédito); si no hay ninguna, el movimiento nuevo queda sin contrapartida (aviso "Elige la otra cuenta"). La descripción del nuevo es el nombre que el usuario le dio a esa misma línea en una conciliación anterior, o si no el nombre legible del modelo, o si no el texto del resumen. Sin líneas en la moneda de la cuenta no se propone eliminar nada.
  - Nada cambia hasta que el usuario revisa el borrador: acepta, rechaza o reemplaza cada ítem y ve la diferencia de saldo contra el resumen. Al aplicar, todos los cambios se hacen en una sola transacción, validados y auditados como cualquier movimiento. Se rechaza si hay movimientos incompletos o editados después de leer el resumen. El borrador se puede descartar. Correcto; ese ciclo es el del caso base (CU-009-001). El rechazo también ocurre si el movimiento se borró después.
  - ~~Los movimientos divididos o en otra moneda se señalan, pero no se ajustan.~~ Corrección (14/12/2026): un movimiento dividido (más de dos cuentas) que coincide por descripción con otro monto se propone solo con la fecha del resumen, sin ajustar el monto, y rechazado (aviso `SPLIT_ENTRY`). Si la contrapartida está en otra moneda, se ajusta el monto de la cuenta conciliada pero no el de la contrapartida (aviso `CROSS_CURRENCY_ENTRY`). Las líneas del resumen en otra moneda se guardan, pero no se concilian.
- Los recordatorios de conciliación son otro caso de uso: ~~CU-009-002~~ CU-009-003 (decisión del autor, 14/12/2026; renumerado). Al aplicar una conciliación se reinicia la cuenta de días del recordatorio.
- En el plan de negocios la conciliación figuraba como "carga masiva desde resúmenes" para el lanzamiento (5.2) y en Plane como QUICK-43 (backlog). Resuelto (15/12/2026): el concepto de carga masiva se eliminó de todo el documento y la conciliación está en la Alpha; Plane no se actualiza (decisión del autor).
- **Plan gratuito (decisión del autor, 15/12/2026):** conciliar con un resumen es del plan premium (6.4.1 y 6.5.2). Se agregó como regla de negocio y como camino alternativo 3.b, con el mismo criterio que el tope del asistente en CU-003-001: el plan se toma como un dato del usuario y cómo se asigna queda fuera del alcance (10.4.5). Por el chatbot ya lo impiden las restricciones de CU-003-001 (5.c y 7.f). **No está implementado:** el código no distingue planes.
- El nombre del caso de uso es propuesta; el autor lo llamó "reconciliación de cuentas".
- Código:
  - `web/.../service/reconciliation/ReconciliationService.kt` (`createFromStatement`: archivo o texto, uno de los dos; límite `quickexpense.reconciliation.max-statement-size-bytes` = 10 MB; verifica el permiso de escritura antes de llamar al modelo; guarda el documento y la conciliación en la misma transacción), `StatementExtractionService.kt` (modelo `claude-sonnet-5-5`, hasta 120 000 caracteres de texto; si no puede leerlo, `UnreadableStatementException`), `DocumentProcessingService.kt` (extrae el texto del archivo).
  - `expense/.../application/reconciliation/CreateReconciliation.kt` (`CreateReconciliationCommand`: hasta 2000 líneas; sin líneas necesita el período; documento del mismo espacio), `StatementMatcher.kt`, `GetReconciliationApplyPlan.kt` (`StaleReconciliationException`).
  - Endpoints: `POST /reconciliations/statement` (multipart: `accountId`, `file` o `text`, `periodStart`, `periodEnd` opcionales) y `POST /reconciliations` (JSON con las líneas).
  - Chatbot (`WriteAiToolAdapter.kt`): `createReconciliationFromStatement` (con el `documentId` del adjunto del mensaje o con texto), `createReconciliation` (líneas estructuradas), y las de revisión y aplicación del caso base.
  - Frontend: `src/app/dashboard/reconciliations/new/NewReconciliation.tsx` (pestañas "Subir un archivo" y "Pegar texto", período opcional), `view/ViewReconciliation.tsx` (saldos inicial y final frente al resumen, filtros "Para revisar" y por tipo de cambio, avisos).
- Duda: por Telegram, los adjuntos tienen un límite propio de 5 MB (`quickexpense.chat.attachments.max-size-bytes`), menor que los 10 MB de la web. ¿Se documenta como regla de este caso de uso? No lo verifiqué de punta a punta.
- Duda: el backend no restringe el tipo de cuenta; la web solo ofrece cuentas de activo y pasivo. Ver la nota equivalente en CU-009-001.
- Capturas de la aplicación en producción (`release/0.0.6`) con datos ficticios, tomadas el 15/12/2026; están en `imagenes/prototipo/` (ver 10.5.4).

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. El título del caso de uso se arma con `id` y `nombre` del frontmatter. -->

**Historial de revisión de la especificación**

| Versión | Responsable | Descripción de la Revisión | Fecha |
| --- | --- | --- | --- |
| 1.0 | Martín Luraschi | Versión inicial | 14/12/2026 |
| 1.1 | Martín Luraschi | Vocabulario unificado: movimiento y línea, y textos de la interfaz actualizados | 15/12/2026 |
| 1.2 | Martín Luraschi | Se agrega la restricción del plan gratuito | 15/12/2026 |

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-009-002 |
| Nombre | Conciliar cuenta con un resumen bancario o de tarjeta |
| Componente | 009 Conciliación |
| Requerimientos | RF-20; RNF-06; RNF-09; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario ponga los movimientos de una cuenta de acuerdo con el resumen del banco o de la tarjeta sin compararlos uno por uno: el sistema lee el resumen y propone qué movimientos crear, modificar o eliminar. |
| Descripción | Como usuario, quiero subir el resumen de mi banco o de mi tarjeta (o pegar sus movimientos) y que QuickExpense me diga qué movimientos ya coinciden, cuáles tengo con otra fecha u otro monto, cuáles me faltan cargar y cuáles registré pero no figuran, proponiendo la cuenta y la categoría de los que faltan según cómo los cargué antes. Reviso cada propuesta y recién entonces aplico los cambios. |
| Actores primarios | Usuario |
| Actores secundarios | API de Anthropic; Telegram (solo en el camino por chatbot) |
| Evento disparador | En el paso 3 de CU-009-001, el usuario elige "Subir un archivo" o "Pegar texto", o le envía un resumen al chatbot pidiéndole que concilie la cuenta. |
| Precondición | Las de CU-009-001: el usuario es miembro del espacio de trabajo activo con rol Miembro o superior y la cuenta pertenece a ese espacio. |
| Poscondición | Queda una conciliación en borrador con las líneas del resumen y los cambios propuestos, y el archivo, si se subió, queda guardado como documento del espacio de trabajo; el resto sigue como en CU-009-001. |
| Casos de uso relacionados | «extend»: CU-009-001 Conciliar cuenta |
| Puntos de extensión y condiciones | Extiende CU-009-001 en el punto "Origen de la conciliación" (paso 3), cuando el usuario elige conciliar contra un resumen en lugar de ingresar solo el saldo; al terminar, el flujo vuelve al paso 5 de CU-009-001 (revisión, ajuste de saldo, aplicar o descartar). La ficha describe solo lo que agrega la extensión. |
| Reglas de negocio | Conciliar con un resumen es una función del plan premium (el mes de prueba cuenta como premium): un usuario del plan gratuito solo puede conciliar ingresando el saldo real (CU-009-001), y por el chatbot no puede enviar el resumen, porque en su plan el asistente solo recibe texto y notas de voz y solo registra gastos y consulta el saldo (CU-003-001); el resumen se envía como archivo (PDF, imagen, CSV o texto) de hasta 10 MB o como texto pegado, uno de los dos; el texto se lee de una vez hasta un máximo, y un resumen más largo se divide en períodos más cortos; un resumen tiene como máximo 2000 líneas; el período es el que indica el usuario o, si no, el que figura en el resumen o el de la primera y la última línea; el modelo de lenguaje solo transcribe el resumen y la comparación con los movimientos la hace el sistema sin IA; una línea y un movimiento se emparejan si mueven la cuenta en el mismo sentido con hasta 4 días de diferencia, primero los de igual monto (los días más cercanos primero) y después los de descripción parecida cuyos montos difieren hasta un 30 %; mismo día y monto se marca "Coincide"; otro día u otro monto se propone "Modificar" con la fecha y el monto del resumen; una línea sin movimiento se propone "Crear", con la otra cuenta y la categoría del movimiento pasado más parecido o, si no hay, de la sugerencia del modelo; un movimiento del período que no figura en el resumen se propone "Eliminar", pero rechazado, porque puede no haberse acreditado todavía; sin líneas en la moneda de la cuenta no se propone eliminar nada; las líneas en otra moneda se guardan pero no se concilian; un movimiento dividido en varias cuentas no se ajusta en monto y se propone rechazado; si la otra cuenta está en otra moneda, su monto no se modifica; los elementos que vienen del resumen no se pueden quitar, solo rechazar; editar un elemento "Coincide" lo convierte en "Modificar"; no se aplica si un movimiento que la conciliación modifica o elimina cambió o se eliminó después de leer el resumen. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Elige "Subir un archivo" y selecciona el resumen, o elige "Pegar texto" y pega las líneas del resumen; opcionalmente indica "Inicio del período" y "Fin del período". |
| 2 | Usuario | Presiona "Leer resumen". |
| 3 | Sistema | Muestra "Leyendo el resumen…" y envía el texto del resumen a la API de Anthropic. |
| 4 | API de Anthropic | Devuelve los movimientos del resumen (fecha, descripción, un nombre legible, monto, sentido y moneda) y, si figuran, el período y los saldos inicial y final. |
| 5 | Sistema | Compara cada línea con los movimientos de la cuenta y propone un cambio por línea ("Coincide", "Modificar" o "Crear") y "Eliminar" para los movimientos del período que no figuran en el resumen. |
| 6 | Sistema | Guarda el archivo como documento (si se subió uno), crea la conciliación en borrador, informa "Resumen leído. Revisa los cambios propuestos antes de aplicarlos." y muestra los saldos inicial y final del resumen frente a los de la cuenta, con su diferencia, y la lista de cambios propuestos. |
| 7 | Usuario | Revisa los cambios: acepta o rechaza cada uno y, con "Editar movimiento", completa la otra cuenta de los movimientos nuevos que no la tienen. |
| 8 | Sistema | Actualiza cada elemento y recalcula los saldos y la diferencia. |
| 9 | Sistema | Continúa en el paso 5 de CU-009-001. |
| 10 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · Falta el archivo o el texto, el archivo pesa más de 10 MB o el período termina antes de empezar*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Señala el error: "Elige el archivo del resumen", "Pega el texto del resumen", "El archivo pesa más de 10 MB" o "El período no puede terminar antes de empezar". |
| 1.a.2 | — | Vuelve al paso 1. |

*1.b · El usuario envía el resumen al chatbot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Usuario | Adjunta el resumen en un mensaje al bot de Telegram, o pega sus movimientos, y pide conciliar la cuenta. |
| 1.b.2 | Sistema | Lee el resumen con la API de Anthropic, crea la conciliación en borrador y responde con un resumen de los cambios propuestos y lo que necesita revisión. |
| 1.b.3 | Usuario | Indica qué cambios aceptar o rechazar, completa la otra cuenta de los movimientos nuevos y pide aplicar o descartar. |
| 1.b.4 | Sistema | Actualiza los elementos, aplica o descarta la conciliación y responde con el resultado. |
| 1.b.5 | — | Fin del caso de uso. |

*3.a · El archivo no se puede leer o el texto es demasiado largo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Informa que el resumen no se pudo leer y que hay que enviar un PDF, una imagen, un CSV o texto, o, si es demasiado largo, que hay que dividirlo en períodos más cortos. No crea nada. |
| 3.a.2 | — | Vuelve al paso 1. |

*3.b · El Usuario está en el plan gratuito*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Informa que conciliar con un resumen está disponible en el plan premium y que en el plan gratuito puede conciliar la cuenta ingresando su saldo real. No envía el resumen a la API de Anthropic ni crea nada. |
| 3.b.2 | — | Vuelve al paso 3 de CU-009-001. |

*4.a · La API de Anthropic falla o su respuesta no se puede interpretar*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Informa el error y no crea la conciliación ni guarda el archivo. |
| 4.a.2 | — | Vuelve al paso 1. |

*5.a · El resumen tiene más de 2000 líneas, o no tiene líneas ni período*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Informa el error y no crea la conciliación. |
| 5.a.2 | — | Vuelve al paso 1. |

*5.b · Ningún movimiento pasado ni la sugerencia del modelo indican la otra cuenta de un movimiento nuevo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Propone el movimiento nuevo sin la otra cuenta, con el aviso "Elige la otra cuenta", y lo incluye en "Para revisar". |
| 5.b.2 | — | Vuelve al paso 6. |

*5.c · La línea coincide con un movimiento dividido o cuya otra cuenta está en otra moneda*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.c.1 | Sistema | Señala el elemento con "Movimiento dividido: ajústalo a mano" (y lo propone rechazado, solo con la fecha del resumen) o con "Otra moneda: revísalo". |
| 5.c.2 | — | Vuelve al paso 6. |

*6.a · El resumen no muestra el saldo final*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Muestra "El resumen no lo muestra: ingrésalo para comparar". |
| 6.a.2 | Usuario | Presiona "Ingresar el saldo" e ingresa el saldo final. |
| 6.a.3 | Sistema | Guarda el saldo, informa "Saldo final actualizado" y muestra la diferencia. |
| 6.a.4 | — | Vuelve al paso 7. |

*7.a · El usuario acepta eliminar un movimiento que no figura en el resumen*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Usuario | Marca "Aplicar" en un elemento "Eliminar". |
| 7.a.2 | Sistema | Incluye la eliminación en los cambios a aplicar. |
| 7.a.3 | — | Vuelve al paso 8. |

*7.b · El usuario edita un elemento que ya coincide*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Usuario | Presiona "Editar movimiento" en un elemento "Coincide", cambia el movimiento y guarda. |
| 7.b.2 | Sistema | Convierte el elemento en "Modificar" y lo marca como aceptado. |
| 7.b.3 | — | Vuelve al paso 8. |

*7.c · El usuario filtra los elementos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.c.1 | Usuario | Elige "Para revisar" o un tipo de cambio ("Crear", "Modificar", "Eliminar", "Coincide"). |
| 7.c.2 | Sistema | Muestra solo esos elementos, con su cantidad. |
| 7.c.3 | — | Vuelve al paso 7. |

*9.a · Al aplicar, un movimiento que la conciliación modifica o elimina cambió o se eliminó después de leer el resumen*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 9.a.1 | Sistema | Informa "No se pudo aplicar la conciliación", indica qué movimientos cambiaron y que hay que empezar una conciliación nueva, y no aplica ningún cambio. |
| 9.a.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-009-002 · Resumen leído y saldos comparados](../../imagenes/prototipo/cu-009-002-pantalla.png)

![CU-009-002 · Conciliación con un resumen pegado como texto](../../imagenes/prototipo/cu-009-002-formulario.png)

![CU-009-002 · Lectura del resumen en curso](../../imagenes/prototipo/cu-009-002-leyendo.png)

![CU-009-002 · Revisión de los cambios propuestos](../../imagenes/prototipo/cu-009-002-revision.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Cuenta | Lista con búsqueda | Sí | Cuenta de activo o pasivo del espacio de trabajo activo |
| Conciliar con | Pestañas | Sí | "Subir un archivo" o "Pegar texto" en este caso de uso |
| Archivo del resumen | Archivo | Sí, con "Subir un archivo" | PDF, imagen, CSV o texto, de hasta 10 MB |
| Texto del resumen | Texto de varias líneas | Sí, con "Pegar texto" | No vacío |
| Inicio del período | Fecha | No | Vacío usa el período del resumen |
| Fin del período | Fecha | No | No anterior al inicio del período |
| Aplicar (por elemento) | Casilla de verificación | No | Viene marcada salvo en "Eliminar" y en movimientos divididos |
| Saldo final | Número decimal | No | Solo si el resumen no lo muestra o se leyó mal |

Ejemplo ilustrativo de la conversación con el chatbot:

> **Usuario:** (adjunta el PDF del resumen de la tarjeta) Concilia la Visa con este resumen.
>
> **Sistema:** Leí 42 movimientos del resumen de la Visa del 1 al 30 de noviembre. 38 ya coinciden, 2 tienen otra fecha y los modifico, y faltan cargar 2: "Netflix" (lo pongo en Suscripciones, como el mes pasado) y "Farmacia Central", que no sé a qué cuenta va. ¿A qué cuenta va la compra de la farmacia?
>
> **Usuario:** A Salud. Aplica todo.
>
> **Sistema:** Listo: apliqué la conciliación. El saldo de la Visa coincide con el del resumen.

El archivo se puede arrastrar o elegir, se muestran su nombre y tamaño antes de enviarlo, y mientras se lee el resumen se avisa que puede tardar un minuto y se bloquea el formulario para no enviarlo dos veces; en la revisión, cada cambio indica por qué se propuso, los que necesitan atención se agrupan en "Para revisar" y "Aplicar cambios" queda deshabilitado hasta completarlos.
