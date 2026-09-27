"""Extract editable SVG assets from the supplied design, without browser execution.

Run: python3 tools/export_reference_art.py
Generated files are deterministic; the original HTML/PDF and legacy PNGs stay intact.
"""
import base64
import gzip
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "reference"


def script_data(source, kind):
    return json.loads(re.search(r'<script type="__bundler/' + kind + r'">(.*?)</script>', source, re.S).group(1))


def main():
    manifest = script_data((ROOT / "Little Laundry — Tactile Puzzle.html").read_text(encoding="utf-8"), "manifest")
    OUT.mkdir(parents=True, exist_ok=True)

    def svgs(key):
        entry = manifest[key]
        source = gzip.decompress(base64.b64decode(entry["data"])).decode("utf-8")
        return re.findall(r'<svg\b.*?</svg>', script_data(source, "template"), re.S)

    def export(name, svg, values=None, shared="", box=None):
        for key, value in (values or {}).items():
            svg = svg.replace("{{" + key + "}}", value)
        assert "{{" not in svg, "Unresolved template: " + name
        for source, target in {"view-box": "viewBox", "pattern-units": "patternUnits", "std-deviation": "stdDeviation", "base-frequency": "baseFrequency", "num-octaves": "numOctaves", "x-channel-selector": "xChannelSelector", "y-channel-selector": "yChannelSelector"}.items():
            svg = svg.replace("sc-camel-" + source, target)
        # Godot's SVG renderer does not support browser filters or text layout.
        # Keep shapes, gradients and patterns; labels remain localized Godot controls.
        if name in ["shirt", "silk", "wool", "tshirt", "jeans"]:
            # Browser-blurred highlights become hard bars when filters are ignored.
            # Omit just these decorative strokes; keep silhouette and seam details.
            svg = re.sub(r'<path\b(?=[^>]*\bfilter=)[^>]*>.*?</path>', '', svg, flags=re.S)
        svg = re.sub(r'<filter\b.*?</filter>', '', svg, flags=re.S)
        svg = re.sub(r'\s(?:style|filter|aria-label|aria-hidden)="[^"]*"', '', svg)
        svg = re.sub(r'<text\b.*?</text>', '', svg, flags=re.S)
        svg = svg.replace('<svg ', '<svg xmlns="http://www.w3.org/2000/svg" ', 1)
        if shared:
            svg = svg.replace('>', '>' + shared, 1)
        if box:
            svg = re.sub(r'viewBox="[^"]*"', 'viewBox="' + box + '"', svg, count=1)
            width, height = map(float, box.split()[2:])
        else:
            width = float(re.search(r'width="([0-9.]+)"', svg).group(1))
            height = float(re.search(r'height="([0-9.]+)"', svg).group(1))
        svg = re.sub(r'width="[0-9.]+"', 'width="%d"' % (width * 4), svg, count=1)
        svg = re.sub(r'height="[0-9.]+"', 'height="%d"' % (height * 4), svg, count=1)
        (OUT / (name + ".svg")).write_text(svg + "\n", encoding="utf-8")

    garments = [
        ("shirt", "71143c1b-9319-408d-a72b-319f791d7e0b", "#FFFDF5"),
        ("silk", "7aa97997-a88e-4457-8ec6-3ecd00acd4fe", "#F6D1BF"),
        ("wool", "2e2a4038-9dfc-4ed9-ba6d-a7faed9d47f7", "#849879"),
        ("tshirt", "c52e478d-b1b0-4420-8367-2155dae6b101", "#EE998B"),
        ("jeans", "a14851e6-854e-4748-a99b-c8f752027f2b", "#7998BE"),
    ]
    for name, key, color in garments:
        export(name, svgs(key)[0], {"renk": color, "stripeOp": "0", "flowerOp": "0"})
    for key, names in [
        ("3ce8a2cf-415c-4852-b619-3a955086706a", ["coffee", "wine", "grass", "oil", "ink", "mud", "sweat", "rust"]),
        ("bebf45b7-4b8e-4c03-8c9c-d958fdfc87b9", ["salt", "baking_soda", "vinegar", "lemon", "liquid_soap", "talc", "alcohol", "glycerin", "oxygen_bleach", "gall_soap"]),
    ]:
        pieces = svgs(key)
        shared = re.search(r'<defs>.*?</defs>', pieces[0], re.S).group(0)
        shared = re.sub(r'<filter\b.*?</filter>', '', shared, flags=re.S)
        prefix = "stain_" if key.startswith("3ce") else "product_"
        assert len(pieces) - 1 == len(names)
        for name, svg in zip(names, pieces[1:]):
            export(prefix + name, svg, shared=shared)
    # Isolate the machine body, omitting the room, baked timer and touch cue.
    machine = svgs("77b300e4-aa83-4a9e-b85c-ecca348556db")[0]
    defs = re.search(r'<defs>.*?</defs>', machine, re.S).group(0)
    body = machine[machine.index('<g filter="url(#y-sh)"><rect x="34"'):]
    body = re.sub(r'<g transform="translate\((?:64 108|270 70|300 118|336 262)[^\"]*".*?</g>', '', body, flags=re.S)
    export("washer", '<svg width="390" height="844" viewBox="0 0 390 844">' + defs + body, box="20 145 350 490")
    baskets = svgs("10e4332f-03a1-43db-8975-53559f7c71ba")[1]
    for name, y in [("white", 110), ("colored", 322), ("dark", 534)]:
        export("basket_" + name, baskets, box="28 %d 334 172" % y)
    print("Exported %d reference SVG assets" % len(list(OUT.glob("*.svg"))))


if __name__ == "__main__":
    main()
