Este directorio es una colección de archivos para un proyecto final de ingeniería de la carrera de Ingeniería en Sistemas Informáticos. 

# Contexto

El trabajo final está dividido en dos materias cuatrimestrales: "Seminario de Trabajo Final de Ingeniería" (STFI / Seminario) y "Trabajo final de Ingeniería" (TFI)
# Funcionamiento del Brain

La idea principal de este brain o knowledgebase es poder administrar toda la información relacionada al proyecto de forma fácil, por lo tanto, la estructura deberá ser tal que toda la información necesaria para cumplir con los puntos del documento estén en la carpeta de documentación.

## Fuentes
Las consignas y materiales que nos mandan los profesores están en la carpeta de fuentes. El archivo **consigna-propia.md** define la estructura del documento: toma como base consigna.md (el PDF de la cátedra) y reestructura la parte técnica (capítulo 10) con los criterios de checklist.html (checklist de la cátedra, basado en ICONIX). Ante cualquier diferencia entre ambas, manda consigna-propia.md; consigna.md queda como referencia del original.

## Estructura
La carpeta de documentación debería contener una carpeta por cada punto mayor (punto 1, punto 2, punto 3) de la consigna propia, y un MD por cada punto menor. Los puntos que se quitaron de la consigna original están en `_descartados/` dentro de su capítulo y no se compilan. Dentro de cada archivo de markdown, debería haber información sobre lo que se tiene que responder, con una descripción de lo que se espera, ideas, ejemplos y un área para que ingrese mi respuesta.

## Preguntas
NUNCA asumas ni inventes nada. Si se te pide que desarrolles puntos del documento, obtené el conocimiento de la información preexistente o preguntá. Es altamente preferible que preguntes antes de que llenes información vaga, poco específica o incorrecta. No hay penalidad por hacer ninguna cantidad de preguntas, siempre se aprecia la especificidad en el desarrollo de los puntos del documento.


## Compilado
El trabajo se debería compilar en un archivo latex en la carpeta "latex" en base a toda la carpeta de documentación
Las imágenes que van en el archivo final también deben estar dentro de la carpeta de documentación


## Citas y fuentes de información
Cualquier información de páginas web, libros, estudios, papers, etc deberá estar CITADA en formato APA. La información de dónde salió la información debería estar almacenada en los md en documentación en general
## Plane
Las tareas del proyecto se gestionan en Plane (plane.atwire.net). Para leer o modificar work items usá `herramientas/plane.py` (ver `herramientas/README.md` y `herramientas/plane.py --help`). Empezá con `herramientas/plane.py proyecto` para conocer los estados, etiquetas y miembros. No borres work items sin que se pida explícitamente.

## Procesos
### Redacción
Es la redacción de puntos nuevos o re-escritura de puntos ya existentes en la carpeta de documentación
### Verificación de coherencia
Consiste en verificar la coherencia de los diferentes puntos entre sí combinado con la idea de negocio e items de Plane existentes
### Actualización de items de plane
Consiste en actualizar la representación local de los items que existen en la instancia de plane.atwire.net
