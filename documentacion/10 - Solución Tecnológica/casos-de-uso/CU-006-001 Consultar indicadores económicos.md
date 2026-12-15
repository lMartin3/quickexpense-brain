---
id: "CU-006-001"
nombre: "Consultar indicadores económicos"
componente: "006 Indicadores económicos"
core: false
estado: borrador
---

# CU-006-001 Consultar indicadores económicos

## Notas internas

- Antes CU-006-003. Se eliminaron "Actualizar índice de inflación" y "Actualizar cotización del dólar": los datos los mantiene el API de indicadores, que es otro sistema (reorganización del 14/12/2026).
- ~~No implementado. A confirmar dónde se muestran.~~ Implementado (verificado el 14/12/2026 en `release/0.0.5`): se muestran en la sección "Herramientas" del menú lateral, en las páginas "Calculadora de inflación" y "Tipo de cambio del dólar". Los datos vienen del API de indicadores del autor.
- Relevado contra el código (`release/0.0.5`) el 14/12/2026:
  - Frontend: `src/app/dashboard/tools/inflation/page.tsx` y `src/app/dashboard/tools/exchange-rate/page.tsx`; hooks en `src/hooks/useCurrencyTools.ts`; textos en `messages/es/tools.json`. Menú: `src/components/app-sidebar.tsx`.
  - Endpoints: `GET /currency/inflation?amount&from&to` y `GET /currency/exchange-rate?date` (`CurrencyController`). Consultas: `CalculateInflationQuery` y `GetArsUsdExchangeRateQuery`, ambas `RequiredAccess.AnyUser` (cualquier usuario autenticado, sin rol en un espacio).
  - Cálculo de inflación (`CalculateInflationHandler`): producto de `1 + % mensual` de cada mes posterior al de origen hasta el de destino; si el destino es anterior, divide (deflacta). Monto no negativo. Redondeo a 2 decimales. Si falta el dato de algún mes (incluido el de origen o destino) lanza `InflationDataNotFoundException` (404) con los meses faltantes.
  - Cotización (`GetArsUsdExchangeRateHandler`): la última publicada hasta el fin del día pedido (hoy por defecto) en la zona horaria del espacio de trabajo activo (o la predeterminada). Rechaza fechas futuras (400). 404 si no hay cotización en ningún sentido. Los dos sentidos (USD→ARS y ARS→USD) son independientes (compra y venta), puede faltar uno.
  - Proveedor: `CurrencyApiClient` (`quickexpense.currency-api.url` y `token`); `CurrencyApiExchangeRateProvider` solo usa el historial del último mes (`/last-month`); caché de 10 min para cotizaciones y 1 h para inflación. Si el API no responde o no está configurada, los proveedores devuelven "sin datos", así que el usuario ve el mismo error que cuando falta el dato.
  - Los mensajes de error del backend se muestran tal cual en la página (texto en inglés, por ejemplo "No inflation data available for 2026-12"). Duda: ¿se traducen antes de la entrega?
