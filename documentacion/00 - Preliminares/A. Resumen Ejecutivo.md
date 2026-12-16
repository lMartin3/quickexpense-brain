---
punto: "A."
titulo: "Resumen Ejecutivo"
capitulo: "Preliminares"
estado: borrador
origen_respuesta: "fuentes/Progreso de trabajo actual.pdf"
---

# A. Resumen Ejecutivo

> [!quote] Consigna
> En él que se deberá resumir en no más de tres páginas los aspectos claves del Plan de Negocios. Está será, en el mejor de los casos la única parte de su trabajo que leerán los destinatarios cuando reciban el mismo. Si es lo suficientemente atractiva y consistente, pueden "tentarse" como para leer el resto. Recuerde que el sentido de este es facilitar la comprensión a partir de un texto muy breve de las características generales y condiciones del negocio que se desea impulsar. Cosas que no deben faltar: Concepto de negocio, visión, enfoque estratégico, mercado, ventajas competitivas, recursos claves, fundamentos operacionales, modelo de ingresos, punto de equilibrio, rentabilidad, propuesta asociativa, requerimientos para el proyecto. El resumen ejecutivo se desarrollará en la asignatura Trabajo Final.

## Qué se espera

Un resumen de todo el Plan de Negocios. La consigna permite hasta 3 páginas, pero el autor decidió (16/12/2026) que sea **texto continuo, sin títulos por ítem, en una sola carilla**. La consigna aclara que se desarrolla en **Trabajo Final (TFI)**, así que la versión final conviene escribirla al final, cuando estén los capítulos 5 a 8.

Checklist de lo que no puede faltar:

- [x] Concepto de negocio
- [x] Visión (no se menciona explícitamente)
- [x] Enfoque estratégico (nicho, Kotler/Porter)
- [x] Mercado (segmento, tamaño)
- [x] Ventajas competitivas
- [x] Recursos claves
- [x] Fundamentos operacionales
- [x] Modelo de ingresos (material listo en 6.5.2 y 8.1)
- [x] Punto de equilibrio (material listo en 8.9 y 8.11)
- [x] Rentabilidad (material listo en 8.9)
- [x] Propuesta asociativa (ninguna, ver Preguntas abiertas)
- [x] Requerimientos para el proyecto (material listo en 8.3)

## Ideas y material disponible

- Visión: [[1.5 Misión, visión y propósito estratégico]]
- Enfoque estratégico: [[1.12 Ingreso al sector - estrategias de inserción]]
- Mercado: capítulo 4
- Números: capítulo 8

## Ejemplos

- (sin aportes por ahora)

## Preguntas abiertas y observaciones

- **Decisiones para la versión final (26/10/2026):**
  - Se entrega en **TFI**.
  - **Propuesta asociativa:** ninguna; proyecto unipersonal con 100% de capital propio.
  - **Números a destacar:** VAN del escenario base con el tiempo imputado (USD −21.224) junto con el aporte de caja del fundador (≈USD 8.900 en tres años y ocho meses, unos USD 200 por mes) como titular; el margen por suscriptor (USD −2,40) como diagnóstico; y el equilibrio con el plan de contingencia (58 suscriptores, unos 1.160 registrados) como salida.
  - **Requerimientos del proyecto:** USD 4.541 de inversión inicial (8.3), de los que USD 3.467 son tiempo del fundador (10 h por semana a USD 10 por hora, ≈1.907 horas en todo el horizonte), más el déficit de caja de los años 1 a 3 (8.9).
  - **Supuestos confirmados:** mitad de los suscriptores del año 1 con descuento Alpha/Beta, nadie elige el plan anual, contador USD 45/mes, amortización en 3 años, reparto de funciones por plan (6.4.1) y prueba obligatoria sin tarjeta.
  - **Validados también:** parámetros de los escenarios (8.10) y meta de 6.3.
  - **Validado también (26/10/2026):** las medidas y los indicadores del plan de contingencia (8.11).
- **Versión final redactada el 26/10/2026** para la entrega de TFI del 27/10/2026, con todos los puntos del checklist. Si cambia algún número del capítulo 8, actualizar el párrafo de rentabilidad.
- Se sumaron al concepto los gastos recurrentes, las metas de ahorro, el presupuesto y la carga masiva de movimientos de `Idea de proyecto.md`.

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. -->

