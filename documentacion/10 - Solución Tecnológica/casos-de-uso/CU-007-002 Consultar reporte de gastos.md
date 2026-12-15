---
id: "CU-007-002"
nombre: "Consultar reporte de gastos"
componente: "007 Reportes"
core: true
estado: borrador
---

# CU-007-002 Consultar reporte de gastos

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se elimina el «extend» de CU-007-003: consultar un informe y enviarlo por tiempo son objetivos y disparadores distintos. Reutilizar el cálculo no crea una relación UML entre ambos.

- Antes "Consultar reporte mensual de gastos". El envío automático se especifica separadamente en CU-007-003.
- **Caso de uso core 2 (14/12/2026), se presenta en la primera etapa.** El foco es el reporte de gastos con la comparación con la inflación.
- Implementado en el código (relevado el 03/12/2026): períodos de semana actual o anterior, mes en curso, mes actual o anterior, año actual y rango libre; ~~desglose categoría de cuenta → categoría de movimiento~~ (14/12/2026: el desglose tiene tres niveles, categoría de cuenta → cuenta de gastos → categoría de movimiento); comparación con el período anterior; comparación con la inflación en pesos (por encima, por debajo o a la par, con un margen de 0,5 puntos), también por gasto recurrente; pagos de pasivos; página web con gráficos y descarga en PDF.
- Inflación en el código: los períodos mensuales usan la inflación mensual, el año usa la interanual y las semanas y rangos libres usan la mensual prorrateada. Si el IPC del mes esperado todavía no se publicó, usa el último disponible y lo marca como desactualizado. Esto difiere de la propuesta del 17/11/2026 de más abajo (solo nominal para semanas y rangos parciales). (Verificado el 14/12/2026: sigue así. Un rango libre que coincide con un mes calendario completo se trata como mes.)
- **Envío automático implementado** en `release/0.0.5` (backend `5e0fa13` y `743ef10`, 13/12/2026), todavía no integrado en `master` (detalle en CU-007-003):
  - El día 1, a la hora de envío de notificaciones y en la zona horaria del espacio, cada miembro recibe el reporte del mes anterior por la categoría de notificaciones ~~"Reportes"~~ "Reporte mensual" (14/12/2026: así se llama en la interfaz; en el código es `REPORTS`) (email por defecto; también Telegram, push y la campana). Email y Telegram adjuntan el PDF en el idioma del destinatario. Un mes sin gastos manda un aviso sin adjunto. Cada espacio puede desactivarlo.
  - Cuando se publica la inflación de ese mes (a mediados del siguiente), el reporte se vuelve a enviar con la comparación y **la lista de categorías de cuenta y gastos recurrentes que subieron más que la inflación**, o un aviso de que ninguno subió. Se envía una sola vez; se omite si el reporte ya tenía la inflación, si ~~no hubo movimientos~~ no hubo actividad (14/12/2026: ni gastos, ni ocurrencias confirmadas, ni pagos de pasivos) o si no hubo gastos en pesos.
