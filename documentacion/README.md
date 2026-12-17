# Documentación del proyecto

Esta carpeta contiene todo lo necesario para escribir el documento de la consigna propia (`fuentes/consigna-propia.md`). Esa consigna toma como base la de la cátedra (`fuentes/consigna.md`) y reestructura el capítulo 10 con los criterios del checklist de la cátedra (`fuentes/checklist.html`). Hay una carpeta por cada punto mayor y un archivo por cada punto menor.

## Cómo está organizado cada archivo

Cada `.md` de un punto tiene:

1. **Frontmatter** con `punto`, `titulo`, `capitulo`, `estado` y `origen_respuesta`.
2. **Consigna:** el texto literal de la consigna para ese punto. En el capítulo 10 incluye los **criterios de control** del checklist, como casillas para marcar cuando haya evidencia.
3. **Qué se espera:** explicación de lo que hay que responder.
4. **Ideas y material disponible:** lo que ya existe en las fuentes y en otros puntos que sirve para este.
5. **Ejemplos:** formatos o ejemplos ilustrativos (no son contenido del proyecto).
6. **Preguntas abiertas y observaciones:** dudas a resolver, inconsistencias y erratas detectadas.
7. **Respuesta:** el texto que va al documento final. **Solo esta sección se compila al LaTeX.**

Los archivos que empiezan con `_` (guías de capítulo, formato, plantillas, relevamiento del código) son de referencia y **no** se compilan.

### Estados

- `pendiente`: sin respuesta todavía.
- `borrador`: tiene texto (en general migrado del Parcial, `fuentes/Progreso de trabajo actual.pdf`, con las correcciones confirmadas), pero falta revisarlo.
- `automatico`: lo genera LaTeX (por ejemplo, el índice o la bibliografía).
- `omitido`: no se compila aunque tenga contenido.
- Cuando un punto esté revisado, cambiar a `listo`.

### Imágenes

Todas las imágenes del documento final van en `imagenes/`. Se referencian desde la sección Respuesta con `![descripción](../imagenes/archivo.png)`.

## Compilar

`herramientas/compilar.sh` genera `latex/build/main.pdf` con las secciones Respuesta. Detalle en `herramientas/README.md`.

## Citas

Toda información de terceros se cita en APA: las fuentes se cargan en [[_Referencias]] y se citan en las secciones Respuesta con `[@clave]`. La verificación de cada dato está en [[_Investigación de contexto]].

## Decisiones confirmadas

Estas decisiones resolvieron las inconsistencias entre el Parcial y `fuentes/Idea de proyecto.md`. Ya están aplicadas en los `.md`:

