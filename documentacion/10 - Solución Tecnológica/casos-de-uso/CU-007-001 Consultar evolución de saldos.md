---
id: "CU-007-001"
nombre: "Consultar evolución de saldos"
componente: "007 Reportes"
core: false
estado: borrador
---

# CU-007-001 Consultar evolución de saldos

## Notas internas

- Confirmación del autor (16/12/2026): Inicio ya muestra un resumen de saldos; la consulta detallada y la evolución se mantienen en Saldos.

- Relevado contra el código el 14/12/2026 (rama `release/0.0.5`).
- Frontend: `src/app/dashboard/balances/page.tsx` (sección "Saldos" del menú), `BalanceAreaChart.tsx`, `src/components/RangePicker.tsx`, hooks `useBalances` y `useTotalBalanceReport` (`useBalanceReports.ts`). Textos en `messages/es/balances.json` y `messages/es/dateRange.json`.
- Backend (`BalanceController`, `/balance`):
  - `GET /balance` → `GetAccountBalancesQuery(ASSET, LIABILITY)`: saldo actual de cada cuenta de activo y de pasivo (débitos − créditos).
  - `GET /balance/reports/{from}/{to}?timezone=&dateLimit=` → `GetTotalBalanceReportQuery`: historia diaria de cada cuenta de **activo** (`BalanceHistoryReportBuilder`, saldo al final de cada día; si hay más días que `dateLimit`, elige ese número de días repartidos). El frontend pide `dateLimit=48`.
  - `GET /balance/{id}/report/{from}/{to}` (`GetBalanceHistoryReportQuery`, una sola cuenta) existe pero el frontend no lo usa.
  - Todas son `WorkspaceQuery`: requieren `READ_DATA` (rol Solo lectura o superior).
- Asistente de IA: `getTotalBalanceReport` en `ReadAiToolAdapter` (lo cubre CU-003-002).
- Observaciones para el autor:
  - El historial usa la **zona horaria del navegador** (`Intl.DateTimeFormat().resolvedOptions().timeZone`), no la del espacio de trabajo como el resto de los reportes. ¿Se corrige o se documenta así?
  - Los totales por moneda suman los saldos de activos y pasivos tal como vienen (los pasivos con saldo deudor negativo restan). El comentario del frontend dice que incluye cuentas de patrimonio, pero el endpoint solo devuelve activos y pasivos.
  - El gráfico dibuja todas las cuentas de activo en el mismo eje aunque tengan monedas distintas.
  - La consigna del CU dice "por cuenta, total, por moneda": el historial es por cuenta (una serie por cuenta de activo), no hay serie del total en el tiempo; el total por moneda es solo del saldo actual.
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
| Identificación | CU-007-001 |
| Nombre | Consultar evolución de saldos |
| Componente | 007 Reportes |
| Requerimientos | RF-16; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario conozca el saldo actual de sus cuentas, el total por moneda y cómo evolucionó el saldo de sus cuentas de activo en un período. |
| Descripción | El usuario quiere saber cuánto dinero tiene y cuánto debe. Inicio ofrece un resumen de saldos. En la sección "Saldos" ve el saldo actual de cada cuenta de activo y de pasivo, con su tipo y su moneda, y el total por moneda. Debajo, un gráfico muestra cómo cambió día a día el saldo de cada cuenta de activo en el período que elija: este mes, el mes pasado, este trimestre, los últimos 90 días, este año, el año pasado o un rango de fechas propio. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario quiere consultar sus saldos o su evolución. |
| Precondición | El usuario inició sesión y es miembro del espacio de trabajo activo con rol Solo lectura o superior. |
| Poscondición | El sistema muestra los saldos actuales, los totales por moneda y la evolución de los saldos de las cuentas de activo en el rango elegido; no se modifica ningún dato. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Ninguno |
| Reglas de negocio | Los saldos actuales se muestran para las cuentas de activo y de pasivo del espacio; el saldo de una cuenta es la suma de sus débitos menos la de sus créditos; los totales se calculan por moneda, sin conversión entre monedas; la evolución se muestra solo para las cuentas de activo, con el saldo al final de cada día del rango; si el rango tiene más de 48 días, se muestran 48 días repartidos de forma pareja; el rango por defecto es el mes actual. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a la sección "Saldos". |
| 2 | Sistema | Muestra, en "Saldos actuales", el total por moneda y una tabla con el nombre, el tipo y el saldo de cada cuenta de activo y de pasivo. |
| 3 | Sistema | Muestra, en "Saldo en el tiempo", el gráfico de la evolución diaria del saldo de cada cuenta de activo durante el mes actual. |
| 4 | Usuario | Elige otro rango de fechas. |
| 5 | Sistema | Actualiza el gráfico con la evolución del saldo de cada cuenta de activo en el rango elegido. |
| 6 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El espacio no tiene cuentas de activo ni de pasivo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Informa "No hay saldos para mostrar". |
| 2.a.2 | — | Vuelve al paso 3. |

*2.b · No se pueden obtener los saldos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Informa que no se pudieron cargar los saldos. |
| 2.b.2 | — | Fin del caso de uso. |

*4.a · El usuario elige un rango personalizado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Usuario | Selecciona "Rango personalizado". |
| 4.a.2 | Sistema | Muestra un calendario para elegir el rango. |
| 4.a.3 | Usuario | Elige la fecha de inicio y la fecha de fin. |
| 4.a.4 | — | Vuelve al paso 5. |

*5.a · El espacio no tiene cuentas de activo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Informa "No hay historial de saldos en este rango". |
| 5.a.2 | — | Fin del caso de uso. |

*5.b · No se puede obtener la evolución de los saldos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Informa que no se pudieron cargar los informes de saldos. |
| 5.b.2 | — | Vuelve al paso 4. |

**Prototipo de la interfaz de usuario**

![CU-007-001 · Evolución de saldos](../../imagenes/prototipo/cu-007-001-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Rango de fechas | Selección: Este mes, El mes pasado, Este trimestre, Últimos 90 días, Este año, El año pasado o Rango personalizado | Sí | Por defecto, Este mes |
| Rango personalizado | Rango de fechas en un calendario | Sí, si se elige Rango personalizado | Fecha de inicio y fecha de fin |

La pantalla reúne en una sola vista los saldos actuales, con totales por moneda destacados arriba, y el gráfico de evolución con una serie por cuenta, leyenda y detalle al pasar el cursor. Limitar el gráfico a 48 días mantiene legibles los rangos largos.
