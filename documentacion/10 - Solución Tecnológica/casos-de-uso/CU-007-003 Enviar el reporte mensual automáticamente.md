---
id: "CU-007-003"
nombre: "Enviar el reporte mensual automáticamente"
componente: "007 Reportes"
core: false
estado: borrador
---

# CU-007-003 Enviar el reporte mensual automáticamente

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** El envío mensual y su seguimiento por inflación se modelan como proceso programado independiente; se elimina «extend» de CU-007-002 y se conserva la navegación desde su notificación.

- Lo dispara el Tiempo como proceso independiente. Cubre el aviso de aumentos por encima de la inflación y reemplaza al CU-008-001 eliminado.
- Relevado contra el código el 14/12/2026 (rama `release/0.0.5`; backend `5e0fa13` y `743ef10`, todavía no integrado en `master`).
- Proceso programado: `MonthlyReportJob` (`web/.../service/report/`), `@Scheduled` con retardo inicial de 50 s y luego cada 1 h (`quickexpense.monthly-reports.*`), con ShedLock. Despacha `SendMonthlyReportsCommand` (`RequiredAccess.SystemOnly`).
- `MonthlyReportSender` (`expense/.../application/report/MonthlyReports.kt`):
  - Toma los espacios con `monthlyReportEnabled` (por defecto `true`; se cambia en la configuración del espacio, `UpdateWorkspace`, que requiere `MANAGE_WORKSPACE`: Administrador o dueño) cuya `NotificationSendWindow` está abierta (desde `quickexpense.notifications.send-hour`, por defecto 9, en la zona horaria del espacio).
  - Envío del reporte: solo si el día del mes es <= `CATCH_UP_DAYS` (7). `markSent` evita enviarlo dos veces. Publica `MonthlyReportDue(hasActivity)`. Si el mes no tuvo actividad o el reporte ya tenía la inflación del mes, marca el seguimiento como hecho.
  - Seguimiento con la inflación: en cada ejecución del mes siguiente al informado, si `findLatestUpTo(mes)` devuelve ese mes, `markInflationSent` (falla si el reporte no se envió o ya se hizo) y publica `MonthlyReportInflationDue` con las categorías de cuenta y los gastos recurrentes con `InflationStatus.AHEAD`. Si el reporte regenerado no tiene la inflación, revierte para reintentar. Si no hay gasto en pesos, no publica nada (queda marcado).
  - Una falla en un espacio no detiene a los demás.
- Suscriptores en `NotificationSubscribers.kt`: `NotifyMonthlyReport` (`MONTHLY_REPORT` o `MONTHLY_REPORT_EMPTY`) y `NotifyMonthlyReportInflation` (`MONTHLY_REPORT_INFLATION`), a todos los miembros, incluidos los de solo lectura y el dueño. Categoría `REPORTS` (en la interfaz, "Reporte mensual"), canal por defecto EMAIL. Enlace `/dashboard/reports?period=custom&from=...&to=...`.
- PDF: `MonthlyReportPdfs` lo genera al enviar, en el idioma del destinatario (cache de 15 minutos por espacio, mes e idioma). Email: `NotificationService` lo adjunta; si falla, manda el email sin adjunto. Telegram: `TelegramChannelSender` manda el PDF con el mensaje como pie; si falla el PDF, manda solo el mensaje; reintenta ante 429 o 5xx y abandona ante otros errores (por ejemplo, bot bloqueado).
- Textos: `web/src/main/resources/i18n/notifications/messages_es.properties` (`notification.MONTHLY_REPORT*`, `email.attachment`).
- Duda para el autor: el seguimiento con la inflación solo se hace durante el mes siguiente al informado; si la inflación se publicara más tarde, no se envía. Hoy se publica a mediados de mes, así que no debería pasar.
- Duda para el autor: igual que en CU-005-003, las notificaciones push no tienen un actor externo en la lista.
- Propuesta (no agregada): relación con CU-008-002 Configurar preferencias de notificación (canales de "Reporte mensual") y con CU-004-002 Gestionar espacios de trabajo (activación del reporte).
- Capturas de la aplicación en producción (`release/0.0.6`) con datos ficticios, tomadas el 15/12/2026; están en `imagenes/prototipo/` (ver 10.5.4).

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. El título del caso de uso se arma con `id` y `nombre` del frontmatter. -->

**Historial de revisión de la especificación**