| Tema | Decisión |
| --- | --- |
| Plataforma | Aplicación web, instalable en móviles como PWA |
| Canales del chatbot | Telegram para todos (también en la presentación universitaria); en el plan gratuito, **hasta 15 mensajes por día, de texto y audio, solo para cargar gastos y consultar el saldo** (26/10/2026). WhatsApp desde el lanzamiento, **solo en el plan premium y en la prueba**, porque Meta cobra cada mensaje de servicio desde el 01/10/2026 (≈USD 0,026 en Argentina) |
| Rango etario | 18 a 35 años |
| Tipo de cambio | Se descarta el arbitraje entre cotizaciones; solo seguimiento del dólar estadounidense e inflación |
| Alertas | Gasto recurrente que sube por encima de la inflación; gastos estimados + deuda + ajuste por inflación que se acercan al límite del presupuesto o lo superan |
| Inversiones | Seguimiento simple, con ajustes periódicos de ganancias y pérdidas |
| Equipo | Unipersonal; se consultó a profesionales del área de contabilidad |
| Identificación | Proyecto **Quickexpense** · Legajo B00067498-T1 · Sede Regional Rosario |
| Desarrollo | Ya existe código y una base funcional de la aplicación, en pruebas por el autor. Producción en servidor dedicado propio. IA por tool calling. Detalle en [[_Relevamiento del código]] |
| Funciones de IA | Se descartan el presupuesto dinámico y la predicción de flujos de caja. Se mantienen la categorización automática y las recomendaciones personalizadas (ver idea) |
| Espacios de trabajo | Multiusuario (implementado en el código) |
| Diferencial | Inflación como variable de planificación (alertas de recurrentes vs. IPC, presupuesto con inflación estimada, deuda y cuotas). Estrategia de Porter: enfoque con diferenciación |
| Etapas | Alpha (<20 usuarios, fines de 2026) → feedback → Beta (20–50, feb. 2027) → feedback y pulido → lanzamiento (junio 2027) |
| Funciones por etapa | Alpha (MVP para el TFI): base actual (incluye cuentas de pasivo para otras deudas) + fotos de tickets, categorización automática, invitación por email, inflación, dólar, reportes, recurrentes, alerta de recurrentes por encima de la inflación, conciliación, PWA (desde el 15/12/2026). Beta: tarjetas y cuotas, metas de ahorro. Lanzamiento: WhatsApp, presupuesto asistido por IA, préstamos, inversiones, plan pago (carga masiva quitada el 15/12/2026: la cubre la conciliación). Después: alerta de presupuesto y recomendaciones (ver 5.2; recorte del 13/11/2026) |
| Entrega 4 (06/10/2026) | Fecha en la carátula; título del documento "Proyecto Final de Ingeniería en Sistemas Informáticos" (creado el 14/04/2026); ficha de seguimiento omitida (`estado: omitido`); Anexo A con la encuesta (11.2); FODA como matriz; Gantt en 5.2; "alto estrés financiero" como opinión del autor; canal WhatsApp confirmado para el lanzamiento |
| Inversión | 100% capital propio, principalmente tiempo; ≈USD 30/mes de servidor + USD 20/mes de plan de IA (Claude Pro) |
| Cobertura | Rosario |
| Competencia e inflación | Confirmado: Gasti y Piggy no tienen funciones basadas en la inflación |
| Metas | Primer año = jun. 2027 – may. 2028. 150 registrados (mínimo 100), 30% activos mensuales y 5% con plan pago (validadas por el autor) |
| Antecedentes | El autor trabaja en tecnología para un ALyC y una billetera virtual (herramientas de mercado y cotización) |
| Alianzas | Ninguna prevista |
| Segmentos 18-35 | Jóvenes con sus primeros ingresos + profesionales ya establecidos con una estructura financiera más desarrollada |
| Precio y planes (25 y 26/10/2026; precio y tope del 16/12/2026) | Premium USD 9,99/mes cobrado en pesos, con hasta 60 respuestas por WhatsApp por mes (Telegram sin tope); anual = 10 meses; Alpha y Beta: 30% de descuento por 1 año. **Prueba obligatoria** de 1 mes del premium, sin tarjeta, para todo usuario nuevo. **Gratuito:** todo salvo el asistente completo, WhatsApp y ser dueño de espacios de trabajo más allá de uno personal; incluye categorización automática, conciliación sin chat con Jev y asistente acotado en Telegram (15 mensajes por día). **Premium:** asistente completo + WhatsApp + espacios propios y compartidos (un solo miembro gratuito con escritura por espacio compartido). Al terminar la prueba sin suscribirse, el usuario elige el espacio en el que conserva la escritura (si es compartido, los demás miembros pierden el acceso) |
| Cobro | Solo Mercado Pago (Stripe no opera con cuentas argentinas) |
| Forma legal | Persona humana monotributista durante todo el horizonte |
| Plan financiero | 5 años (jun. 2027 – may. 2032) en USD, desde el 16/12/2026 (antes 3 años); +150 registrados por año; conversión 5% fija; mitad de los suscriptores del año 1 con descuento Alpha/Beta; nadie toma el plan anual; contador USD 45/mes solo los dos primeros meses de operación; amortización en 5 años; tiempo del fundador imputado (10 h/semana en la etapa preoperativa y 4,5 h/semana en la operación × USD 11,50, de Sysarmy 2026.1 ajustado por IPC); contador a costo de mercado; marketing USD 0 (solo redes orgánicas); servidor alquilado. Resultado: VAN negativo (USD −12.447; −2.703 sin el tiempo del fundador), presentado y explicado (ver 8.9 y 8.11) |
| Decisiones del 16/12/2026 | El plan de contingencia anterior (USD 9,99 y tope de 60 respuestas por WhatsApp) pasa al caso base; IA de desarrollo = plan de USD 20 (Claude Pro); contador solo dos meses; nuevo plan de contingencia: cobro a 35 días, tope gratuito de 7 mensajes por día, prueba sin WhatsApp y conciliación con Haiku; horizonte de 5 años con VAN con y sin el tiempo del fundador, con los supuestos de los años 2 y 3 extendidos, amortización en 5 años y sin recategorizar el monotributo; resumen ejecutivo de una carilla |
| IA | Haiku 5.5 + TypeSafe Jev para lo simple (el asistente gratuito usa Haiku 5.5); Sonnet 5.5 para conciliaciones y operaciones complejas; Whisper para audios. No se ejecutan modelos en el servidor propio |
| Organización | Unipersonal, sin incorporar personal en el horizonte ni propuesta asociativa; Kanban + ciclos de feedback |
| Salida | 1) venta tal como está; 2) pivot a B2B; 3) código abierto y cierre ordenado |
| Datos externos | Inflación: INDEC. Dólar: DolarHoy |
| Infraestructura | Toda la cadena (app, PostgreSQL, Keycloak, almacenamiento S3 con RustFS) corre en el servidor dedicado alquilado |
| Mercado Pago | Tarifa Santa Fe: 6,42% + IVA al instante (1,52% a 35 días) |
| Casos de uso core (14/12/2026) | En orden: 1) CU-003-001 gestionar datos por el chatbot; 2) CU-007-002 reporte de gastos con inflación (+ CU-007-003 envío mensual); 3) CU-005-001/002/003 gastos recurrentes; 4) CU-009-001 conciliación de cuentas, manual como base (+ CU-009-002 con resumen). La presentación tiene dos etapas: la primera se enfoca en los core 1 y 2, la segunda en los cuatro. CU-002-001 dejó de ser core y CU-008-001 (alerta por inflación) se eliminó: el aviso lo da el reenvío del reporte mensual (ver 10.5.2). Para la primera etapa todo el capítulo 10 tiene que estar completo. Las fechas de las etapas no se conocen todavía |
| Requerimientos funcionales (14/12/2026) | 21 RF (10.4.2) que cubren los 32 casos de uso; solo lo que tiene caso de uso (el resto va como fuera de alcance en 10.4.5); criterios de aceptación dentro de cada ficha (10.4.4 remite); en los RF se dice "aplicación de mensajería" y Telegram se nombra solo en los casos de uso. **15/12/2026:** el tope del plan gratuito entra como regla de CU-003-001/002 y criterio de RF-05/06 (no implementado; el plan es un dato del usuario); los criterios de los RNF van en la ficha de cada RNF. **Vocabulario (15/12/2026):** movimiento (asiento) y línea (imputación) en todo el documento y en los textos en español del frontend ("Asiento rápido" → "Carga rápida"); un movimiento paga como máximo una ocurrencia (restricción del código). **Alcance (15/12/2026):** la categorización automática no es función aparte: es parte de CU-003-001 (RF-05, CA-05.8) y CU-009-002; actores primarios Usuario y Tiempo, secundarios los sistemas externos de 10.5.1 |
| Entrega TFI (26/10/2026) | Fecha 27/10/2026; materia "Trabajo Final de Ingeniería" en la carátula |
| Decisiones del 26/10/2026 | Plan de contingencia (8.11) validado; precio en pesos actualizado mensualmente con el BNA; facturación manual al principio y automatizada después; dólar de DolarHoy leído con un *crawler*; cadena de valor con el modelo de Porter; habrá landing separada de la app; asesoramiento legal sin monto; no se compra hardware; honorario contable validado; ingreso del segmento entre $800.000 y $2.000.000 (mensual, a confirmar); el fundador es monotributista (no en relación de dependencia) |

