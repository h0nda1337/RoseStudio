"""Check the self-contained Rose Courtyard fixture before compiling the editor."""

from collections import Counter
from math import dist, isclose, isfinite
from pathlib import Path
from xml.etree import ElementTree as ET


PLACE = Path(__file__).resolve().parents[1] / "examples/rosestudio/RoseCourtyard.rbxlx"


def require(ok, message):
    if not ok:
        raise ValueError(message)


def prop(item, name):
    node = item.find(f"Properties/*[@name='{name}']")
    require(node is not None, f"Missing {name} on {item.get('referent')}")
    return node


def child(item, name):
    matches = [node for node in item.findall("Item") if prop(node, "Name").text == name]
    require(len(matches) == 1, f"Expected one child named {name}")
    return matches[0]


def xyz(node):
    values = [float(node.findtext(axis)) for axis in "XYZ"]
    require(all(map(isfinite, values)), "Invalid vector")
    return values


def check_frame(node):
    xyz(node)
    rows = [[float(node.findtext(f"R{i}{j}")) for j in range(3)] for i in range(3)]
    for i, a in enumerate(rows):
        for j, b in enumerate(rows):
            dot = sum(x * y for x, y in zip(a, b))
            require(isclose(dot, float(i == j), abs_tol=1e-5), "Invalid camera or part rotation")
    a, b, c = rows
    cross = [a[i - 2] * b[i - 1] - a[i - 1] * b[i - 2] for i in range(3)]
    require(dist(cross, c) < 1e-5, "Mirrored rotation")


def check(data):
    root = ET.fromstring(data)
    require(root.tag == "roblox" and root.get("version") == "4", "Expected Roblox XML v4")
    items = list(root.iter("Item"))
    refs = {node.get("referent") for node in items}
    require(len(refs) == len(items) and all(refs), "Missing or duplicate referent")
    require(all(node.text in refs for node in root.iter("Ref")), "Broken reference")
    require(not any(node.tag in {"Content", "ContentId", "ProtectedString"} for node in root.iter()),
            "Template must contain only local geometry")
    require(b"://" not in data, "Asset URL in the template")
    counts = Counter(node.get("class") for node in items)
    require(not any(name.endswith("Script") for name in counts), "Executable script in template")
    require(counts["SpawnLocation"] == counts["Camera"] == 1, "Expected one spawn and one camera")
    ws = child(root, "Workspace")
    camera = child(ws, "Camera")
    require(prop(ws, "CurrentCamera").text == camera.get("referent"), "Wrong CurrentCamera")
    require(child(ws, "SpawnLocation").get("class") == "SpawnLocation", "Missing spawn")
    flower = child(child(ws, "Fountain"), "Rose")
    require(child(flower, "Heart").get("class") == "Part", "Missing edit target")
    for node in root.iter("CoordinateFrame"):
        check_frame(node)
    for item in items:
        if item.get("class") in {"Part", "SpawnLocation"}:
            require(prop(item, "Anchored").text == "true", "Unanchored geometry")
            require(min(xyz(prop(item, "size"))) > 0, "Non-positive part size")
            prop(item, "CFrame")
            require(0 <= int(prop(item, "Color3uint8").text) <= 0xFFFFFFFF, "Invalid color")
    return counts


if __name__ == "__main__":
    classes = check(PLACE.read_bytes())
    print(f"{PLACE.name} passed with {classes['Part']} parts, {classes['Model']} models and one spawn")
