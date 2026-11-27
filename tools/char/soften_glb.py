"""Bane hue .glb ke vertex rang mein baked chhaanv (AO) aur laali ko halka karta hai - model dobara
banaye bina (jaise squeezy_man.glb, jisme haath ka kiya sudhaar hai). Mota hone par purani chhaanv
pet par kaali lakeer / dhabbe na bane (Rahul, Nov 2026).

  python3 tools/char/soften_glb.py <in.glb> <out.glb> [skin_k=0.45] [cloth_k=0.6]

Skin: har vertex rang = base * (rang/base)^k  (base = skin ka saaf rang; k<1 -> gehrai kam)
Cloth: alag-alag rang (laal, safed, neela...) hain, isliye har vertex ko apne hi rang ke saaf
       roop ki taraf: rang^k_lift (andhera zyada uthta hai, roshni kam)
"""
import json, struct, sys
import numpy as np

src, dst = sys.argv[1], sys.argv[2]
SKIN_K = float(sys.argv[3]) if len(sys.argv) > 3 else 0.45
CLOTH_K = float(sys.argv[4]) if len(sys.argv) > 4 else 0.6

data = bytearray(open(src, "rb").read())
jlen = struct.unpack("<I", data[12:16])[0]
j = json.loads(bytes(data[20:20 + jlen]))
bin_start = 20 + jlen + 8                     # BIN chunk ka data

for mesh in j["meshes"]:
    for pr in mesh["primitives"]:
        mat = j["materials"][pr["material"]]["name"]
        if mat not in ("Skin", "Cloth"):
            continue
        acc = j["accessors"][pr["attributes"]["COLOR_0"]]
        assert acc["componentType"] == 5126 and acc["type"] == "VEC4"
        bv = j["bufferViews"][acc["bufferView"]]
        off = bin_start + bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
        n = acc["count"]
        C = np.frombuffer(bytes(data[off:off + n * 16]), np.float32).reshape(n, 4).copy()
        rgb = np.clip(C[:, :3], 1e-4, 1.0)
        if mat == "Skin":
            base = np.percentile(rgb, 92, axis=0)          # saaf skin (bina chhaanv/laali)
            ratio = np.clip(rgb / base, 0.0, 1.15)
            C[:, :3] = base * ratio ** SKIN_K
        else:
            peak = rgb.max(1, keepdims=True)
            C[:, :3] = rgb / peak * peak ** CLOTH_K        # rang (hue) same, andhera kam
        data[off:off + n * 16] = C.astype(np.float32).tobytes()
        print(f"{mat}: {n} rang halke kiye")

open(dst, "wb").write(bytes(data))
print("wrote", dst)