Además, se corrigieron las erratas del Parcial en 1.4, 1.5, 1.11 y 2.2.4.

## Foco actual: puntos 1 a 9 (parte de negocio)

Del 1 al 9.4 todos los puntos tienen borrador. Los capítulos 6.3 a 9 se redactaron el 25/10/2026 con las decisiones de la tabla anterior; las dudas que quedaron están en la sección "Preguntas abiertas" de cada punto. El modelo financiero está en `herramientas/modelo_financiero.py`. Material de soporte: [[_Investigación de contexto]] y [[_Resultados de la encuesta]] (31 respuestas, 19 a 27 años).

Pendientes para cerrar este bloque:
- **Capturas o bocetos** para 6.6.2 (lista en ese punto, incluida la landing).
- **Registro del consumo por usuario** (9.3 y 8.11): definir en qué etapa se implementa (5.2).
- **Monotributo (8.5):** el fundador ya es monotributista; definir si el plan toma la cuota completa (proyecto independiente) o solo la diferencia de categoría.
- Confirmar que el ingreso de 4.4 es mensual y la frase sobre el fundador en 7.2.
- Revisar y pasar los puntos a `listo`.

Datos económicos actualizados el 26/10/2026 (IPC de septiembre y EMAE de agosto). El próximo IPC sale el 12/11/2026.