- El envío automático es CU-007-003, con disparador Tiempo. También cubre el aviso de aumentos por encima de la inflación; CU-008-001 se eliminó.
- Decisiones del autor (17/11/2026):
  - **Qué es gasto:** las imputaciones (*postings*) a cuentas de tipo `EXPENSE` cuyo movimiento cae en el período; no el movimiento entero. ~~Gasto = débitos − créditos en cuentas de gasto, así que los reintegros y devoluciones **restan**.~~ (14/12/2026: el código suma **solo los débitos** a cuentas de gastos, `ExpenseReportQuerySQLRepository.sumExpenses` con `p.isDebit = true`; los créditos, como reintegros o devoluciones, **no restan**. ¿Es lo buscado o hay que corregir el código?) La categoría de cuenta sale de la cuenta de cada imputación; la categoría de movimiento, del movimiento.
  - **Desglose:** monto por categoría de cuenta de gasto → monto por categoría de movimiento. (14/12/2026: con un nivel intermedio por cuenta de gastos; ver arriba.)
  - **Monedas:** solo totales por moneda, sin consolidar (por ahora). (14/12/2026: coincide; una sección o pestaña por moneda.)
  - **Período configurable:** semana, mes, año o rango de fechas libre. Límites según la zona horaria del espacio de trabajo; fecha de fin inclusiva. (14/12/2026: coincide; "Este año" va del 1 de enero a hoy y "Esta semana" del lunes a hoy.)
  - **Comparación con el período anterior:** mes → mes calendario anterior; rango libre → rango de la misma duración inmediatamente anterior. (14/12/2026: coincide. Además: "Esta semana" y "Mes en curso" se comparan con los mismos días de la semana o del mes anterior, y "Este año" con el mismo tramo del año anterior.)
  - ~~**Ajuste por inflación:** el autor lo quiere, con la limitación de que el IPC de un mes se publica alrededor del 12–15 del mes siguiente. Propuesta (a confirmar): comparación real solo para períodos de meses completos y cuando ya está publicado el IPC de los meses involucrados; si falta, se muestra solo la variación nominal con la aclaración de que el ajuste está pendiente; semanas y rangos parciales, solo nominal.~~ (14/12/2026: el código compara todos los períodos con la inflación, ver la nota de inflación de arriba.)
  - **Exportación a PDF:** generada en el backend (la reutiliza el envío automático). (14/12/2026: coincide.)
  - ~~**Reporte mensual por defecto:** se envía por **Telegram** como PDF; el envío por email queda para más adelante.~~ (14/12/2026: el canal por defecto de la categoría es el **email**; Telegram es opcional y también adjunta el PDF.)
  - **Pendiente de confirmar:** ~~el nombre del caso de uso ("mensual") ya no refleja el período configurable~~ (resuelto: se renombró a "Consultar reporte de gastos"); QUICK-27 (Plane) menciona también las deudas, que con esta definición no cuentan como gasto. (14/12/2026: el reporte muestra los pagos de pasivos en una sección aparte, aclarando que no se cuentan como gastos.)
- Referencias al código (14/12/2026):
  - Consulta `GenerateExpenseReportQuery` (`WorkspaceQuery`, `READ_DATA`: rol Solo lectura o superior) y `ExpenseReportGenerator` (`expense/.../application/report/GenerateExpenseReport.kt`); períodos en `ReportPeriod.resolve` (`domain/entity/report/ReportPeriod.kt`); modelo en `ExpenseReport.kt`.
  - Endpoints `GET /reports/expenses?period=&from=&to=` y `GET /reports/expenses/pdf?period=&from=&to=&language=` (`ReportController`). El PDF lo arma `ExpenseReportPdfRenderer` (Thymeleaf + OpenHTMLToPDF, A4, gráficos SVG, español o inglés).
  - Inflación: `InflationDataProvider.findLatestUpTo` (implementación `CurrencyApiInflationDataProvider`, la API de indicadores); si la fuente no responde devuelve null y no hay comparación. Fórmula: variación real = (1 + variación) / (1 + inflación) − 1; `ON_PAR` si |real| < 0,5 puntos. Prorrateo: ((1 + m)^(días / 30,4375) − 1).
  - Gastos recurrentes: aparecen si tienen ocurrencias CONFIRMED con fecha real en el período (`findConfirmedByRealDateBetween`); se compara con las del período anterior.
  - Pagos de pasivos: débitos a cuentas LIABILITY (`sumLiabilityPayments`).
  - Frontend: `src/app/dashboard/reports/` (`page.tsx`, `PeriodPicker.tsx`, `ReportSummary.tsx`, `TotalsTiles.tsx`, `InflationCard.tsx`, `CurrencyReport.tsx`, `CategoryCharts.tsx`, `DrilldownTable.tsx`, `CurrencyTables.tsx`, `PdfButton.tsx`); textos en `messages/es/reports.json`. La interfaz lo llama "Informe de gastos" (menú "Informes"), no "reporte".
  - Asistente de IA: `getExpenseReport` en `ReadAiToolAdapter` (lo cubre CU-003-002).
