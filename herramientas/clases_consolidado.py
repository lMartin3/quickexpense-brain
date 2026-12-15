#!/usr/bin/env python3
"""Genera el diagrama de clases consolidado a partir de las vistas de 10.7.2.

Une todas las vistas clases-*.puml que usa «10.7.2 Diagrama de clases.md», en el orden en que aparecen ahí, en
documentacion/imagenes/diagramas/clases-consolidado.puml:

- Cada clase aparece una sola vez. Si varias vistas la declaran, se conserva la declaración con más miembros (la que
  no es una «referencia» a otra vista).
- Los alias de cada vista (por ejemplo, «CH» para CommandHandler<C>) se reemplazan por un nombre común.
- Las relaciones se unen sin repetir. Se quitan las indicaciones de dirección (up, down, ...) y los enlaces ocultos,
  que solo ordenan cada vista.
- No se incluyen las notas: explican cada vista y en el consolidado no tienen dónde ubicarse con claridad. Tampoco
  el estereotipo «referencia», que remite a otra vista.

Uso:
  herramientas/clases_consolidado.py      escribe el .puml; después, herramientas/diagramas.sh clases-consolidado
"""

import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DIR = RAIZ / "documentacion" / "imagenes" / "diagramas"
PUNTO = RAIZ / "documentacion" / "10 - Solución Tecnológica" / "10.7.2 Diagrama de clases.md"
SALIDA = DIR / "clases-consolidado.puml"

DECL = re.compile(
    r'^(?P<tipo>abstract class|class|interface|enum)\s+'
    r'(?P<nombre>"[^"]+"|[\w.]+)'
    r'(?:\s+as\s+(?P<alias>\w+))?'
    r'(?P<resto>[^{]*?)\s*(?P<llave>\{)?\s*(?P<cierre>\})?\s*$'
)
EXTREMO = r'("[^"]+"|[\w.]+)'
RELACION = re.compile(
    rf'^{EXTREMO}\s*(?P<m1>"[^"]*")?\s*(?P<flecha>[-.*o<|]+(?:\[[^\]]*\])?(?:up|down|left|right)?[-.*o>|]*)'
    rf'\s*(?P<m2>"[^"]*")?\s*{EXTREMO}\s*(?::\s*(?P<etiqueta>.*))?$'
)


def vistas():
    """Las vistas de 10.7.2, en el orden del punto."""
    texto = PUNTO.read_text(encoding="utf-8")
    vistas, vistos = [], set()
    for nombre in re.findall(r"diagramas/(clases-[\w-]+)\.svg", texto):
        if nombre != "clases-consolidado" and nombre not in vistos:
            vistos.add(nombre)
            vistas.append(DIR / f"{nombre}.puml")
    return vistas


def clave(nombre):
    """Nombre común de una clase: sin comillas ni parámetros de tipo."""
    return re.sub(r"<.*>", "", nombre.strip('"')).strip()


def flecha_sin_direccion(flecha):
    return re.sub(r"(up|down|left|right)", "", flecha)


def leer(vista):
    """Declaraciones y relaciones de una vista."""
    declaraciones, relaciones, alias = [], [], {}
    lineas = vista.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lineas):
        linea = lineas[i].rstrip()
        i += 1
        if linea.startswith("note"):
            # Nota de varias líneas hasta «end note», o de una sola línea con «:»
            if ":" not in linea.split(" of ")[-1] or linea.rstrip().endswith("note"):
                while i < len(lineas) and not lineas[i].strip().startswith("end note"):
                    i += 1
                i += 1
            continue
        m = DECL.match(linea)
        if m:
            cuerpo = []
            if m.group("llave") and not m.group("cierre"):
                while i < len(lineas) and lineas[i].strip() != "}":
                    cuerpo.append(lineas[i].rstrip())
                    i += 1
                i += 1
            nombre = m.group("nombre")
            if m.group("alias"):
                alias[m.group("alias")] = clave(nombre)
            declaraciones.append({
                "tipo": m.group("tipo"),
                "nombre": nombre,
                "clave": clave(nombre),
                "resto": m.group("resto").strip(),
                "cuerpo": cuerpo,
            })
            continue
        m = RELACION.match(linea)
        if m and "hidden" not in m.group("flecha"):
            relaciones.append(m)
    resueltas = []
    for m in relaciones:
        a, b = (alias.get(x, clave(x)) for x in (m.group(1), m.group(5)))
        resueltas.append((a, m.group("m1") or "", flecha_sin_direccion(m.group("flecha")), m.group("m2") or "", b,
                          (m.group("etiqueta") or "").strip()))
    return declaraciones, resueltas


def es_referencia(d):
    return "referencia" in d["resto"]


def main():
    clases, orden, relaciones, vistas_leidas = {}, [], [], []
    for vista in vistas():
        declaraciones, rel = leer(vista)
        vistas_leidas.append(vista.stem)
        for d in declaraciones:
            actual = clases.get(d["clave"])
            if actual is None:
                orden.append(d["clave"])
            # Gana la declaración completa sobre la «referencia», y la de más miembros entre las completas
            if actual is None or (es_referencia(actual) and not es_referencia(d)) or (
                    es_referencia(actual) == es_referencia(d) and len(d["cuerpo"]) > len(actual["cuerpo"])):
                clases[d["clave"]] = d
        for r in rel:
            if r not in relaciones:
                relaciones.append(r)

    ids = {}
    salida = [
        "@startuml clases-consolidado",
        "' Generado por herramientas/clases_consolidado.py a partir de las vistas de 10.7.2. No editar a mano.",
        "' Vistas: " + ", ".join(vistas_leidas),
        "!include _estilo.iuml",
        "skinparam linetype ortho",
        # De izquierda a derecha queda casi cuadrado; de arriba abajo, una franja muy ancha
        "left to right direction",
        "hide empty attributes",
        "hide empty methods",
        "skinparam classAttributeIconSize 0",
        "title Diagrama de clases consolidado de la solución",
    ]
    for n, k in enumerate(orden, start=1):
        d = clases[k]
        ids[k] = f"C{n}"
        nombre = d["nombre"] if d["nombre"].startswith('"') else f'"{d["nombre"]}"'
        # «referencia» indica que la clase se detalla en otra vista; en el consolidado no hay otra vista
        resto = re.sub(r"<<\s*referencia\s*>>", "", d["resto"]).strip()
        resto = f" {resto}" if resto else ""
        if d["cuerpo"]:
            salida.append(f'{d["tipo"]} {nombre} as {ids[k]}{resto} {{')
            salida.extend(d["cuerpo"])
            salida.append("}")
        else:
            salida.append(f'{d["tipo"]} {nombre} as {ids[k]}{resto}')
    faltantes = set()
    for a, m1, flecha, m2, b, etiqueta in relaciones:
        if a not in ids or b not in ids:
            faltantes.update(x for x in (a, b) if x not in ids)
            continue
        partes = [ids[a], m1, flecha, m2, ids[b]]
        linea = " ".join(p for p in partes if p)
        salida.append(linea + (f" : {etiqueta}" if etiqueta else ""))
    salida.append("@enduml")
    SALIDA.write_text("\n".join(salida) + "\n", encoding="utf-8")
    print(f"{SALIDA.relative_to(RAIZ)}: {len(orden)} clases, {len(relaciones)} relaciones, {len(vistas_leidas)} vistas")
    if faltantes:
        raise SystemExit(f"Relaciones con clases no declaradas: {', '.join(sorted(faltantes))}")


if __name__ == "__main__":
    main()