## Otros pendientes

- **Resumen ejecutivo:** versión final redactada el 26/10/2026 con los capítulos 1 a 9.
- **Diagrama PERT (registrado el 14/12/2026):** hay que agregarlo. No lo piden `consigna.md`, `consigna-propia.md` ni `checklist.html`. Falta definir si es del plan de negocios (junto al Gantt de 5.2) o del desarrollo del TFI, y dónde va.
- **A verificar con un profesional:** si corresponde el DReI de Rosario (8.6); AAIP, transferencia internacional de datos, términos y privacidad, clase de marca y registro en la DNDA (9.4); términos de uso de DolarHoy para el *crawler* (9.1).

## Estado por punto

### 00 - Preliminares

| Punto | Estado |
| --- | --- |
| [[00 - Preliminares/Carátula\|Carátula]] | borrador |
| [[00 - Preliminares/Ficha de seguimiento y revisión\|Ficha de seguimiento y revisión]] | pendiente |
| Descartado (no se compila): [[00 - Preliminares/_descartados/Descripción del documento\|Descripción del documento]], no va en la entrega (16/12/2026) | omitido |
| [[00 - Preliminares/A. Resumen Ejecutivo\|A. Resumen Ejecutivo]] | borrador |

### 01 - Descripción General

| Punto | Estado |
| --- | --- |
| [[01 - Descripción General/1.1 Descripción básica del negocio\|1.1 Descripción básica del negocio]] | borrador |
| [[01 - Descripción General/1.2 Situación actual del negocio\|1.2 Situación actual del negocio]] | borrador |
| [[01 - Descripción General/1.3 Qué hace único al negocio\|1.3 Qué hace único al negocio]] | borrador |
| [[01 - Descripción General/1.4 Factores principales de éxito\|1.4 Factores principales de éxito]] | borrador |
| [[01 - Descripción General/1.5 Misión, visión y propósito estratégico\|1.5 Misión, visión y propósito estratégico]] | borrador |
| [[01 - Descripción General/1.6 Identificación de la oportunidad de negocio\|1.6 Identificación de la oportunidad de negocio]] | borrador |
| [[01 - Descripción General/1.7 Capacidades centrales\|1.7 Capacidades centrales]] | borrador |
| [[01 - Descripción General/1.8 Propuesta de valor para el cliente\|1.8 Propuesta de valor para el cliente]] | borrador |
| [[01 - Descripción General/1.9 Valores nucleares de la organización\|1.9 Valores nucleares de la organización]] | borrador |
| [[01 - Descripción General/1.10 Enfoque e iniciativas estratégicas\|1.10 Enfoque e iniciativas estratégicas]] | borrador |
| [[01 - Descripción General/1.11 Áreas claves de resultados\|1.11 Áreas claves de resultados]] | borrador |
| [[01 - Descripción General/1.12 Ingreso al sector - estrategias de inserción\|1.12 Ingreso al sector - estrategias de inserción]] | borrador |

### 02 - Análisis estratégico