Quickexpense es una aplicación web B2C de administración de finanzas personales, instalable en el celular como aplicación web progresiva y comercializada como software como servicio con un modelo freemium. Su propuesta es reducir al mínimo el esfuerzo de registrar los movimientos: el usuario carga gastos y hace consultas en lenguaje natural, con textos, audios, fotos de tickets o documentos PDF, a través de un asistente conversacional en Telegram y, en el plan premium, en WhatsApp; la inteligencia artificial los interpreta, los categoriza y genera recomendaciones. El registro por mensajería ya existe en otras aplicaciones locales, por lo que el diferencial está en otro lugar: Quickexpense incorpora la inflación como variable central de la planificación. Alerta cuando un gasto recurrente aumenta por encima del índice de precios, muestra cómo varía el valor de las tenencias según la inflación y el tipo de cambio, y está previsto que advierta cuando los gastos estimados del mes se acerquen al límite del presupuesto. Ninguno de los competidores locales directos relevados ofrece funciones de este tipo.

La misión es simplificar la gestión del patrimonio en Argentina mediante la automatización con inteligencia artificial, y la visión, convertirse en la herramienta de gestión financiera estándar del país. La estrategia es de enfoque con diferenciación [@porter1980]: el negocio se concentra en un segmento acotado y compite por las funciones adaptadas a la economía local, no por precio [@kotler2016]. El público objetivo son jóvenes y adultos jóvenes de 18 a 35 años, tanto quienes administran sus primeros ingresos como profesionales con finanzas más complejas, y la comunicación se concentra en Rosario, cuyo departamento tiene 311.156 habitantes de 20 a 34 años [@correa2023censo]. En una encuesta propia de 31 respuestas, el 68% querría más control sobre sus finanzas siempre que no le consuma tiempo y el 52% pagaría una suscripción por evitar el registro manual [@luraschi2026encuesta]. El ingreso es gradual, con una versión Alpha a fines de 2026, una Beta desde febrero de 2027 y el lanzamiento comercial en junio de 2027, y la meta es llegar a 450 usuarios registrados al cierre del tercer año, con un 5% de suscriptores.

La base funcional de la aplicación ya está desarrollada y en uso por el autor. El fundador, único integrante del emprendimiento, trabaja en tecnología para el sector financiero y domina la arquitectura de software y la integración de modelos de lenguaje; dedica 10 horas por semana al proyecto, con asesoramiento contable externo y facturación como monotributista. La aplicación corre en un servidor dedicado alquilado, y los modelos de inteligencia artificial, la mensajería y el cobro son servicios de terceros. El plan gratuito incluye la aplicación web, las funciones basadas en la inflación y un asistente en Telegram de 15 mensajes diarios. El premium cuesta USD 6,99 por mes, cobrados en pesos por débito automático con Mercado Pago, y suma el asistente completo, WhatsApp y los espacios de trabajo compartidos; todo usuario nuevo lo prueba durante un mes sin cargar una tarjeta.

Con los supuestos actuales el proyecto no es rentable en el horizonte de tres años, de junio de 2027 a mayo de 2030: con una tasa de corte de 19,04%, el VAN es de USD −21.224 si se valoriza el tiempo del fundador y la inversión no se recupera. La causa es que cada suscriptor deja un margen de contribución de USD −2,40 por mes, por el cobro de Meta por cada mensaje de WhatsApp y el costo del asistente de los usuarios gratuitos. El plan de contingencia sube el precio a USD 9,99 y limita las respuestas por WhatsApp a 60 por mes, con lo que el margen pasa a USD 3,20 y el equilibrio de caja se alcanza con 58 suscriptores, unos 1.160 usuarios registrados. Si esa escala no resulta alcanzable, el plan de salida prevé vender el producto, reorientarlo hacia pequeños emprendedores o liberarlo como código abierto. No se prevén socios ni inversores: el proyecto se financia con capital propio. Requiere una inversión inicial de USD 4.541, de los que USD 3.467 corresponden al tiempo de desarrollo del fundador, y aportes de caja de unos USD 8.900 en tres años y ocho meses, alrededor de USD 200 por mes, para cubrir los déficits operativos.