| Versión | Responsable | Descripción de la Revisión | Fecha |
| --- | --- | --- | --- |
| 1.0 | Martín Luraschi | Versión inicial | 14/12/2026 |

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-007-003 |
| Nombre | Enviar el reporte mensual automáticamente |
| Componente | 007 Reportes |
| Requerimientos | RF-18; RNF-16; RNF transversales (ver 10.4.3) |
| Objetivo | Que los miembros de cada espacio reciban, sin pedirlo, el reporte de gastos del mes anterior, y que cuando se publique la inflación de ese mes sepan qué categorías y gastos recurrentes subieron más que ella. |
| Descripción | El primer día de cada mes, a la hora configurada para las notificaciones, cada miembro del espacio recibe el reporte de gastos del mes anterior: en la aplicación y por los canales que eligió, y por email o Telegram con el PDF adjunto. Si en el mes no hubo gastos, recibe un aviso. Como la inflación de un mes se publica a mediados del siguiente, cuando sale el sistema vuelve a enviar el reporte, ahora comparado con la inflación, con las categorías de cuenta y los gastos recurrentes que subieron más que ella. Así el usuario detecta, por ejemplo, un servicio que aumentó por encima de los precios. |
| Actores primarios | Tiempo |
| Actores secundarios | Usuario (miembros del espacio que reciben el reporte); API de indicadores; Servidor de correo; Telegram |
| Evento disparador | Se cumple el intervalo del proceso programado (al iniciar el sistema y luego cada hora): en los primeros días del mes para el reporte y, durante el resto del mes, para el reenvío con la inflación. |
| Precondición | El espacio de trabajo tiene activado el reporte mensual (opción "Reporte mensual" de su configuración, activada por defecto y modificable por un administrador). |
| Poscondición | Cada miembro del espacio recibió una sola vez el reporte del mes anterior, o el aviso de que no hubo gastos, y, si corresponde, una sola vez el reenvío con la inflación; el sistema registra ambos envíos para no repetirlos. |
| Casos de uso relacionados | CU-007-002 Consultar reporte de gastos comparte el cálculo del informe. CU-008-002 configura los canales y CU-004-002 activa el envío mensual del espacio; no son relaciones «extend» ni «include». |
| Puntos de extensión y condiciones | No extiende la consulta interactiva. El tiempo inicia un proceso independiente para el mes calendario anterior, solo en espacios con reporte mensual activado y respetando las reglas de horario, envío y reenvío. Las notificaciones permiten iniciar CU-007-002 con el mes correspondiente. |
| Reglas de negocio | El reporte cubre el mes calendario anterior y se envía el día 1, a partir de la hora de envío de notificaciones (9 h por defecto), en la zona horaria del espacio; si no pudo enviarse ese día, se envía en las ejecuciones siguientes hasta el día 7 inclusive y después se omite, al igual que si el espacio activa el reporte después de ese día; cada reporte se envía una sola vez por espacio y mes; lo reciben todos los miembros, incluidos los de solo lectura, siempre en la bandeja de notificaciones y por los canales elegidos para la categoría "Reporte mensual" (por defecto, email); email y Telegram adjuntan el PDF en el idioma del destinatario; un mes sin gastos, pagos de gastos recurrentes ni pagos de pasivos genera un aviso sin adjunto; el reenvío con la inflación se hace una sola vez, durante el mes siguiente al informado, cuando la API de indicadores publica la inflación de ese mes; no hay reenvío si el reporte no se envió, si ya incluía la inflación del mes, si el mes no tuvo actividad o si no hubo gastos en pesos; el reenvío nombra las categorías de cuenta y los gastos recurrentes cuya variación frente al mes anterior quedó por encima de la inflación por más de 0,5 puntos, de mayor a menor variación, y el gasto sin categoría no se nombra; si nada subió más que la inflación, el reenvío lo informa; la falla en un espacio no impide el envío en los demás. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Tiempo | Se cumple el intervalo del proceso programado en uno de los primeros 7 días del mes. |
| 2 | Sistema | Selecciona los espacios con el reporte mensual activado en los que, en su zona horaria, ya es la hora de envío de notificaciones. |
| 3 | Sistema | Genera el informe de gastos del mes anterior de cada espacio y registra su envío. |
| 4 | Sistema | Notifica a todos los miembros del espacio que el reporte del mes está listo y guarda la notificación en su bandeja. |
| 5 | Servidor de correo | Entrega el email con el PDF del reporte adjunto a los miembros que eligieron ese canal y tienen el correo verificado. |
| 6 | Telegram | Entrega el PDF del reporte con el mensaje a los miembros que vincularon su cuenta y eligieron ese canal. |
| 7 | Tiempo | Se cumple el intervalo del proceso programado en una fecha posterior del mismo mes. |
| 8 | Sistema | Consulta en la API de indicadores si ya se publicó la inflación del mes informado. |
| 9 | API de indicadores | Informa la inflación del mes informado. |
| 10 | Sistema | Regenera el reporte con la comparación con la inflación e identifica las categorías de cuenta y los gastos recurrentes que subieron más que ella, y registra el reenvío. |
| 11 | Sistema | Notifica a todos los miembros la inflación publicada y lo que subió más que ella, y reenvía el PDF actualizado por email y Telegram a quienes eligieron esos canales. |
| 12 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · Ya pasaron los primeros 7 días del mes sin enviar el reporte*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Omite el reporte de ese mes, porque el sistema estuvo fuera de servicio o el espacio activó el reporte más tarde. |
| 1.a.2 | — | Vuelve al paso 7. |