| Punto | Estado |
| --- | --- |
| [[02 - Análisis estratégico/2.1.1 Descripción del escenario local\|2.1.1 Descripción del escenario local]] | borrador |
| [[02 - Análisis estratégico/2.1.2 Factores económicos\|2.1.2 Factores económicos]] | borrador |
| [[02 - Análisis estratégico/2.1.3 Factores políticos\|2.1.3 Factores políticos]] | borrador |
| [[02 - Análisis estratégico/2.1.4 Factores tecnológicos\|2.1.4 Factores tecnológicos]] | borrador |
| [[02 - Análisis estratégico/2.1.5 Escenario-meta\|2.1.5 Escenario-meta]] | borrador |
| [[02 - Análisis estratégico/2.1.6 Análisis sectorial - oportunidades y amenazas\|2.1.6 Análisis sectorial - oportunidades y amenazas]] | borrador |
| [[02 - Análisis estratégico/2.2.1 Principales competidores directos\|2.2.1 Principales competidores directos]] | borrador |
| [[02 - Análisis estratégico/2.2.2 Análisis de cadena de valor\|2.2.2 Análisis de cadena de valor]] | borrador |
| [[02 - Análisis estratégico/2.2.3 Factores Críticos de Éxito (FCE)\|2.2.3 Factores Críticos de Éxito (FCE)]] | borrador |
| [[02 - Análisis estratégico/2.2.4 Fortalezas y debilidades del negocio\|2.2.4 Fortalezas y debilidades del negocio]] | borrador |

### 03 - Análisis FODA

| Punto | Estado |
| --- | --- |
| [[03 - Análisis FODA/3.1 Cuadro FODA\|3.1 Cuadro FODA]] | borrador |
| [[03 - Análisis FODA/3.2 Análisis FODA\|3.2 Análisis FODA]] | borrador |
| [[03 - Análisis FODA/3.3 Conclusión - atractivo de la industria y fortalezas del negocio\|3.3 Conclusión - atractivo de la industria y fortalezas del negocio]] | borrador |

### 04 - Segmentación

| Punto | Estado |
| --- | --- |
| [[04 - Segmentación/4.1 Segmentación de consumidores y-o negocios\|4.1 Segmentación de consumidores y-o negocios]] | borrador |
| [[04 - Segmentación/4.2 Identificación de grupos diferenciados de consumidores\|4.2 Identificación de grupos diferenciados de consumidores]] | borrador |
| [[04 - Segmentación/4.3 Potenciales usuarios y compradores\|4.3 Potenciales usuarios y compradores]] | borrador |
| [[04 - Segmentación/4.4 Pautas de comportamiento esperado de cada segmento\|4.4 Pautas de comportamiento esperado de cada segmento]] | borrador |

### 05 - Plan de Acción

| Punto | Estado |
| --- | --- |
| [[05 - Plan de Acción/5.1 Programas generales de acción\|5.1 Programas generales de acción]] | borrador |
| [[05 - Plan de Acción/5.2 Programas específicos de acción\|5.2 Programas específicos de acción]] | borrador |

### 06 - Plan de Marketing

| Punto | Estado |
| --- | --- |
| [[06 - Plan de Marketing/6.1 Objetivos\|6.1 Objetivos]] | borrador |
| [[06 - Plan de Marketing/6.2 Resultados esperados en cobertura y participación\|6.2 Resultados esperados en cobertura y participación]] | borrador |
| [[06 - Plan de Marketing/6.3 Metas de posicionamiento\|6.3 Metas de posicionamiento]] | borrador |
| [[06 - Plan de Marketing/6.4.1 Descripción del producto o servicio\|6.4.1 Descripción del producto o servicio]] | borrador |
| [[06 - Plan de Marketing/6.4.2 Durabilidad o estacionalidad\|6.4.2 Durabilidad o estacionalidad]] | borrador |
| [[06 - Plan de Marketing/6.4.3 Características que influyen en la decisión de compra\|6.4.3 Características que influyen en la decisión de compra]] | borrador |
| [[06 - Plan de Marketing/6.4.4 Estudios que respalden las hipótesis\|6.4.4 Estudios que respalden las hipótesis]] | borrador |
| [[06 - Plan de Marketing/6.5.1 Condicionantes del precio\|6.5.1 Condicionantes del precio]] | borrador |
| [[06 - Plan de Marketing/6.5.2 Estrategia de precio\|6.5.2 Estrategia de precio]] | borrador |
| [[06 - Plan de Marketing/6.6.1 Planificación estratégica de las acciones de comunicación\|6.6.1 Planificación estratégica de las acciones de comunicación]] | borrador |
| [[06 - Plan de Marketing/6.6.2 Diseño del sitio web (7C y pantallas)\|6.6.2 Diseño del sitio web (7C y pantallas)]] | borrador |
| [[06 - Plan de Marketing/6.7.1 Factores condicionantes de la distribución\|6.7.1 Factores condicionantes de la distribución]] | borrador |
| [[06 - Plan de Marketing/6.7.2 Estrategia de distribución\|6.7.2 Estrategia de distribución]] | borrador |
| [[06 - Plan de Marketing/6.7.3 Canales (tipo y nivel)\|6.7.3 Canales (tipo y nivel)]] | borrador |
| [[06 - Plan de Marketing/6.7.4 Localización de puntos de venta propios\|6.7.4 Localización de puntos de venta propios]] | borrador |
| [[06 - Plan de Marketing/6.7.5 Opciones de asociación\|6.7.5 Opciones de asociación]] | borrador |
| [[06 - Plan de Marketing/6.7.6 Gestión del JIT (just in time)\|6.7.6 Gestión del JIT (just in time)]] | borrador |

