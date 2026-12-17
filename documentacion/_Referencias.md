---
tipo: referencias
# Referencias bibliográficas en formato CSL (lo lee pandoc al compilar; salen en APA 6).
# Para citar en una sección Respuesta: [@clave] → (Autor, año); @clave → Autor (año).
# Varias: [@clave1; @clave2]. Con página: [@clave, p. 12].
references:

# --- Bibliografía teórica ------------------------------------------------------
- id: porter1980
  type: book
  author: [{family: Porter, given: Michael E.}]
  issued: {date-parts: [[1980]]}
  title: "Competitive strategy: Techniques for analyzing industries and competitors"
  publisher: Free Press

- id: porter1985
  type: book
  author: [{family: Porter, given: Michael E.}]
  issued: {date-parts: [[1985]]}
  title: "Competitive advantage: Creating and sustaining superior performance"
  publisher: Free Press

- id: kotler2016
  type: book
  author: [{family: Kotler, given: Philip}, {family: Keller, given: Kevin Lane}]
  issued: {date-parts: [[2016]]}
  title: Marketing management
  edition: "15"
  publisher: Pearson

- id: kotler2008
  type: book
  author: [{family: Kotler, given: Philip}, {family: Armstrong, given: Gary}]
  issued: {date-parts: [[2008]]}
  title: Fundamentos de marketing
  edition: "8"
  publisher: Pearson Educación
  publisher-place: México

- id: saporosi2013
  type: book
  author: [{family: Saporosi, given: Gerardo}]
  issued: {date-parts: [[2013]]}
  title: Clínica empresaria
  publisher: Macchi
  publisher-place: Buenos Aires

- id: apa2010
  type: book
  author: [{literal: American Psychological Association}]
  issued: {date-parts: [[2010]]}
  title: Publication manual of the American Psychological Association
  edition: 6
  publisher: American Psychological Association
  publisher-place: Washington, DC

- id: iso25010
  type: standard
  author: [{literal: International Organization for Standardization}]
  issued: {date-parts: [[2011]]}
  title: "Systems and software engineering — Systems and software Quality Requirements and Evaluation (SQuaRE) — System and software quality models"
  number: "ISO/IEC 25010:2011"
  publisher: ISO

# --- Investigación primaria ----------------------------------------------------
- id: luraschi2026encuesta
  type: dataset
  author: [{family: Luraschi, given: Martín}]
  issued: {date-parts: [[2026, 9]]}
  title: Encuesta sobre hábitos de gestión de las finanzas personales
  genre: Conjunto de datos no publicado

# --- Economía ---------------------------------------------------------------------
- id: indec2026ipc
  type: report
  author: [{literal: Instituto Nacional de Estadística y Censos}]
  issued: {date-parts: [[2026, 10, 13]]}
  title: "Índice de precios al consumidor (IPC). Septiembre de 2026"
  collection-title: Informes técnicos
  URL: https://www.indec.gob.ar/uploads/informesdeprensa/ipc_10_268C45A9444C.pdf

- id: sysarmy2026sueldos
  type: post-weblog
  author: [{literal: Sysarmy}]
  issued: {date-parts: [[2026, 3, 6]]}
  title: Resultados de la Encuesta de sueldos 2026.1
  container-title: El blog de quienes dan soporte
  URL: https://sysarmy.com/blog/posts/resultados-de-la-encuesta-de-sueldos-2026-1/
  accessed: {date-parts: [[2026, 12, 16]]}

- id: infobae2026inflacionenero
  type: article-newspaper
  author: [{literal: Infobae}]
  issued: {date-parts: [[2026, 2, 10]]}
  title: La inflación de enero fue de 2,9% y acumuló 32,4% en los últimos doce meses
  container-title: Infobae
  URL: https://www.infobae.com/economia/2026/02/10/la-inflacion-de-enero-fue-de-29-y-acumulo-324-en-los-ultimos-doce-meses/
  accessed: {date-parts: [[2026, 12, 16]]}

