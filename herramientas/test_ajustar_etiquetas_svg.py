"""Regression tests for orthogonal SVG labels; run with unittest discovery."""
import tempfile
import unittest
from pathlib import Path
import xml.etree.ElementTree as ET

from ajustar_etiquetas_svg import adjust, Box, text_box, TAG, node_boxes, normalize_endpoint_curves


class OrthogonalLabelsTest(unittest.TestCase):
    def write(self, directory, content):
        path=Path(directory)/"diagram.svg"
        path.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="400px" height="180px">{content}</svg>')
        return path

    def test_repair_keeps_content_paths_and_endpoint_cardinalities(self):
        content='''<g class="entity" id="a"><rect x="20" y="60" width="60" height="50"/><text x="30" y="90" font-size="12" textLength="30">Node A</text></g>
        <g class="entity" id="b"><rect x="300" y="60" width="60" height="50"/><text x="310" y="90" font-size="12" textLength="30">Node B</text></g>
        <g class="link" id="relationship" data-entity-1="a" data-entity-2="b">
        <path id="connector" d="M80,85 L300,85"/><polygon points="300,85,290,81,290,89"/>
        <text x="78" y="90" font-size="12">1</text>
        <text x="295" y="90" font-size="12" textLength="24">0..*</text>
        <text x="140" y="88" font-size="12" textLength="60">association</text></g>'''
        with tempfile.TemporaryDirectory() as directory:
            path=self.write(directory,content);before=ET.parse(path).getroot()
            texts=sorted(t.text for t in before.iter(TAG+"text"))
            original_path=next(before.iter(TAG+"path")).attrib.copy()
            adjust(path);after=ET.parse(path).getroot()
            self.assertEqual(texts,sorted(t.text for t in after.iter(TAG+"text")))
            self.assertEqual(original_path,next(after.iter(TAG+"path")).attrib)
            link_labels=[g for g in after.iter(TAG+"g") if g.get("class")=="link-label"]
            self.assertTrue(all(g.get("data-link-id")=="relationship" for g in link_labels))
            for g in link_labels:
                for text in g.iter(TAG+"text"):
                    center=text_box(text).center
                    if text.text=="1":self.assertLess(center[0],190)
                    if text.text=="0..*":self.assertGreater(center[0],190)
                background=next(g.iter(TAG+"rect"))
                box=Box(*(float(background.get(k)) for k in ("x","y","width","height")))
                self.assertFalse(box.overlaps(Box(290,81,10,8)))
            self.assertEqual(next(before.iter(TAG+"rect")).attrib,next(after.iter(TAG+"rect")).attrib)
            first=path.read_bytes();adjust(path);self.assertEqual(first,path.read_bytes())

    def test_endpoint_curve_jog_preserves_endpoints_markers_and_nodes(self):
        root=ET.fromstring(f'''<svg xmlns="http://www.w3.org/2000/svg"><g class="entity"><rect x="5" y="5" width="10" height="10"/></g><g class="link"><path id="curved" d="M20,25 C20,25 70,30 100,30"/><polygon points="100,30 90,25 90,35"/><path id="straight" d="M20,50 C40,50 70,50 100,50"/></g></svg>''')
        marker=next(root.iter(TAG+"polygon")).attrib.copy()
        node=next(root.iter(TAG+"rect")).attrib.copy()
        self.assertEqual(normalize_endpoint_curves(root),1)
        paths=list(root.iter(TAG+"path"))
        self.assertEqual(paths[0].get("d"),"M20,25 L60,25 L60,30 L100,30")
        self.assertEqual(paths[1].get("d"),"M20,50 C40,50 70,50 100,50")
        self.assertEqual(next(root.iter(TAG+"polygon")).attrib,marker)
        self.assertEqual(next(root.iter(TAG+"rect")).attrib,node)

    def test_arc_radii_are_not_global_node_coordinates(self):
        root=ET.fromstring(f'<svg xmlns="http://www.w3.org/2000/svg"><g class="entity"><path d="M100,80 L200,80 A3,3 0 0 1 203,83 L203,120 L100,120"/></g></svg>')
        boxes=node_boxes(root)
        self.assertEqual(boxes,[Box(100,80,103,40)])

    def test_crossed_container_heading_is_repainted_in_place_once(self):
        with tempfile.TemporaryDirectory() as directory:
            path=self.write(directory,'''<g class="cluster" id="package"><rect x="50" y="20" width="300" height="130"/><text x="150" y="40" font-size="12" textLength="60">Heading</text></g><g class="link" id="edge"><path d="M100,35 L250,35"/></g>''')
            before=next(ET.parse(path).getroot().iter(TAG+"text")).attrib.copy()
            adjust(path);root=ET.parse(path).getroot();texts=list(root.iter(TAG+"text"))
            self.assertEqual(len(texts),1)
            self.assertEqual(texts[0].attrib,before)
            self.assertEqual(texts[0].text,"Heading")
            self.assertTrue(any(g.get("class")=="cluster-title" for g in root.iter(TAG+"g")))

    def test_impossible_placement_fails_without_overwriting_input(self):
        with tempfile.TemporaryDirectory() as directory:
            path=self.write(directory,'''<g class="entity"><rect x="0" y="0" width="400" height="180"/></g><g class="link" id="blocked"><path d="M20,80 L380,80"/><text x="100" y="85" font-size="12" textLength="60">blocked</text></g>''')
            original=path.read_bytes()
            with self.assertRaises(ValueError):adjust(path)
            self.assertEqual(path.read_bytes(),original)


if __name__=="__main__":unittest.main()