- Dudas para el autor (14/12/2026):
  - Reintegros: ver la nota tachada de "Qué es gasto".
  - El frontend no deja elegir fechas posteriores a hoy en el rango personalizado, pero el backend sí las acepta. "Este mes" incluye los días que faltan del mes y se compara con el mes anterior completo.
  - La comparación de "Este año" (1 de enero a hoy contra el mismo tramo del año anterior) usa la inflación interanual.
  - El código no nombra la fuente de la inflación (la obtiene de la API de indicadores). En la descripción dice "inflación publicada"; si se quiere nombrar al INDEC, confirmarlo y citarlo.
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
| Identificación | CU-007-002 |
| Nombre | Consultar reporte de gastos |
| Componente | 007 Reportes |
| Requerimientos | RF-17; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario sepa cuánto gastó en un período, en qué lo gastó, cómo cambió respecto del período anterior y si ese cambio fue mayor o menor que la inflación, y que pueda descargarlo en PDF. |
| Descripción | El usuario quiere entender en qué se le va el dinero y si sus gastos crecen más rápido que los precios. Elige un período (esta semana o la anterior, el mes en curso, este mes o el anterior, este año o un rango propio) y el sistema le muestra, por moneda, el total gastado, el del período anterior y la variación. Para los gastos en pesos, compara esa variación con la inflación publicada y le indica si está por encima, por debajo o a la par. Puede ver el detalle por categoría de cuenta, cuenta y categoría de movimiento, la evolución de sus gastos recurrentes y lo que destinó a pagar deudas, con gráficos, y descargar el informe en PDF. |
| Actores primarios | Usuario |
| Actores secundarios | API de indicadores |
| Evento disparador | El usuario ingresa a la sección "Informes" o abre el enlace de una notificación del reporte mensual. |
| Precondición | El usuario inició sesión y es miembro del espacio de trabajo activo con rol Solo lectura o superior. |
| Poscondición | El sistema muestra el informe de gastos del período elegido, comparado con el período anterior y, en pesos, con la inflación, o entrega su PDF; no se modifica ningún dato. |
| Casos de uso relacionados | CU-007-003 Enviar el reporte mensual automáticamente comparte el cálculo del reporte; es un proceso programado independiente, sin relación «extend» ni «include». |
| Puntos de extensión y condiciones | No tiene un punto de extensión para el envío mensual. La notificación producida por CU-007-003 puede iniciar esta consulta con el mes del reporte seleccionado; el cálculo compartido se documenta en el diseño. |
| Reglas de negocio | El gasto de un período es la suma de los débitos a cuentas de gastos de los movimientos con fecha en el período; los créditos a esas cuentas, como reintegros, no se restan; los débitos a cuentas de pasivo se informan aparte como pagos de pasivos y no cuentan como gasto; los límites del período se toman en la zona horaria del espacio y ambas fechas son inclusivas; los totales se informan por moneda, sin conversión entre monedas; "Esta semana" va del lunes a hoy, "Mes en curso" del día 1 a hoy, "Este mes" y "El mes pasado" abarcan el mes completo y "Este año" va del 1 de enero a hoy; el período anterior es la semana, el mes o el tramo del año anterior equivalente y, para un rango personalizado, el rango de igual duración inmediatamente anterior, salvo que el rango sea un mes calendario completo, que se compara con el mes anterior; la variación porcentual no se informa si el período anterior no tiene gastos; la comparación con la inflación solo se hace en pesos y usa la inflación mensual para los períodos mensuales, la interanual para el año y la mensual prorrateada a la duración del período para las semanas y los rangos; si la inflación del mes que corresponde todavía no se publicó, se usa la última disponible y se avisa que está desactualizada; la variación real es la variación del gasto descontada la inflación y se considera a la par si está a menos de 0,5 puntos, y por encima o por debajo en otro caso; un gasto recurrente aparece si tiene pagos confirmados con fecha real en el período, y se informan sus montos reales y su cantidad de pagos frente al período anterior; la categoría de cuenta es la de cada cuenta de gastos y la categoría de movimiento es la del movimiento, y lo que no tiene categoría se agrupa como "Sin categoría". |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a la sección "Informes". |
| 2 | Sistema | Consulta en la API de indicadores la inflación del mes en que termina el período "Este mes", que se usa por defecto. |
| 3 | API de indicadores | Informa la inflación mensual, acumulada en el año e interanual del último mes publicado. |
| 4 | Sistema | Muestra el período del informe, el período con el que se compara, la zona horaria del espacio y la fecha de generación. |
| 5 | Sistema | Muestra, por cada moneda, el total gastado, el total del período anterior, la variación y, en pesos, la comparación con la inflación. |
| 6 | Sistema | Muestra los datos de inflación: mes, inflación mensual, en lo que va del año e interanual, y la tasa aplicada a las comparaciones. |
| 7 | Sistema | Muestra, por cada moneda, el gráfico de distribución del gasto por categoría de cuenta y el de comparación con el período anterior. |
| 8 | Sistema | Muestra, por cada moneda, la tabla "Gastos por categoría", desplegable de categoría de cuenta a cuenta y de cuenta a categoría de movimiento, con el monto del período, el del período anterior, la variación, la participación y la comparación con la inflación. |
| 9 | Sistema | Muestra, por cada moneda, las categorías de cuenta ordenadas por variación, los gastos recurrentes con su cantidad de pagos y su variación, y los pagos de pasivos con su total. |
| 10 | Usuario | Selecciona otro período en "Período del informe". |
| 11 | Sistema | Genera el informe del período elegido y lo muestra como en los pasos 4 a 9. |
| 12 | Usuario | Presiona "Descargar PDF". |
| 13 | Sistema | Genera el informe en PDF, en el idioma de la interfaz, y lo descarga. |
| 14 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario abre el enlace de la notificación del reporte mensual*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Abre el informe con el rango personalizado del mes del reporte, que se compara con el mes anterior y con la inflación mensual. |
| 1.a.2 | — | Vuelve al paso 2. |