*2.a · El espacio tiene desactivado el reporte mensual*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | No genera ni envía el reporte de ese espacio. |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · Todavía no es la hora de envío de notificaciones en el espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Deja el espacio para una ejecución posterior. |
| 2.b.2 | — | Vuelve al paso 1. |

*3.a · El reporte del mes ya se envió*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | No lo vuelve a enviar. |
| 3.a.2 | — | Vuelve al paso 7. |

*3.b · En el mes no hubo gastos, pagos de gastos recurrentes ni pagos de pasivos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Notifica a los miembros que no hay reporte del mes porque no se registraron gastos, sin adjuntar el PDF. |
| 3.b.2 | Sistema | Registra que ese mes no tendrá reenvío con la inflación. |
| 3.b.3 | — | Fin del caso de uso. |

*3.c · El reporte ya incluye la inflación del mes*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Sistema | Envía el reporte, ya comparado con la inflación del mes, y registra que no hace falta el reenvío. |
| 3.c.2 | — | Fin del caso de uso. |

*3.d · Falla la generación o el envío en un espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Sistema | Registra el error y continúa con los demás espacios. |
| 3.d.2 | — | Vuelve al paso 1; el espacio se reintenta en la siguiente ejecución. |

*5.a · No se puede generar el PDF para un destinatario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Envía el email sin el adjunto, o el mensaje de Telegram sin el PDF; ambos incluyen el enlace al informe. |
| 5.a.2 | — | Vuelve al paso 7. |

*5.b · El miembro no tiene el correo verificado, no vinculó Telegram o no eligió esos canales*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Entrega la notificación solo en la bandeja y por los demás canales que el miembro tenga disponibles. |
| 5.b.2 | — | Vuelve al paso 7. |

*6.a · Telegram no está disponible o rechaza el envío*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Reintenta el envío más tarde si Telegram no responde o está saturado; si rechaza el envío, por ejemplo porque el usuario bloqueó al bot, lo abandona. |
| 6.a.2 | — | Vuelve al paso 7. |

*9.a · La inflación del mes todavía no se publicó*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 9.a.1 | Sistema | No reenvía el reporte y vuelve a consultar en la siguiente ejecución, hasta el fin del mes. |
| 9.a.2 | — | Vuelve al paso 7. |

*10.a · El reporte regenerado todavía no incluye la inflación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.a.1 | Sistema | Descarta el registro del reenvío para reintentarlo en la siguiente ejecución. |
| 10.a.2 | — | Vuelve al paso 7. |

*10.b · En el mes no hubo gastos en pesos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.b.1 | Sistema | Registra el reenvío como hecho sin notificar, porque no hay gastos que comparar con la inflación. |
| 10.b.2 | — | Fin del caso de uso. |

*10.c · Ninguna categoría ni gasto recurrente subió más que la inflación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.c.1 | Sistema | Notifica a los miembros que en ese mes nada subió más que la inflación, con el PDF actualizado por email y Telegram. |
| 10.c.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-007-003 · Activación del reporte mensual en el espacio de trabajo](../../imagenes/prototipo/cu-007-003-pantalla.png)

![CU-007-003 · Canales del reporte mensual en las preferencias de notificación](../../imagenes/prototipo/cu-007-003-notificacion.png)

El proceso no tiene pantalla propia; los miembros reciben tres tipos de notificación (textos en español; ejemplo ilustrativo con el espacio "Casa" y el mes de noviembre de 2026):

- Reporte del mes: título "Tu reporte de gastos de noviembre de 2026 en Casa" y cuerpo "Así gastó Casa en noviembre de 2026: totales, categorías y la comparación con el mes anterior."; el email agrega "El reporte está adjunto a este email en PDF." y Telegram envía el PDF con el mensaje como pie.
- Mes sin gastos: título "No hay reporte de gastos de noviembre de 2026 en Casa" y cuerpo "No se registraron gastos en Casa en noviembre de 2026, así que no hay reporte."
- Reenvío con la inflación: título "Salió la inflación de noviembre de 2026" con el porcentaje, y un cuerpo que nombra las categorías de cuenta y los gastos recurrentes que subieron más que la inflación, o indica "En noviembre de 2026, nada subió más que la inflación en Casa.".

Las notificaciones llegan a la hora configurada en la zona horaria del espacio, en el idioma de cada destinatario y por los canales que eligió, y al abrirlas muestran el informe de gastos de ese mes en la aplicación; cada espacio puede desactivar el envío desde su configuración.