### 07 - Operaciones

| Punto | Estado |
| --- | --- |
| [[07 - Operaciones/7.1 Organización de la empresa\|7.1 Organización de la empresa]] | borrador |
| [[07 - Operaciones/7.2 Grupo fundador, directorio y accionistas\|7.2 Grupo fundador, directorio y accionistas]] | borrador |
| [[07 - Operaciones/7.3 Staff gerencial y perfil de ejecutivos clave\|7.3 Staff gerencial y perfil de ejecutivos clave]] | borrador |
| [[07 - Operaciones/7.4 Estructura prevista al lanzamiento y evolución\|7.4 Estructura prevista al lanzamiento y evolución]] | borrador |
| [[07 - Operaciones/7.5 Filosofía y sistema de trabajo\|7.5 Filosofía y sistema de trabajo]] | borrador |
| [[07 - Operaciones/7.6 Requerimientos de RRHH\|7.6 Requerimientos de RRHH]] | borrador |

### 08 - Plan Financiero-Económico

| Punto | Estado |
| --- | --- |
| [[08 - Plan Financiero-Económico/8.1 Modelo de ingresos\|8.1 Modelo de ingresos]] | borrador |
| [[08 - Plan Financiero-Económico/8.2 Modelo de egresos\|8.2 Modelo de egresos]] | borrador |
| [[08 - Plan Financiero-Económico/8.3 Modelo de inversión\|8.3 Modelo de inversión]] | borrador |
| [[08 - Plan Financiero-Económico/8.4 Amortizaciones y depreciaciones\|8.4 Amortizaciones y depreciaciones]] | borrador |
| [[08 - Plan Financiero-Económico/8.5 Impuesto a las ganancias\|8.5 Impuesto a las ganancias]] | borrador |
| [[08 - Plan Financiero-Económico/8.6 Impuesto a los ingresos brutos\|8.6 Impuesto a los ingresos brutos]] | borrador |
| [[08 - Plan Financiero-Económico/8.7 Remuneraciones y cargas sociales\|8.7 Remuneraciones y cargas sociales]] | borrador |
| [[08 - Plan Financiero-Económico/8.8 Presupuesto financiero\|8.8 Presupuesto financiero]] | borrador |
| [[08 - Plan Financiero-Económico/8.9 Evaluación de la inversión\|8.9 Evaluación de la inversión]] | borrador |
| [[08 - Plan Financiero-Económico/8.10 Escenarios de riesgo\|8.10 Escenarios de riesgo]] | borrador |
| [[08 - Plan Financiero-Económico/8.11 Plan de contingencia\|8.11 Plan de contingencia]] | borrador |
| [[08 - Plan Financiero-Económico/8.12 Plan de salida\|8.12 Plan de salida]] | borrador |

### 09 - Factibilidades

| Punto | Estado |
| --- | --- |
| [[09 - Factibilidades/9.1 Técnica\|9.1 Técnica]] | borrador |
| [[09 - Factibilidades/9.2 Comercial\|9.2 Comercial]] | borrador |
| [[09 - Factibilidades/9.3 Administrativa\|9.3 Administrativa]] | borrador |
| [[09 - Factibilidades/9.4 Legal\|9.4 Legal]] | borrador |

### 10 - Solución Tecnológica