*3.a · La API de indicadores no responde o no tiene datos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Genera el informe sin comparación con la inflación. |
| 3.a.2 | Sistema | Informa "No hay datos de inflación disponibles" en el recuadro de inflación. |
| 3.a.3 | — | Vuelve al paso 4. |

*3.b · La inflación del mes que corresponde todavía no se publicó*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Usa la inflación del último mes publicado. |
| 3.b.2 | Sistema | Avisa que los datos de inflación están desactualizados, indicando el último mes disponible y el mes que se usará cuando se publique. |
| 3.b.3 | — | Vuelve al paso 4. |

*4.a · No se puede generar el informe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Informa que no se pudo cargar el informe de gastos. |
| 4.a.2 | — | Vuelve al paso 10. |

*5.a · No hay gastos ni pagos que informar en el período ni gastos en el anterior*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Muestra el resumen y los datos de inflación, e informa "No hay gastos en este período". |
| 5.a.2 | — | Vuelve al paso 10. |

*5.b · Hay gastos en más de una moneda*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Muestra un total por cada moneda y una pestaña por moneda con sus gráficos y tablas. |
| 5.b.2 | Usuario | Selecciona la pestaña de la moneda que quiere ver. |
| 5.b.3 | — | Vuelve al paso 7. |

*5.c · El período anterior no tiene gastos con los que comparar*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.c.1 | Sistema | Muestra "—" en la variación y en la comparación con la inflación, con la aclaración "No hay datos del período anterior". |
| 5.c.2 | — | Vuelve al paso 6. |

*5.d · La moneda no es el peso argentino*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.d.1 | Sistema | Muestra los montos y la variación de esa moneda sin comparación con la inflación. |
| 5.d.2 | — | Vuelve al paso 6. |

*10.a · El usuario elige un rango personalizado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.a.1 | Usuario | Selecciona "Rango personalizado". |
| 10.a.2 | Sistema | Muestra un calendario que no permite elegir fechas posteriores a hoy e informa "Elige una fecha de inicio y una de fin para ver el informe". |
| 10.a.3 | Usuario | Elige la fecha de inicio y la fecha de fin. |
| 10.a.4 | — | Vuelve al paso 11. |

*12.a · El usuario abre el PDF en una pestaña nueva*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 12.a.1 | Usuario | Elige "Abrir en una pestaña nueva" en las opciones del botón de PDF. |
| 12.a.2 | Sistema | Genera el PDF y lo abre en una pestaña nueva del navegador. |
| 12.a.3 | — | Fin del caso de uso. |

*13.a · No se puede generar el PDF*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 13.a.1 | Sistema | Informa que no se pudo descargar el informe de gastos. |
| 13.a.2 | — | Vuelve al paso 12. |

**Prototipo de la interfaz de usuario**

![CU-007-002 · Reporte de gastos comparado con la inflación](../../imagenes/prototipo/cu-007-002-pantalla.png)

![CU-007-002 · Gráficos del reporte de gastos](../../imagenes/prototipo/cu-007-002-graficos.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Período del informe | Selección: Esta semana, La semana pasada, Mes en curso, Este mes, El mes pasado, Este año o Rango personalizado | Sí | Por defecto, Este mes |
| Rango personalizado | Rango de fechas en un calendario | Sí, si el período es Rango personalizado | Fecha de inicio y fecha de fin; no posteriores a hoy en la zona horaria del espacio; la de inicio no puede ser posterior a la de fin |

El período elegido queda en la dirección de la página, de modo que el informe se puede volver a abrir o compartir con el mismo período, y las notificaciones del reporte mensual abren directamente el mes que informan. La información va de lo general a lo particular (totales, inflación, gráficos y tablas desplegables), cada moneda tiene su propia pestaña, los valores sin datos de comparación se marcan con "—" y una aclaración, y el PDF se descarga en el idioma de la interfaz.
