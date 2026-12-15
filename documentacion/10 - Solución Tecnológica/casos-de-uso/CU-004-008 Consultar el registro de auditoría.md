---
id: "CU-004-008"
nombre: "Consultar el registro de auditoría"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-008 Consultar el registro de auditoría

## Notas internas

- Solo en el código hasta la reorganización del 14/12/2026.
- Código (rama `release/0.0.5`):
  - Consulta `GetAuditLogQuery` (`WorkspaceQuery`, permiso `READ_DATA`: cualquier miembro del espacio activo, incluso Solo lectura). Repositorio `AuditEntryRepository.findPage`; la tabla `audit_entries` tiene seguridad por filas (RLS) por espacio.
  - Filtros (`AuditLogFilter`, todos combinados con Y): `targetType`, `targetId` (requiere `targetType`), `actorId`, `from` (inclusivo) y `to` (exclusivo); `from` tiene que ser anterior a `to`. Errores: `InvalidPageRequestException` (400). Orden solo por `occurredAt` (por defecto descendente); tamaño de página máximo 100.
  - Endpoint: `GET /audit-log` (`AuditLogController`, `AuditLogControllerDoc`), sobre el espacio de la cabecera `X-Workspace`.
  - Registro: `AuditMiddleware` guarda una `AuditEntry` por cada comando con `auditTarget` (o que lo registre en `AuditTrail`), dentro de la misma transacción y solo si el comando termina bien. Guarda actor (nulo para procesos del sistema), canal (`RequestChannel`: `API`, `ASSISTANT`, `SYSTEM`), acción (nombre del comando sin "Command"), objetivo (tipo e id), detalles en JSON (`command` y, en modificaciones y eliminaciones, `previous`) y el id de la corrida del asistente si corresponde. Las entradas no se modifican ni se borran.
  - Tipos de objetivo (`AuditTargetType`): cuenta, categoría de cuentas, categoría de asientos, asiento, gasto recurrente, ocurrencia de gasto recurrente, documento, espacio, miembro, invitación, conciliación. No se auditan las preferencias del usuario ni la sincronización de su identidad (`auditTarget = null`).
  - Las invitaciones se auditan sin el código (`InvitationSnapshot`), porque todos los miembros leen el registro.
  - Frontend: `/dashboard/workspace/audit-log` (`page.tsx` y `AuditEntryDetails.tsx`). Filtros "Tipo de recurso", "Cambiado por" (miembros actuales; "Exmiembro" si el filtro viene en el enlace con alguien que ya no es miembro) y "Período" (mismo componente que movimientos: Todo, Esta semana, La semana pasada, Este mes, El mes pasado, Rango personalizado). Los filtros van en la URL (`?type=&target=&actor=&period=&from=&to=`), así que una vista filtrada se puede compartir o recargar. Tamaños de página 20, 50 y 100. En la columna "Quién", el canal `ASSISTANT` se marca con la insignia "Asistente" y las entradas sin actor se muestran como "Sistema" con un ícono; el canal `API` no lleva marca.
  - El asistente también puede leer el registro con la herramienta `getAuditLog` (`ReadAiToolAdapter`) y usa `GetAssistantRunChangesQuery` para resumir lo que cambió en una corrida.