- El asistente por chat ofrece las dos consultas (`calculateArsInflation` y `getArsUsdExchangeRate` en `ReadAiToolAdapter`): se documentan en CU-003-002. El reporte de gastos (CU-007-002) usa la misma fuente de inflación.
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
| Identificación | CU-006-001 |
| Nombre | Consultar indicadores económicos |
| Componente | 006 Indicadores económicos |
| Requerimientos | RF-15; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario conozca cuánto vale en otro mes un monto en pesos según la inflación mensual de Argentina, y la cotización ARS/USD vigente al cierre de un día. |
| Descripción | En la sección Herramientas, el usuario tiene dos consultas. En la Calculadora de inflación ingresa un monto en pesos y dos meses, y el Sistema le muestra a cuánto equivale ese monto en el mes de destino y la inflación acumulada entre ambos. En Tipo de cambio del dólar ve la cotización del dólar en pesos y del peso en dólares al cierre del día, con su fecha de publicación y su fuente, y puede elegir otro día del último mes. Los datos los provee el API de indicadores. |
| Actores primarios | Usuario |
| Actores secundarios | API de indicadores |
| Evento disparador | El Usuario abre "Calculadora de inflación" o "Tipo de cambio del dólar" en la sección Herramientas del menú. |
| Precondición | El Usuario inició sesión en la aplicación web; no se requiere ningún rol en un espacio de trabajo. |
| Poscondición | El Usuario ve el resultado de la consulta; no se modifica ningún dato. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las mismas consultas están disponibles por el asistente de Telegram, en CU-003-002. |
| Reglas de negocio | El monto a ajustar no puede ser negativo; la inflación acumulada es el producto de las variaciones mensuales de cada mes posterior al de origen hasta el de destino; si el mes de destino es anterior al de origen, el monto se lleva hacia atrás (deflacta); se necesita la inflación publicada de todos los meses entre el de origen y el de destino, inclusive; el monto ajustado y el porcentaje se redondean a dos decimales; la cotización es la última publicada hasta el fin del día pedido, en la zona horaria del espacio de trabajo activo; las cotizaciones USD→ARS y ARS→USD son independientes (precios de compra y de venta) y una no es la inversa de la otra; solo hay cotizaciones de aproximadamente el último mes; no se consultan fechas futuras. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre "Calculadora de inflación" en la sección Herramientas. |
| 2 | Sistema | Muestra el formulario con los campos "Monto (ARS)", "Mes de origen" y "Mes de destino", con los meses propuestos para cubrir los últimos doce meses publicados. |
| 3 | Usuario | Ingresa el monto, elige los meses de origen y de destino y presiona "Calcular". |
| 4 | Sistema | Valida que el monto sea mayor o igual a cero. |
| 5 | Sistema | Solicita la inflación mensual de los meses del período al API de indicadores. |
| 6 | API de indicadores | Devuelve la inflación mensual de esos meses. |
| 7 | Sistema | Calcula y muestra el resultado: una oración que indica a cuánto equivale el monto del mes de origen en el mes de destino, el "Monto ajustado" y la "Inflación acumulada". |
| 8 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El Usuario abre "Tipo de cambio del dólar"*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Solicita al API de indicadores las cotizaciones ARS/USD del último mes. |
| 1.a.2 | API de indicadores | Devuelve las cotizaciones. |
| 1.a.3 | Sistema | Muestra las cotizaciones vigentes al cierre del día de hoy en dos tarjetas, "USD → ARS" y "ARS → USD", cada una con su valor, su fecha y hora de publicación y su fuente. |
| 1.a.4 | Usuario | Elige otra fecha en el campo "Fecha". |
| 1.a.5 | Sistema | Muestra las cotizaciones vigentes al cierre de esa fecha y el botón "Volver a hoy". |
| 1.a.6 | — | Fin del caso de uso. |

*1.b · No hay cotización para la fecha elegida en ningún sentido (fecha anterior al último mes o API de indicadores no disponible)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Sistema | Muestra un mensaje que indica que no hay tipo de cambio disponible para esa fecha. |
| 1.b.2 | — | Vuelve al paso 1.a.4. |

*1.c · Hay cotización en un solo sentido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Sistema | Muestra la cotización disponible y, en la otra tarjeta, "No hay un tipo de cambio disponible en esta dirección.". |
| 1.c.2 | — | Vuelve al paso 1.a.4. |

*1.d · La fecha elegida es futura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.d.1 | Sistema | No permite elegir días futuros en el selector de fecha y, si recibe una, la rechaza indicando que la fecha es futura. |
| 1.d.2 | — | Vuelve al paso 1.a.4. |

*3.a · El mes de destino es anterior al mes de origen*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Calcula el monto equivalente en el mes anterior, con una inflación acumulada negativa. |
| 3.a.2 | — | Vuelve al paso 7. |

*4.a · El monto está vacío, no es un número o es negativo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Muestra junto al campo el mensaje "Ingresa un monto mayor o igual a cero." y no hace el cálculo. |
| 4.a.2 | — | Vuelve al paso 3. |

*6.a · Falta la inflación publicada de algún mes del período o el API de indicadores no está disponible*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Muestra un mensaje que indica para qué meses no hay datos de inflación y no hace el cálculo. |
| 6.a.2 | — | Vuelve al paso 3. |

**Prototipo de la interfaz de usuario**

![CU-006-001 · Calculadora de inflación](../../imagenes/prototipo/cu-006-001-pantalla.png)

![CU-006-001 · Calculadora de inflación sin datos para el mes elegido](../../imagenes/prototipo/cu-006-001-error.png)

![CU-006-001 · Tipo de cambio del dólar](../../imagenes/prototipo/cu-006-001-tipo-cambio.png)

Calculadora de inflación:

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Monto (ARS) | Número decimal | Sí | Mayor o igual a cero |
| Mes de origen | Mes (año y mes) | Sí | Con inflación publicada; por defecto, hace trece meses |
| Mes de destino | Mes (año y mes) | Sí | Con inflación publicada, al igual que los meses intermedios; puede ser anterior al de origen; por defecto, el mes anterior |

Tipo de cambio del dólar:

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Fecha | Fecha | No | No puede ser futura; por defecto, hoy; solo hay datos de aproximadamente el último mes |

La calculadora propone por defecto los últimos doce meses con datos publicados y valida el monto antes de consultar; mientras calcula, el botón muestra un indicador de carga. La página del tipo de cambio muestra la cotización del día sin que el Usuario tenga que pedirla, deshabilita los días futuros en el selector y ofrece "Volver a hoy".
