# Registro de actualización de diagramas

Fecha: 14/12/2026. Alcance autorizado: punto 1 de la lista de pendientes, actualización del conjunto de diagramas y creación de los artefactos ICONIX faltantes.

## Base de referencia

| Repositorio | Rama | Commit |
| --- | --- | --- |
| Backend (`/home/martin/dev/projects/web/quickexpense`) | `release/0.0.5` | `3fe4f39beb20da90b417a0e34423b5592cf27315` |
| Frontend (`/home/martin/dev/projects/web/quickexpense-frontend`) | `release/0.0.5` | `86cca2e51938b9e9bcd03417b79418ba02d8bc13` |

Los repositorios de aplicación se consultaron en lectura. Las modificaciones corresponden a este brain. Las fichas actuales y el código de esa referencia prevalecen sobre el relevamiento histórico de noviembre; este trabajo no actualiza todo `_Relevamiento del código.md` ni el plan comercial.

## Conjunto de diagramas

Se actualizaron las 26 fuentes originales y se agregaron 61: **87 fuentes PlantUML**, cada una con SVG y PDF. El estilo compartido conserva tipografía y paleta y explicita fondo blanco.

| Familia | Cantidad | Ubicación del contenido compilable |
| --- | ---: | --- |
| Casos de uso generales y relaciones | 11 | 10.5.1; cubren los 32 CUs, con referencias repetidas para la extensión de pagos |
| Modelo conceptual de dominio | 4 | 10.5.3 |
| Robustez | 9 | 10.6.1 |
| Componentes y paquetes | 4 | 10.6.2.1 |
| Despliegue | 1 | 10.6.2.2 |
| Persistencia (DER) | 5 | Vista de datos de 10.6.2 |
| Secuencias | 35 | 10.7.1; incluye registro web como soporte y fragmentos de chatbot y recurrencias |
| Clases de diseño | 18 | 10.7.2 |

## Decisiones de consistencia

- Los cuatro grupos core son CU-003-001, CU-007-002/003, CU-005-001/002/003/004 y CU-009-001/002. No se seleccionan por el frontmatter `core`, que aún requiere revisión transversal.
- Modelo conceptual en español, sin identificadores físicos, FK ni frameworks. Diseño en nombres Kotlin, con contratos seleccionados y correspondencia entre controles de robustez e implementación.
- La lógica se representa donde existe: no se agregaron operaciones o puertos de IA ficticios para aparentar encapsulación.
- Las líneas sólidas y punteadas del DER distinguen FK reales y asociaciones lógicas. Los reportes calculados no se inventan como tablas persistidas.
- Corrección autorizada por el autor: CU-007-003 es independiente de la consulta interactiva; CU-005-004 extiende condicionalmente los pasos de guardado de movimientos de CU-002-001/002/004, CU-003-001 y CU-009-001. Las fichas y sus notas registran el motivo.
- La entrega de eventos de un comando no implica necesariamente commit de una transacción exterior de chat o conciliación.
- Una entrada de chat pendiente de reintento no bloquea mensajes posteriores de su conversación; la secuencia documenta esa precisión frente a la redacción general de la ficha.
- Topología de despliegue conservada según confirmaciones del autor. Correo, push e indicadores se identifican como conexiones configurables sin afirmar inspección productiva remota.

## Verificación

- Sintaxis PlantUML de todas las fuentes.
- Generación mediante `herramientas/diagramas.sh` de SVG y PDF.
- Comprobación de reglas de enlaces de las nueve robusteces: sin enlaces inválidos.
- Todas las entidades de robustez presentes en el modelo conceptual.
- Cobertura de los 32 identificadores de CUs en las vistas generales.
- Todas las figuras enlazadas tienen fuente y todas las fuentes tienen referencia en las respuestas activas.
- Revisión de firmas y colaboradores significativos contra handlers, controladores, buses, entidades, migraciones y formularios.
- Compilación completa mediante `herramientas/compilar.sh` y revisión de figuras representativas.
- Secuencias extensas separadas en fases, con referencias cruzadas y conservación de alternativas. Los tamaños de exportación de las secuencias no superan 1300 × 996 px y los de robustez, 916 × 939 px.
- Ajustes del compilado: identificadores únicos para los subtítulos de las vistas, corte de nombres de código largos también en párrafos y reserva de espacio para epígrafes en figuras verticales.

## Límites pendientes de las otras etapas

Los puntos se mantienen en `borrador`: RF/RNF, criterios de aceptación, glosario completo, capturas, revisión integral de las fichas, trazabilidad a pruebas y aprobación de RRR/PDR/CDR son tareas separadas. Falta confirmar con la cátedra si requiere diagramas detallados de los otros CUs, además de los cuatro grupos core. Estas vistas no constituyen un inventario exhaustivo de clases auxiliares, DTOs o pantallas de toda la aplicación.


## Formato y alcance de robustez — 15/12/2026

Los nueve diagramas de robustez de los casos de uso core se rehicieron en formato horizontal, con conexiones ortogonales y grupos de interfaces, controles y entidades. Las referencias de pasos se ubican dentro de los rótulos para evitar la superposición de etiquetas flotantes. Las APIs y los servicios externos se distinguen como colaboradores pasivos (rectángulos, sin símbolo de actor); el usuario inicia los mensajes de Telegram.

Por decisión del autor, la robustez se limita a los casos de uso core (anotado en la consigna propia, 10.6.1). Se había probado ampliarla a los 32 casos de uso especificados; esa ampliación se descartó y se eliminaron las 23 figuras que no son core. El inventario de robustez sigue siendo de nueve fuentes.


## Conexiones ortogonales en las demás familias — 15/12/2026

Se revisan los 89 diagramas restantes: 48 vistas estructurales parciales (casos de uso, dominio, DER, arquitectura, clases y patrones de clases), 40 secuencias y el consolidado completo de clases. No se crean diagramas nuevos ni se amplía la robustez: se mantienen sus nueve casos core.

Las vistas estructurales usan Graphviz con conexiones ortogonales. La generación SVG reserva espacio para las etiquetas de relaciones y cardinalidades conservando los textos, los extremos y los tipos de relación. Las secuencias conservan sus flechas rectas nativas y se revisan notas, bloques y mensajes. El consolidado completo solo recibe el cambio de flechas, por indicación del autor; queda excluido de los ajustes y la validación de legibilidad.
