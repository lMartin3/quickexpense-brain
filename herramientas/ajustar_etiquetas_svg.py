#!/usr/bin/env python3
"""Reserve readable space for PlantUML labels on orthogonal relationships.

Only relationship text is relocated. Nodes, arrowheads and source semantics stay
unchanged. Non-axis-aligned cubic endpoint compensations emitted by PlantUML are
converted to orthogonal jogs within their original bounds, preserving endpoints.
The final overlay keeps each label's relationship identifier.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass
import math
from pathlib import Path
import re
import xml.etree.ElementTree as ET

NS = "http://www.w3.org/2000/svg"
TAG = "{" + NS + "}"
ET.register_namespace("", NS)
CARDINALITY = re.compile(r"^(?:\d+(?:\.\.(?:\d+|\*))?|\*)$")
PATH_COMMAND = re.compile(r"([MLCQ])([^A-Za-z]*)")
COORD = re.compile(r"(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)")


@dataclass(frozen=True)
class Box:
    x: float
    y: float
    w: float
    h: float

    def padded(self, gap: float) -> "Box":
        return Box(self.x-gap, self.y-gap, self.w+2*gap, self.h+2*gap)

    @property
    def center(self) -> tuple[float, float]:
        return self.x+self.w/2, self.y+self.h/2

    def overlaps(self, other: "Box") -> bool:
        return (min(self.x+self.w, other.x+other.w) > max(self.x, other.x)
                and min(self.y+self.h, other.y+other.h) > max(self.y, other.y))


def text_box(text: ET.Element) -> Box:
    size = float(text.get("font-size", "12"))
    return Box(float(text.get("x", "0")), float(text.get("y", "0"))-size,
               float(text.get("textLength", str(len("".join(text.itertext()))*size*0.65))), size+2)


def union(boxes: list[Box]) -> Box:
    x = min(b.x for b in boxes)
    y = min(b.y for b in boxes)
    return Box(x, y, max(b.x+b.w for b in boxes)-x, max(b.y+b.h for b in boxes)-y)


def segment_points(link: ET.Element) -> list[tuple[tuple[float,float],tuple[float,float]]]:
    result = []
    for path in link.iter(TAG+"path"):
        points = [tuple(map(float, p)) for p in COORD.findall(path.get("d", ""))]
        for a, b in zip(points, points[1:]):
            if a != b and (a[0] == b[0] or a[1] == b[1]):
                result.append((a,b))
    return result


def hits_segment(box: Box, a: tuple[float,float], b: tuple[float,float]) -> bool:
    if a[0] == b[0]:
        return box.x < a[0] < box.x+box.w and max(min(a[1],b[1]),box.y) < min(max(a[1],b[1]),box.y+box.h)
    return box.y < a[1] < box.y+box.h and max(min(a[0],b[0]),box.x) < min(max(a[0],b[0]),box.x+box.w)


def node_boxes(root: ET.Element) -> list[Box]:
    result = []
    for group in root.iter(TAG+"g"):
        if group.get("class") != "entity":
            continue
        # Cluster/container rectangles deliberately excluded: labels may occupy
        # whitespace within a package, but never a class/table/component itself.
        for shape in group:
            if shape.tag == TAG+"rect":
                result.append(Box(*(float(shape.get(k,"0")) for k in ("x","y","width","height"))))
            elif shape.tag in (TAG+"path", TAG+"polygon"):
                raw = shape.get("points", "") if shape.tag == TAG+"polygon" else " ".join(values for _,values in PATH_COMMAND.findall(shape.get("d", "")))
                points = [tuple(map(float,p)) for p in COORD.findall(raw)]
                if points:
                    xs,ys=zip(*points)
                    result.append(Box(min(xs),min(ys),max(xs)-min(xs),max(ys)-min(ys)))
            elif shape.tag in (TAG+"ellipse", TAG+"circle"):
                rx = float(shape.get("rx",shape.get("r","0")))
                ry = float(shape.get("ry",shape.get("r","0")))
                result.append(Box(float(shape.get("cx","0"))-rx,float(shape.get("cy","0"))-ry,rx*2,ry*2))
    return result


def candidates(original: Box, segments, width: float, height: float, cardinal: bool):
    """Search near the original position and adjacent to this relationship only."""
    cx,cy = original.center
    options = {(original.x,original.y)}
    limit = 110 if cardinal else 190
    for a,b in segments:
        if a[0] == b[0]:
            py = min(max(cy,min(a[1],b[1])),max(a[1],b[1]))
            for along in (0,-12,12,-24,24,-40,40,-64,64):
                y = min(max(py+along,min(a[1],b[1])),max(a[1],b[1]))-original.h/2
                for gap in (5,12,22,36,54,78):
                    options.add((a[0]+gap,y));options.add((a[0]-gap-original.w,y))
        else:
            px = min(max(cx,min(a[0],b[0])),max(a[0],b[0]))
            for along in (0,-12,12,-24,24,-40,40,-64,64):
                x = min(max(px+along,min(a[0],b[0])),max(a[0],b[0]))-original.w/2
                for gap in (5,12,22,36,54,78):
                    options.add((x,a[1]-gap-original.h));options.add((x,a[1]+gap))
    endpoint = opposite = None
    if cardinal and segments:
        ends=(segments[0][0],segments[-1][1])
        endpoint=min(ends,key=lambda point:math.dist(point,original.center))
        opposite=ends[1] if endpoint == ends[0] else ends[0]
    for x,y in options:
        b=Box(x,y,original.w,original.h)
        if endpoint is not None and endpoint != opposite:
            if math.dist(b.center,endpoint) > max(65,math.dist(original.center,endpoint)+25):
                continue
            if math.dist(b.center,endpoint) > math.dist(b.center,opposite):
                continue
        displacement=math.dist(b.center, original.center)
        if displacement <= limit and x >= 3 and y >= 3 and x+b.w <= width-3 and y+b.h <= height-3:
            yield displacement, b


def normalize_endpoint_curves(root: ET.Element) -> int:
    """Replace only non-axis cubic compensations; retain exact link endpoints."""
    changed_paths = 0
    for link in root.iter(TAG+"g"):
        if link.get("class") != "link":
            continue
        for path in link.iter(TAG+"path"):
            current = None
            chunks = []
            changed = False
            for match in re.finditer(r"([A-Za-z])([^A-Za-z]*)", path.get("d", "")):
                command, raw = match.groups()
                points = [tuple(map(float,p)) for p in COORD.findall(raw)]
                if command == "C" and current is not None and len(points) == 3:
                    all_points = [current]+points
                    axis_aligned = (all(abs(p[0]-current[0]) < 0.01 for p in all_points)
                                    or all(abs(p[1]-current[1]) < 0.01 for p in all_points))
                    if not axis_aligned:
                        end = points[-1]
                        if abs(end[0]-current[0]) >= abs(end[1]-current[1]):
                            middle = (current[0]+end[0])/2
                            jog = [(middle,current[1]),(middle,end[1]),end]
                        else:
                            middle = (current[1]+end[1])/2
                            jog = [(current[0],middle),(end[0],middle),end]
                        chunks.extend(f"L{x:g},{y:g}" for x,y in jog)
                        current = end
                        changed = True
                        continue
                chunks.append(match.group(0).strip())
                if points:
                    current = points[-1]
            if changed:
                path.set("d", " ".join(chunks))
                changed_paths += 1
    return changed_paths


def adjust(path: Path) -> dict:
    tree=ET.parse(path);root=tree.getroot()
    if root.get("data-orthogonal-labels-adjusted") == "1":
        return {"file":str(path),"moved":0,"already_adjusted":True}
    normalized_paths = normalize_endpoint_curves(root)
    width=float(root.get("width","0").removesuffix("px"))
    height=float(root.get("height","0").removesuffix("px"))
    links=[g for g in root.iter(TAG+"g") if g.get("class")=="link"]
    linktexts={id(t) for g in links for t in g.iter(TAG+"text")}
    fixed=[text_box(t).padded(2) for t in root.iter(TAG+"text") if id(t) not in linktexts]
    shapes=node_boxes(root)
    allsegments=[s for g in links for s in segment_points(g)]
    # Arrowheads/composition diamonds remain visible and in their original place.
    for link in links:
        for polygon in link.iter(TAG+"polygon"):
            points=[tuple(map(float,p)) for p in COORD.findall(polygon.get("points",""))]
            if points:
                xs,ys=zip(*points)
                shapes.append(Box(min(xs),min(ys),max(xs)-min(xs),max(ys)-min(ys)))
    labels=[]
    for link in links:
        texts=list(link.iter(TAG+"text"))
        roles=[t for t in texts if not CARDINALITY.fullmatch("".join(t.itertext()).strip())]
        groups=([roles] if roles else [])+[[t] for t in texts if t not in roles]
        for group in groups:
            labels.append((link,group,union([text_box(t) for t in group]),group != roles))
    # Larger captions first. Pending label boxes remain obstacles so relocating
    # one label cannot make a previously readable neighbour unreadable.
    labels.sort(key=lambda item: (-item[2].w*item[2].h, item[0].get("id","")))
    pending=[box.padded(2) for _,_,box,_ in labels]
    placed=[];decisions=[];failures=[]
    for i,(link,texts,original,cardinal) in enumerate(labels):
        ownsegments=segment_points(link)
        obstacles=fixed+shapes+placed+[b for j,b in enumerate(pending) if j>i]
        def free(box):
            return not any(box.padded(2).overlaps(o) for o in obstacles)
        # A backing protects legible labels from relationship strokes. Move only
        # labels overlapping another label/node, or crossing a node caption.
        collision=not free(original) or any(hits_segment(original.padded(2),a,b) for a,b in allsegments)
        chosen=original
        if collision:
            choices=[]
            for distance,box in candidates(original,ownsegments,width,height,cardinal):
                if free(box):
                    crossings=sum(hits_segment(box.padded(2),a,b) for a,b in allsegments)
                    choices.append((distance+crossings*1000,box.x,box.y,box))
            if choices:
                chosen=min(choices,key=lambda item:item[:3])[3]
            elif not free(original):
                failures.append({"link":link.get("id"),"text":["".join(t.itertext()) for t in texts]})
        placed.append(chosen.padded(2));decisions.append((link,texts,original,chosen))
    if failures:
        raise ValueError(f"No readable position in {path.name}: {failures}")
    overlay=ET.Element(TAG+"g",{"class":"orthogonal-link-labels"})
    moved=0
    for link,texts,old,new in decisions:
        delta_x,delta_y=new.x-old.x,new.y-old.y
        moved += bool(delta_x or delta_y)
        attrs={"class":"link-label","data-link-id":link.get("id","")}
        for key in ("data-entity-1","data-entity-2","data-link-type"):
            if key in link.attrib:attrs[key]=link.attrib[key]
        group=ET.SubElement(overlay,TAG+"g",attrs)
        # White background separates strokes from labels without hiding nodes;
        # collision checks above forbid a label/backing from covering a node.
        ET.SubElement(group,TAG+"rect",{"class":"label-background","x":f"{new.x-2:.3f}","y":f"{new.y-1:.3f}","width":f"{new.w+4:.3f}","height":f"{new.h+2:.3f}","fill":"white","stroke":"none"})
        for text in texts:
            # PlantUML currently emits text directly below g.link. Keep removal
            # defensive for linked spans in future versions.
            parent=next(e for e in link.iter() if text in list(e))
            parent.remove(text)
            text.set("x",f"{float(text.get('x','0'))+delta_x:.3f}")
            text.set("y",f"{float(text.get('y','0'))+delta_y:.3f}")
            group.append(text)
    # Nested package/container headings are frozen at their PlantUML position.
    # Repaint only headings crossed by an edge, never class members/node bodies.
    for cluster in root.iter(TAG+"g"):
        if cluster.get("class") != "cluster":
            continue
        for text in list(cluster):
            if text.tag != TAG+"text":
                continue
            box=text_box(text)
            if not any(hits_segment(box,a,b) for a,b in allsegments):
                continue
            marker_boxes=[]
            for link in links:
                for marker in link.iter(TAG+"polygon"):
                    points=[tuple(map(float,p)) for p in COORD.findall(marker.get("points",""))]
                    if points:
                        xs,ys=zip(*points);marker_boxes.append(Box(min(xs),min(ys),max(xs)-min(xs),max(ys)-min(ys)))
            if any(box.padded(2).overlaps(marker) for marker in marker_boxes):
                raise ValueError(f"Container heading obscures an arrowhead in {path.name}: {text.text}")
            group=ET.SubElement(overlay,TAG+"g",{"class":"cluster-title","data-cluster-id":cluster.get("id","")})
            ET.SubElement(group,TAG+"rect",{"class":"label-background","x":f"{box.x-2:.3f}","y":f"{box.y-1:.3f}","width":f"{box.w+4:.3f}","height":f"{box.h+2:.3f}","fill":"white","stroke":"none"})
            cluster.remove(text);group.append(text)
    root.append(overlay);root.set("data-orthogonal-labels-adjusted","1")
    tree.write(path,encoding="utf-8",xml_declaration=False)
    return {"file":str(path),"moved":moved,"labels":len(labels),"normalized_paths":normalized_paths}


def main() -> None:
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("svg",type=Path)
    args=parser.parse_args()
    result=adjust(args.svg)
    print(f"Etiquetas ortogonales: {result['moved']} reubicadas; "
          f"{result.get('normalized_paths',0)} compensaciones corregidas en {args.svg.name}")


if __name__ == "__main__":
    main()