- id: chequeado2026inflacionoctubre
  type: article-newspaper
  author: [{literal: Chequeado}]
  issued: {date-parts: [[2026, 11]]}
  title: La inflación de octubre de 2026 fue del 2,2%, el valor más alto en 6 meses
  container-title: Chequeado
  URL: https://chequeado.com/el-explicador/la-inflacion-de-octubre-de-2026-fue-del-22-el-valor-mas-alto-en-6-meses/
  accessed: {date-parts: [[2026, 12, 16]]}

- id: gimenez2025inflacion
  type: article-newspaper
  author: [{family: Giménez, given: José}]
  issued: {date-parts: [[2025, 1, 14]]}
  title: "La inflación de 2024 fue del 117,8%, casi la mitad que en 2023"
  container-title: Chequeado
  URL: https://chequeado.com/el-explicador/la-inflacion-de-2024-fue-del-1178-casi-la-mitad-que-en-2023/

- id: gimenez2026inflacion
  type: article-newspaper
  author: [{family: Giménez, given: José}]
  issued: {date-parts: [[2026, 1, 13]]}
  title: "La inflación se aceleró en diciembre, pero 2025 cerró con el valor más bajo en 8 años"
  container-title: Chequeado
  URL: https://chequeado.com/nota/la-inflacion-se-acelero-en-diciembre-pero-2025-cerro-con-el-valor-mas-bajo-en-8-anos

- id: indec2026pib
  type: report
  author: [{literal: Instituto Nacional de Estadística y Censos}]
  issued: {date-parts: [[2026, 9]]}
  title: "Informe de avance del nivel de actividad. Segundo trimestre de 2026"
  collection-title: Informes técnicos
  URL: https://www.indec.gob.ar/uploads/informesdeprensa/pib_09_26065D6A3612.pdf

- id: indec2026emae
  type: report
  author: [{literal: Instituto Nacional de Estadística y Censos}]
  issued: {date-parts: [[2026, 10, 21]]}
  title: "Estimador mensual de actividad económica. Agosto de 2026"
  collection-title: Informes técnicos
  URL: https://www.indec.gob.ar/uploads/informesdeprensa/emae_10_263A9DC1ED2B.pdf

- id: indec2026eph
  type: report
  author: [{literal: Instituto Nacional de Estadística y Censos}]
  issued: {date-parts: [[2026, 9]]}
  title: "Mercado de trabajo. Tasas e indicadores socioeconómicos (EPH). Segundo trimestre de 2026"
  collection-title: Informes técnicos
  URL: https://www.indec.gob.ar/uploads/informesdeprensa/mercado_trabajo_eph_2trim26433FCBC5A8.pdf

- id: lanacion2026pbi
  type: article-newspaper
  author: [{family: Manzoni, given: Carlos}]
  issued: {date-parts: [[2026, 3, 20]]}
  title: "La economía creció 4,4% en 2025, impulsada por los bancos, el agro y la minería"
  container-title: La Nación
  URL: https://www.lanacion.com.ar/arquitectura/la-economia-crecio-44-en-2025-con-sectores-ganadores-y-perdedores-nid20032026/

- id: mdz2026emae
  type: article-newspaper
  issued: {date-parts: [[2026, 9, 24]]}
  title: "Día D para la economía: el Indec revela el EMAE de julio y se define si Argentina entra en recesión"
  container-title: MDZ
  URL: https://www.mdzol.com/dinero/dia-d-la-economia-el-indec-revela-el-emae-julio-y-se-define-si-argentina-entra-recesion-n1613691

- id: gimenez2026bandas
  type: article-newspaper
  author: [{family: Giménez, given: José}]
  issued: {date-parts: [[2026, 1, 2]]}
  title: "Dólar y nuevo esquema cambiario: cómo quedan las bandas de flotación a partir del 2 de enero de 2026"
  container-title: Chequeado
  URL: https://chequeado.com/el-explicador/bandas-de-flotacion-del-dolar-que-cambia-desde-2026-y-como-funcionaron-hasta-ahora/

- id: gasalla2026dolar
  type: article-newspaper
  author: [{family: Gasalla, given: Juan}]
  issued: {date-parts: [[2026, 10, 5]]}
  title: "El dólar operó sin cambios y quedó a más de 400 pesos del techo de las bandas cambiarias"
  container-title: Infobae
  URL: https://www.infobae.com/economia/2026/10/05/el-dolar-opero-sin-cambios-y-quedo-a-mas-de-400-pesos-del-techo-de-las-bandas-cambiarias/