| Punto | Estado |
| --- | --- |
| [[10 - Solución Tecnológica/10.1 Carátula\|10.1 Carátula]] | pendiente |
| [[10 - Solución Tecnológica/10.2 Índice\|10.2 Índice]] | automatico |
| [[10 - Solución Tecnológica/10.3 Historial de revisión\|10.3 Historial de revisión]] | omitido |
| [[10 - Solución Tecnológica/10.4.1 Propuesta de valor del proyecto para la empresa\|10.4.1 Propuesta de valor del proyecto para la empresa]] | pendiente |
| [[10 - Solución Tecnológica/10.4.2 Requerimientos funcionales\|10.4.2 Requerimientos funcionales]] | pendiente |
| [[10 - Solución Tecnológica/10.4.3 Requerimientos no funcionales\|10.4.3 Requerimientos no funcionales]] | pendiente |
| [[10 - Solución Tecnológica/10.4.4 Criterios de aceptación\|10.4.4 Criterios de aceptación]] | pendiente |
| [[10 - Solución Tecnológica/10.4.5 Alcance del desarrollo y actores\|10.4.5 Alcance del desarrollo y actores]] | pendiente |
| [[10 - Solución Tecnológica/10.4.6 Definiciones, acrónimos y abreviaciones\|10.4.6 Definiciones, acrónimos y abreviaciones]] | pendiente |
| [[10 - Solución Tecnológica/10.5.1 Diagrama general de casos de uso\|10.5.1 Diagrama general de casos de uso]] | borrador |
| [[10 - Solución Tecnológica/10.5.2 Especificaciones de casos de uso\|10.5.2 Especificaciones de casos de uso]] | pendiente |
| [[10 - Solución Tecnológica/10.5.3 Modelo de dominio\|10.5.3 Modelo de dominio]] | borrador |
| [[10 - Solución Tecnológica/10.5.4 Prototipo de la interfaz de usuario\|10.5.4 Prototipo de la interfaz de usuario]] | pendiente |
| [[10 - Solución Tecnológica/10.5.5 Revisión de requerimientos (hito RRR)\|10.5.5 Revisión de requerimientos (hito RRR)]] | omitido |
| [[10 - Solución Tecnológica/10.6.1 Diagramas de robustez\|10.6.1 Diagramas de robustez]] | borrador |
| [[10 - Solución Tecnológica/10.6.2 Arquitectura\|10.6.2 Arquitectura]] | borrador |
| [[10 - Solución Tecnológica/10.6.2.1 Diagrama de componentes\|10.6.2.1 Diagrama de componentes]] | borrador |
| [[10 - Solución Tecnológica/10.6.2.2 Diagrama de despliegue\|10.6.2.2 Diagrama de despliegue]] | borrador |
| [[10 - Solución Tecnológica/10.6.2.3 Decisiones de arquitectura\|10.6.2.3 Decisiones de arquitectura]] | pendiente |
| [[10 - Solución Tecnológica/10.6.3 Revisión del diseño preliminar (hito PDR)\|10.6.3 Revisión del diseño preliminar (hito PDR)]] | omitido |
| [[10 - Solución Tecnológica/10.7.1 Diagramas de secuencia\|10.7.1 Diagramas de secuencia]] | borrador |
| [[10 - Solución Tecnológica/10.7.2 Diagrama de clases\|10.7.2 Diagrama de clases]] | borrador |
| [[10 - Solución Tecnológica/10.7.3 Patrones de diseño\|10.7.3 Patrones de diseño]] | pendiente |
| [[10 - Solución Tecnológica/10.7.4 Revisión del diseño crítico (hito CDR)\|10.7.4 Revisión del diseño crítico (hito CDR)]] | omitido |
| [[10 - Solución Tecnológica/10.8.1 Especificación de casos de prueba y testing estructural\|10.8.1 Especificación de casos de prueba y testing estructural]] | borrador |
| [[10 - Solución Tecnológica/10.8.2 Matriz de trazabilidad\|10.8.2 Matriz de trazabilidad]] | borrador |
| Descartados (no se compilan): `_descartados/` conserva puntos de la consigna original; las vistas actualizadas de paquetes y datos se incorporan en 10.6.2 y 10.6.2.1 | omitido |

### 11 - Anexos

| Punto | Estado |
| --- | --- |
| [[11 - Anexos/11.1 Normas de calidad\|11.1 Normas de calidad]] | pendiente |
| [[11 - Anexos/11.2 Anexos específicos del proyecto\|11.2 Anexos específicos del proyecto]] | pendiente |
| [[11 - Anexos/11.3 Bibliografía consultada\|11.3 Bibliografía consultada]] | pendiente |
