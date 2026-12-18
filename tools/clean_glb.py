import json, struct, sys
src_dir, out = sys.argv[1], sys.argv[2]
g = json.load(open(f"{src_dir}/Superhero_Male_FullBody.gltf"))
binb = open(f"{src_dir}/Superhero_Male_FullBody.bin", "rb").read()
for n in g["nodes"]:
    if n.get("name") in ("Eyes", "Eyebrows"):
        n.pop("mesh", None); n.pop("skin", None)
for k in ("materials", "textures", "images", "samplers"):
    g.pop(k, None)
for m in g["meshes"]:
    for p in m["primitives"]:
        p.pop("material", None)
        for a in [a for a in p["attributes"] if a.startswith(("TEXCOORD_1", "TEXCOORD_2", "TEXCOORD_3", "COLOR_"))]:
            p["attributes"].pop(a)
g["buffers"] = [{"byteLength": len(binb)}]
js = json.dumps(g, separators=(",", ":")).encode()
js += b" " * (-len(js) % 4)
binb += b"\0" * (-len(binb) % 4)
with open(out, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(binb)))
    f.write(struct.pack("<II", len(js), 0x4E4F534A)); f.write(js)
    f.write(struct.pack("<II", len(binb), 0x004E4942)); f.write(binb)