- id: lepiscopo2026iva
  type: webpage
  author: [{family: L'Episcopo, given: Ignacio}]
  issued: {date-parts: [[2026, 10]]}
  title: "IVA RG 4240: qué es y cómo se cobra en Netflix y Spotify 2026"
  container-title: nacho.com.ar
  URL: https://nacho.com.ar/iva-netflix-cobraran-el-impuesto-a-los-usuarios-de-servicios-digitales/

# --- Marco político y regulatorio ---------------------------------------------------
- id: ley25326
  type: document
  author: [{literal: "Ley 25.326"}]
  title: Protección de los datos personales
  issued: {date-parts: [[2000]]}
  publisher: Boletín Oficial de la República Argentina
  URL: https://servicios.infoleg.gob.ar/infolegInternet/anexos/60000-64999/64790/texact.htm

- id: decreto353
  type: document
  author: [{literal: "Decreto 353/2025"}]
  title: Sistema de Finanzas Abiertas
  issued: {date-parts: [[2025]]}
  publisher: Boletín Oficial de la República Argentina
  URL: https://www.boletinoficial.gob.ar/detalleAviso/primera/325767/20250523

- id: szlak2025
  type: article-magazine
  author: [{family: Szlak, given: Gabriela}]
  issued: {date-parts: [[2025, 6, 3]]}
  title: "Novedades legislativas en Argentina sobre protección de datos personales e inteligencia artificial"
  container-title: IAPP
  URL: https://iapp.org/news/a/novedades-legislativas-en-argentina-sobre-protecci-n-de-datos-personales-e-inteligencia-artificial

- id: marval2026datos
  type: webpage
  author: [{literal: Marval O'Farrell Mairal}]
  issued: {date-parts: [[2026, 8, 27]]}
  title: "Nuevo proyecto de ley de protección de datos"
  URL: https://www.marval.com/Publicacion/nuevo-proyecto-de-ley-de-proteccion-de-datos-17691

- id: dpa1751
  type: webpage
  author: [{literal: Digital Policy Alert}]
  title: "Data protection regulation in bill providing regulatory framework for protection of personal data and privacy (No. 1751-D-2026)"
  URL: https://digitalpolicyalert.org/change/19257-data-protection-regulation-in-bill-providing-regulatory-framework-for-protection-of-personal-data-and-privacy-no-1751-d-2026
  accessed: {date-parts: [[2026, 10, 6]]}

- id: cronica2026ia
  type: article-newspaper
  issued: {date-parts: [[2026, 6, 14]]}
  title: "Presentan un proyecto para convertir a Argentina en un polo global de IA"
  container-title: Diario Crónica
  URL: https://www.diariocronica.com.ar/noticias/2026/06/14/149011-presentan-un-proyecto-para-convertir-a-argentina-en-un-polo-global-de-ia

- id: fiskil2026
  type: webpage
  author: [{literal: Fiskil}]
  title: "Open Banking Argentina: guía completa BCRA para fintechs"
  URL: https://www.fiskil.com/es/open-finance/solutions/argentina/overview
  accessed: {date-parts: [[2026, 10, 6]]}

- id: whatsapp-terms
  type: webpage
  author: [{literal: WhatsApp}]
  title: WhatsApp Business Solution Terms
  URL: https://www.whatsapp.com/legal/business-solution-terms
  accessed: {date-parts: [[2026, 10, 6]]}

- id: filgueira2025
  type: post-weblog
  author: [{family: Filgueira, given: Román}]
  issued: {date-parts: [[2025, 10, 27]]}
  title: "Not all chatbots are banned: WhatsApp's 2026 AI policy explained"
  container-title: respond.io
  URL: https://respond.io/blog/whatsapp-general-purpose-chatbots-ban

# --- Tecnología y adopción ------------------------------------------------------------
- id: kemp2025digital
  type: report
  author: [{family: Kemp, given: Simon}]
  issued: {date-parts: [[2025, 11, 8]]}
  title: "Digital 2026: Argentina"
  publisher: DataReportal
  URL: https://datareportal.com/reports/digital-2026-argentina

- id: statista2025redes
  type: dataset
  author: [{literal: Statista}]
  issued: {date-parts: [[2025, 11, 8]]}
  title: "Most popular social media platforms in Argentina as of 2nd quarter 2025, by usage reach"
  genre: Gráfico
  URL: https://www.statista.com/statistics/284401/argentina-social-network-penetration/

- id: indec2025tic
  type: report
  author: [{literal: Instituto Nacional de Estadística y Censos}]
  issued: {date-parts: [[2025, 5]]}
  title: "Acceso y uso de tecnologías de la información y la comunicación. EPH. Cuarto trimestre de 2024"
  collection-title: Informes técnicos
  volume: "9"
  number: "113"
  URL: https://www.indec.gob.ar/uploads/informesdeprensa/mautic_05_25FD0D0C4A71.pdf

- id: utdt2025ia
  type: webpage
  author: [{literal: Universidad Torcuato Di Tella}]
  issued: {date-parts: [[2025, 11, 18]]}
  title: "Cómo y para qué usamos la inteligencia artificial en Argentina, según un estudio académico"
  URL: https://www.utdt.edu/ver_nota_prensa.php?id_nota_prensa=23080

# --- Educación financiera y población -------------------------------------------------
- id: bcracaf2018
  type: report
  author: [{literal: Banco Central de la República Argentina}, {literal: CAF - Banco de Desarrollo de América Latina}]
  issued: {date-parts: [[2018]]}
  title: "Encuesta de medición de capacidades financieras en Argentina: 2017"
  URL: https://scioteca.caf.com/handle/123456789/1341

- id: correa2023censo
  type: article-newspaper
  author: [{family: Correa, given: Guillermo}]
  issued: {date-parts: [[2023, 11, 25]]}
  title: "Cuántos somos, cómo estamos: deudas de los 40 años de democracia en el departamento Rosario"
  container-title: El Ciudadano
  URL: https://elciudadanoweb.com/cuantos-somos-como-estamos-deudas-de-los-40-anos-de-democracia-en-el-departamento-rosario/

- id: iproup2025estafas
  type: article-newspaper
  author: [{literal: iProUP}]
  issued: {date-parts: [[2025, 5, 4]]}
  title: "Boom de estafas en celulares: el triste récord con billeteras virtuales que marcó la Argentina"
  container-title: iProUP
  URL: https://www.iproup.com/coffee-break/55822-estafas-en-celulares-el-triste-record-que-marco-la-argentina

- id: dergarabedian2026pagos
  type: article-newspaper
  author: [{family: Dergarabedian, given: César}]
  issued: {date-parts: [[2026, 11, 25]]}
  title: "Los argentinos aprueban las billeteras digitales pero frenan a la inteligencia artificial"
  container-title: iProfesional
  URL: https://www.iprofesional.com/tecnologia/469969-pagos-digitales-en-argentina-confianza-y-limites-a-la-ia

# --- Competencia ------------------------------------------------------------------------
- id: gasti2026
  type: webpage
  author: [{literal: Gasti}]
  title: "Gasti — Finanzas personales, más allá de trackear gastos"
  URL: https://gasti.pro/
  accessed: {date-parts: [[2026, 10, 6]]}

- id: piggy2026
  type: webpage
  author: [{literal: Equipo Piggy}]
  issued: {date-parts: [[2026, 9, 17]]}
  title: "¿Cuál es la mejor app de finanzas personales en Argentina en 2026?"
  container-title: Piggy
  URL: https://piggy.com.ar/guias/mejor-app-finanzas-personales-argentina/

- id: quewallet
  type: webpage
  author: [{literal: QueWallet}]
  title: "QueWallet - Control de gastos por WhatsApp"
  URL: https://www.quewallet.com/
  accessed: {date-parts: [[2026, 10, 5]]}

- id: chanchito
  type: webpage
  author: [{literal: Chanchito}]
  title: "Las mejores apps para controlar gastos en 2026"
  URL: https://www.chanchito.app/blog/app-para-controlar-gastos
  accessed: {date-parts: [[2026, 10, 5]]}

- id: aimoney
  type: webpage
  author: [{literal: AI Money}]
  title: "La mejor app de finanzas y gastos con IA, gratis"
  URL: https://www.ai-money.app/
  accessed: {date-parts: [[2026, 10, 5]]}

- id: ynab-pricing
  type: webpage
  author: [{literal: YNAB}]
  title: Pricing
  URL: https://www.ynab.com/pricing
  accessed: {date-parts: [[2026, 10, 6]]}

- id: focusfolio2026
  type: webpage
  author: [{literal: Focus·Folio}]
  issued: {date-parts: [[2026]]}
  title: "Las mejores apps de finanzas personales en Argentina (2026)"
  URL: https://focusfolio.com.ar/mejores-apps-finanzas-personales-argentina
  accessed: {date-parts: [[2026, 10, 7]]}

- id: monthly2026
  type: post-weblog
  author: [{literal: Equipo Monthly}]
  issued: {date-parts: [[2026, 6, 1]]}
  title: "Las mejores apps de finanzas personales para Android en Argentina"
  container-title: Monthly
  URL: https://monthly.com.ar/blog/mejores-apps-finanzas-personales-android-argentina/

- id: ynab-monedas
  type: webpage
  author: [{literal: YNAB}]
  title: "Using multiple currencies in YNAB: A guide"
  URL: https://support.ynab.com/en_us/using-multiple-currencies-in-ynab-a-guide-SyBF6PHno
  accessed: {date-parts: [[2026, 10, 7]]}

# --- Benchmarks de la industria -------------------------------------------------------------
- id: whitman2026revenuecat
  type: post-weblog
  author: [{family: Whitman, given: Lorelei}]
  issued: {date-parts: [[2026, 3, 19]]}
  title: "The state of subscription apps in 10 minutes: Lessons, trends, and benchmarks for 2026"
  container-title: RevenueCat
  URL: https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026

- id: mishchuk2026promodo
  type: post-weblog
  author: [{family: Mishchuk, given: Yanina}, {family: Loshak, given: Victoria}, {family: Afanasieva, given: Yana}]
  issued: {date-parts: [[2026, 7, 31]]}
  title: "Mobile marketing benchmarks: Know what good performance looks like in 2026"
  container-title: Promodo
  URL: https://www.promodo.com/blog/mobile-marketing-benchmarks

# --- Plan de marketing, financiero y factibilidades (25/10/2026) ---------------------------
- id: rayport2004
  type: book
  author: [{family: Rayport, given: Jeffrey F.}, {family: Jaworski, given: Bernard J.}]
  issued: {date-parts: [[2004]]}
  title: Introduction to e-commerce
  edition: "2"
  publisher: McGraw-Hill/Irwin

- id: anthropic2026precios
  type: webpage
  author: [{literal: Anthropic}]
  title: Pricing
  container-title: Claude Developer Platform
  URL: https://platform.claude.com/docs/en/about-claude/pricing
  accessed: {date-parts: [[2026, 10, 25]]}

- id: anthropic2026pro
  type: webpage
  author: [{literal: Anthropic}]
  title: How much does Claude Pro cost?
  container-title: Claude Help Center
  URL: https://support.anthropic.com/en/articles/8325610-how-much-does-claude-pro-cost
  accessed: {date-parts: [[2026, 12, 16]]}

- id: openai-whisper
  type: webpage
  author: [{literal: OpenAI}]
  title: "Whisper (whisper-1)"
  container-title: OpenAI API documentation
  URL: https://developers.openai.com/api/docs/models/whisper-1
  accessed: {date-parts: [[2026, 10, 25]]}

- id: backblaze2026precios
  type: webpage
  author: [{literal: Backblaze}]
  title: B2 Cloud Storage Pricing
  container-title: Backblaze
  URL: https://www.backblaze.com/cloud-storage/pricing
  accessed: {date-parts: [[2026, 12, 15]]}

- id: aiweekly2026jev
  type: post-weblog
  author: [{literal: AI Weekly}]
  title: "TypeSafe AI's Jev outputs numbers, not text, at $0.042/M input"
  container-title: AI Weekly
  URL: https://aiweekly.co/alerts/typesafe-ais-jev-outputs-numbers-not-text-at-0042m-input
  accessed: {date-parts: [[2026, 10, 25]]}

- id: meta2026whatsapp
  type: webpage
  author: [{literal: Meta}]
  title: Pricing on the WhatsApp Business Platform
  container-title: Meta for Developers
  URL: https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing
  accessed: {date-parts: [[2026, 10, 25]]}

- id: zernio2026whatsapp
  type: webpage
  author: [{literal: Zernio}]
  title: "WhatsApp API pricing calculator (October 2026 rates)"
  URL: https://zernio.com/whatsapp-api-pricing
  accessed: {date-parts: [[2026, 10, 25]]}

- id: mercadopago2026costos
  type: webpage
  author: [{literal: Mercado Pago}]
  title: Costos por cobrar con Mercado Pago
  URL: https://www.mercadopago.com.ar/costs-section/
  accessed: {date-parts: [[2026, 10, 25]]}

- id: eleconomista2026dolar
  type: article-newspaper
  author: [{literal: El Economista}]
  issued: {date-parts: [[2026, 10, 20]]}
  title: "Dólar hoy y dólar blue, EN VIVO: a cuánto cotiza el oficial y cuál es el precio del paralelo, minuto a minuto, este 20 de octubre"
  container-title: El Economista
  URL: https://eleconomista.com.ar/economia/dolar-hoy-cuanto-cotiza-martes-20-octubre-n99012

- id: calcularsueldo2026monotributo
  type: article-newspaper
  author: [{literal: Calcular Sueldo}]
  issued: {date-parts: [[2026, 7, 20]]}
  title: ARCA confirmó los valores oficiales del monotributo desde agosto 2026
  container-title: Calcular Sueldo
  URL: https://calcularsueldo.com.ar/?p=15434

- id: contadoresenred2026iibb
  type: article-newspaper
  author: [{literal: Contadores en Red}]
  issued: {date-parts: [[2026, 7, 27]]}
  title: "Santa Fe: API actualiza las escalas del Régimen Simplificado de Ingresos Brutos"
  container-title: Contadores en Red
  URL: https://contadoresenred.com/santa-fe-api-actualiza-las-escalas-del-regimen-simplificado-de-ingresos-brutos/

- id: rosario2026drei
  type: webpage
  author: [{literal: Municipalidad de Rosario}]
  title: Preguntas frecuentes sobre DReI
  URL: https://www.rosario.gob.ar/inicio/preguntas-frecuentes-sobre-drei
  accessed: {date-parts: [[2026, 10, 25]]}

- id: olveira2026honorarios
  type: article-newspaper
  author: [{family: Olveira, given: Dolores}]
  issued: {date-parts: [[2026, 1, 26]]}
  title: "Cuánto cuesta recategorizarse en el Monotributo: los nuevos honorarios que manejan los contadores"
  container-title: iProfesional
  URL: https://www.iprofesional.com/impuestos/446833-recategorizacion-monotributo-nuevos-honorarios-contadores

- id: inpi2026res75
  type: document
  author: [{literal: "Resolución 75/2026"}]
  issued: {date-parts: [[2026]]}
  title: "Instituto Nacional de la Propiedad Industrial. Aranceles: actualización"
  publisher: Boletín Oficial de la República Argentina
  URL: https://www.argentina.gob.ar/normativa/nacional/norma-424092/texto

- id: beccar2026umapi
  type: post-weblog
  author: [{literal: Beccar Varela}]
  issued: {date-parts: [[2026, 4, 6]]}
  title: Actualización de aranceles del INPI y creación de la Unidad de Medida Arancelaria de la Propiedad Industrial (UMAPI)
  URL: https://beccarvarela.com/novedades/actualizacion-de-aranceles-del-inpi-y-creacion-de-la-unidad-de-medida-arancelaria-de-la-propiedad-industrial-umapi/

- id: fred2026dgs10
  type: dataset
  author: [{literal: Board of Governors of the Federal Reserve System}]
  title: Market yield on U.S. Treasury securities at 10-year constant maturity, quoted on an investment basis (DGS10)
  publisher: Federal Reserve Bank of St. Louis (FRED)
  URL: https://fred.stlouisfed.org/series/DGS10
  accessed: {date-parts: [[2026, 10, 25]]}

- id: damodaran2026ctryprem
  type: dataset
  author: [{family: Damodaran, given: Aswath}]
  issued: {date-parts: [[2026, 1, 5]]}
  title: Country default spreads and risk premiums
  publisher: NYU Stern School of Business
  URL: https://pages.stern.nyu.edu/~adamodar/New_Home_Page/datafile/ctryprem.html

- id: noticiasnqn2026riesgo
  type: article-newspaper
  author: [{literal: NoticiasNQN}]
  issued: {date-parts: [[2026, 10, 19]]}
  title: El riesgo país subió a 675 puntos y alcanzó su nivel más alto de 2026
  container-title: NoticiasNQN
  URL: https://www.noticiasnqn.com.ar/noticias/2026/10/19/357254-el-riesgo-pais-subio-a-675-puntos-y-alcanzo-su-nivel-mas-alto-de-2026

- id: ley24977
  type: document
  author: [{literal: "Ley 24.977"}]
  issued: {date-parts: [[1998]]}
  title: "Régimen simplificado para pequeños contribuyentes (anexo, texto según Ley 26.565)"
  publisher: Boletín Oficial de la República Argentina
  URL: https://biblioteca.afip.gob.ar/pdfp/LEY25865_ANEXO.pdf

- id: ley22362
  type: document
  author: [{literal: "Ley 22.362"}]
  issued: {date-parts: [[1980]]}
  title: Marcas y designaciones
  publisher: Boletín Oficial de la República Argentina
  URL: https://www.argentina.gob.ar/normativa/nacional/18803/texto

- id: ley11723
  type: document
  author: [{literal: "Ley 11.723"}]
  issued: {date-parts: [[1933]]}
  title: "Régimen legal de la propiedad intelectual (modificada por la Ley 25.036, que incluye los programas de computación)"
  publisher: Boletín Oficial de la República Argentina
  URL: https://www.argentina.gob.ar/normativa/nacional/ley-11723-42755

- id: ley24240
  type: document
  author: [{literal: "Ley 24.240"}]
  issued: {date-parts: [[1993]]}
  title: Defensa del consumidor
  publisher: Boletín Oficial de la República Argentina
  URL: https://www.argentina.gob.ar/normativa/nacional/ley-24240-638

- id: res316-2018
  type: document
  author: [{literal: "Resolución 316/2018"}]
  issued: {date-parts: [[2018]]}
  title: "Secretaría de Comercio. Botón de baja de servicios en los sitios web de los proveedores"
  publisher: Boletín Oficial de la República Argentina
  URL: https://www.argentina.gob.ar/node/86755
---

# Referencias

Este archivo guarda **todas las fuentes citadas** en las secciones Respuesta, en formato CSL (en el frontmatter). Al compilar, pandoc las formatea en **APA 6** (6.ª edición, estilo `herramientas/latex/apa6.csl`) y arma la lista de [[11.3 Bibliografía consultada]] con las que efectivamente se citan.

## Cómo citar

| En el `.md` | Resultado |
| --- | --- |
| `[@indec2026ipc]` | (Instituto Nacional de Estadística y Censos, 2026) |
| `@kemp2025digital indica que…` | Kemp (2025) indica que… |
| `[@porter1980; @kotler2016]` | (Kotler y Keller, 2016; Porter, 1980) |
| `[@bcracaf2018, p. 12]` | (Banco Central…, 2018, p. 12) |

Para agregar una fuente, sumar una entrada en el frontmatter con un `id` nuevo. Tipos más usados: `article-newspaper` (nota de diario), `webpage`, `report` (informe), `book`, `document` (normas: el número de la norma como autor `literal`, el nombre como título y el Boletín Oficial como `publisher`), `dataset`. Si la página no tiene fecha, se omite `issued` y se agrega `accessed` (fecha de consulta).

Todos los datos fueron verificados contra la fuente indicada el 05 y 06/10/2026. Notas de verificación en [[_Investigación de contexto]].