- Posible relación a proponer (no agregada): CU-003-002 Consultar información financiera mediante el chatbot también consulta el registro de auditoría (herramienta `getAuditLog`). ¿Se menciona ahí o se agrega una relación?
- Observación: `AuditLogControllerDoc` documenta `targetType` sin `INVITATION` ni `RECONCILIATION`, aunque el enum y el frontend los incluyen. Es solo documentación de la API.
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
| Identificación | CU-004-008 |
| Nombre | Consultar el registro de auditoría |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-12; RNF transversales (ver 10.4.3) |
| Objetivo | Que los miembros de un espacio de trabajo sepan quién cambió qué, cuándo y por qué medio (la aplicación, el asistente de IA o un proceso automático), y puedan ver el estado anterior de lo que se modificó o eliminó. |
| Descripción | El miembro de un espacio de trabajo compartido quiere ver el historial de cambios del espacio para entender por qué un saldo o un movimiento cambió y quién lo hizo. Puede filtrar por tipo de recurso, por la persona que hizo el cambio y por período, ver el historial de un recurso puntual y abrir el detalle de cada cambio para comparar los valores anteriores con los nuevos. Los cambios que hizo el asistente de IA en su nombre se distinguen de los que hizo desde la aplicación. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario ingresa a "Registro de auditoría" desde la barra lateral. |
| Precondición | El usuario tiene una sesión iniciada y es miembro del espacio de trabajo activo con cualquier rol (Solo lectura o superior). |
| Poscondición | El usuario ve los cambios del espacio de trabajo que cumplen los filtros elegidos; el registro no se modifica. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | El registro se alimenta de los cambios hechos en los demás casos de uso del espacio de trabajo (por ejemplo, CU-001-001, CU-002-004, CU-003-001, CU-004-002 y CU-004-006). Muestra solo el espacio activo (CU-004-003). |
| Reglas de negocio | Cualquier miembro del espacio puede consultar su registro, sin importar el rol; cada cambio se registra en el mismo momento en que se hace, y si la operación falla no queda registrada; las entradas no se pueden modificar ni eliminar; cada entrada indica cuándo, quién (o "Sistema", si fue un proceso automático), por qué canal (aplicación, asistente o sistema), qué acción y sobre qué recurso; en las modificaciones y eliminaciones se guarda el estado anterior del recurso; se registran los cambios en cuentas, categorías, movimientos, gastos recurrentes y sus ocurrencias, documentos, el espacio, sus miembros, sus invitaciones y las conciliaciones; las preferencias personales no se registran; el código de las invitaciones no se guarda en el registro; los filtros se combinan entre sí, y el período incluye el día inicial y el final; el historial de un recurso puntual requiere el tipo de recurso; las entradas se muestran de la más reciente a la más antigua, de a 20, 50 o 100 por página. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a "Registro de auditoría". |
| 2 | Sistema | Muestra los cambios del espacio activo, del más reciente al más antiguo, con las columnas "Cuándo", "Quién", "Acción" y "Recurso"; marca con "Asistente" los cambios que hizo el asistente de IA y muestra "Sistema" en los que hizo un proceso automático. |
| 3 | Usuario | Elige filtros: "Tipo de recurso", "Cambiado por" y "Período". |
| 4 | Sistema | Muestra solo los cambios que cumplen todos los filtros. |
| 5 | Usuario | Despliega el detalle de un cambio con "Ver detalles". |
| 6 | Sistema | Muestra el identificador del recurso y una tabla con cada campo modificado y sus valores "Antes" y "Después". |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · No hay un espacio de trabajo activo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra "Selecciona un espacio para ver su registro de auditoría.". |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · El espacio no tiene cambios registrados*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra "Todavía no hay cambios registrados.". |
| 2.b.2 | — | Fin del caso de uso. |

*3.a · El usuario cambia el orden o la página*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Invierte el orden con la columna "Cuándo", cambia de página o elige cuántos cambios ver por página. |
| 3.a.2 | Sistema | Muestra los cambios en el orden y la página elegidos. |
| 3.a.3 | — | Vuelve al paso 3. |

*4.a · Ningún cambio cumple los filtros*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Muestra "Ningún cambio coincide con estos filtros.". |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · Los filtros no son válidos (por ejemplo, un período cuyo inicio no es anterior al fin)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Muestra el error sobre la tabla. |
| 4.b.2 | — | Vuelve al paso 3. |

*6.a · El cambio no tiene estado anterior (por ejemplo, una creación)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Muestra una sola columna con los valores registrados, o "No hay cambios de campos para mostrar." si no hay campos que comparar. |
| 6.a.2 | — | Fin del caso de uso. |

*6.b · El usuario quiere ver el historial de ese recurso*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Usuario | Presiona "Historial de este recurso". |
| 6.b.2 | Sistema | Filtra el registro para mostrar solo los cambios de ese recurso e indica "Historial de un recurso: {tipo}", con la opción "Mostrar todos los recursos" para quitar el filtro. |
| 6.b.3 | — | Vuelve al paso 4. |

*6.c · El usuario quiere ver los datos completos del cambio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.c.1 | Usuario | Presiona "Ver JSON". |
| 6.c.2 | Sistema | Muestra los datos completos registrados del cambio y el estado anterior, con la opción "Ocultar JSON". |
| 6.c.3 | — | Vuelve al paso 6. |

**Prototipo de la interfaz de usuario**

![CU-004-008 · Registro de auditoría](../../imagenes/prototipo/cu-004-008-pantalla.png)

![CU-004-008 · Detalle de una entrada del registro de auditoría](../../imagenes/prototipo/cu-004-008-detalle.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Tipo de recurso | Lista ("Todos los recursos" y los once tipos de recurso) | No | Uno de los tipos de recurso registrados |
| Cambiado por | Lista ("Cualquiera" y los miembros del espacio) | No | Un miembro actual o anterior del espacio |
| Período | Lista (Todo, Esta semana, La semana pasada, Este mes, El mes pasado, Rango personalizado) y selector de fechas | No | El inicio no puede ser posterior al fin |

Criterios de usabilidad: los filtros quedan en la dirección de la página, de modo que una vista filtrada se puede recargar o compartir; cada fila se despliega para ver el detalle sin cambiar de pantalla; los cambios se comparan campo por campo con los valores anteriores y nuevos, y los cambios del asistente y de los procesos automáticos se distinguen con una marca.
