"""로고 매핑(<이름>.logos.json)을 다룬다.

prepare <그림.json> <매핑.json> <out.json>          로고를 넣을 상자의 기본 아이콘을 끈다
apply <in.svg> <매핑.json> <out.svg> <로고폴더>...   컬러 로고를 넣고 글자가 상자를 넘는지 검사한다
"""
import base64
import json
import sys
import unicodedata
import xml.etree.ElementTree as ET
from pathlib import Path

SVG = "{http://www.w3.org/2000/svg}"
SIZE, LEFT, TEXT_X, RIGHT = 30, 9, 46, 6  # 로고 크기, 로고 왼쪽 여백, 글자 시작, 글자 오른쪽 여백


def fail(errors):
    sys.exit("\n".join(f"- {e}" for e in errors))


def find_logo(name, dirs):
    file = name if name.endswith(".png") else f"{name}.png"
    for d in dirs:
        if (Path(d) / file).is_file():
            return Path(d) / file
    key = Path(name).stem.replace("-", "")
    near = sorted({str(p.relative_to(d))[:-4] for d in dirs[1:] for p in Path(d).rglob("*.png") if key in p.stem.replace("-", "")})
    raise LookupError(f"로고 없음: {name}" + (f" (비슷한 이름: {', '.join(near[:6])})" if near else ""))


def text_width(text, size):
    """Archify 고정폭 글꼴 기준 실측 근사: 한글 0.87em, 그 밖 0.6em."""
    return sum(0.87 if unicodedata.east_asian_width(c) in "WF" else 0.6 for c in text) * size


def prepare(src, mapping, out):
    d = json.loads(Path(src).read_text())
    logos = json.loads(Path(mapping).read_text())
    if d["diagram_type"] != "architecture":
        fail([f"로고는 architecture 그림에만 넣는다(지금 {d['diagram_type']}). {mapping}을 지운다"])
    unknown = set(logos) - {c["id"] for c in d["components"]}
    if unknown:
        fail([f"매핑에 있는 id가 그림에 없음: {', '.join(sorted(unknown))}"])
    for c in d["components"]:
        if c["id"] in logos:
            c["icon"] = "none"
            c.pop("brand", None)
    Path(out).write_text(json.dumps(d, ensure_ascii=False))


def apply(src, mapping, out, *dirs):
    logos = json.loads(Path(mapping).read_text())
    ET.register_namespace("", "http://www.w3.org/2000/svg")
    ET.register_namespace("xlink", "http://www.w3.org/1999/xlink")
    tree = ET.parse(src)
    done, errors = set(), []
    for g in tree.iter(f"{SVG}g"):
        node = g.get("data-node-id")
        if node not in logos or g.get("id") != f"node-{node}":
            continue
        rect = g.find(f"{SVG}rect")
        x, y, w, h = (float(rect.get(k)) for k in ("x", "y", "width", "height"))
        for child in list(g):
            if child.get("data-semantic-sigil") or child.get("data-brand-mark"):
                g.remove(child)
            elif child.tag == f"{SVG}text":
                child.set("x", str(x + TEXT_X))
                child.set("text-anchor", "start")
                text = "".join(child.itertext())
                need = TEXT_X + text_width(text, float(child.get("font-size"))) + RIGHT
                if need > w:
                    errors.append(f'{node}: "{text}"가 상자를 넘음. 폭을 {round(need + 0.5)} 이상으로 늘리거나 글자를 줄인다(지금 {w:g})')
        try:
            data = base64.b64encode(find_logo(logos[node], dirs).read_bytes()).decode()
        except LookupError as e:
            errors.append(f"{node}: {e}")
            continue
        g.append(ET.Element(f"{SVG}image", {
            "x": str(x + LEFT), "y": str(y + (h - SIZE) / 2), "width": str(SIZE), "height": str(SIZE),
            "href": f"data:image/png;base64,{data}"}))
        done.add(node)
    if not errors and done != set(logos):
        errors.append(f"SVG에서 상자를 찾지 못함: {', '.join(sorted(set(logos) - done))}")
    if errors:
        fail(errors)
    tree.write(out, encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    {"prepare": prepare, "apply": apply}[sys.argv[1]](*sys.argv[2:])
