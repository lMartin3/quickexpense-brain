# Evidencia de pruebas del 15/12/2026

Origen: backend Quickexpense, rama `release/0.0.6`, commit `ee8478f` más cambios locales de instrumentación y pruebas registrados en 10.8.1. No es una nueva ejecución.

Los tres XML de suites conservan los casos, resultados, tiempos y fechas de `expense/build/test-results/test/TEST-*.xml`; se quitaron el nombre del equipo y las salidas de consola. `cobertura-seleccion.xml` conserva los elementos de clase y sus contadores del reporte JaCoCo `expense/build/reports/jacoco/test/jacocoTestReport.xml`. Es un extracto, no el reporte completo del módulo ni un reporte regenerado.

Para repetir las suites desde la raíz del backend:

```sh
./gradlew :expense:test --tests '*JournalEntryValidatorTest' --tests '*RecurrenceScheduleTest' --tests '*StatementMatcherTest' :expense:jacocoTestReport
```

Una ejecución selectiva produce cobertura de esa selección; no reproduce por sí sola los contadores de la ejecución completa. Para ello usar `./gradlew test --continue` con la misma revisión y cambios locales. Los nombres de test permiten enlazar cada caso documental con el XML original; los prefijos CP-JV, CP-RC y CP-SM son identificadores del documento, no renombrados en el código.
