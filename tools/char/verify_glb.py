"""Independent GLB reader: re-poses the exported file using only glTF data, and renders it."""
import json, struct, sys
import numpy as np
from render import render, grid

path = sys.argv[1]
out = sys.argv[2]
shots = sys.argv[3:]  # anim:t:fat
raw = open(path, "rb").read()
magic, ver, ln = struct.unpack("<III", raw[:12])
assert magic == 0x46546C67 and ver == 2 and ln == len(raw)
jl, jt = struct.unpack("<II", raw[12:20])
gl = json.loads(raw[20:20 + jl])
bl, bt = struct.unpack("<II", raw[20 + jl:28 + jl])
B = raw[28 + jl:28 + jl + bl]
CT = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def acc(i):
    a = gl["accessors"][i]
    v = gl["bufferViews"][a["bufferView"]]
    dt = CT[a["componentType"]]
    n = NC[a["type"]]
    arr = np.frombuffer(B, dt, a["count"] * n, v["byteOffset"] + a.get("byteOffset", 0))
    if "min" in a:
        assert np.allclose(arr.reshape(-1, n).min(0), a["min"], atol=1e-5), "min mismatch"
    return arr.reshape(a["count"], n) if n > 1 else arr


def quat_mat(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


nodes = gl["nodes"]
parent = {}
for i, n in enumerate(nodes):
    for c in n.get("children", []):
        parent[c] = i
names = [a["name"] for a in gl["animations"]]
print("animations:", names)
print("materials:", [m["name"] for m in gl["materials"]], "targets:", gl["meshes"][0]["extras"]["targetNames"])
skin = gl["skins"][0]
IBM = acc(skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
mesh = gl["meshes"][0]
ROUGH = {m["name"]: m["pbrMetallicRoughness"]["roughnessFactor"] for m in gl["materials"]}
ims = []
for shot in shots:
    an, t, fat = shot.split(":")
    t, fat = float(t), float(fat)
    TRS = [dict(t=np.array(n.get("translation", [0, 0, 0]), float), r=np.array(n.get("rotation", [0, 0, 0, 1]), float),
                s=np.array(n.get("scale", [1, 1, 1]), float)) for n in nodes]
    A = gl["animations"][names.index(an)]
    for ch in A["channels"]:
        smp = A["samplers"][ch["sampler"]]
        ti, vo = acc(smp["input"]), acc(smp["output"])
        tt = t * ti[-1]
        k = np.searchsorted(ti, tt).clip(1, len(ti) - 1)
        wgt = (tt - ti[k - 1]) / max(ti[k] - ti[k - 1], 1e-9)
        v = vo[k - 1] * (1 - wgt) + vo[k] * wgt
        if ch["target"]["path"] == "rotation":
            v = v / np.linalg.norm(v)
        TRS[ch["target"]["node"]][{"rotation": "r", "translation": "t", "scale": "s"}[ch["target"]["path"]]] = v

    def glob(i):
        M = np.eye(4)
        M[:3, :3] = quat_mat(TRS[i]["r"]) @ np.diag(TRS[i]["s"])
        M[:3, 3] = TRS[i]["t"]
        return glob(parent[i]) @ M if i in parent else M
    JM = np.array([glob(j) @ IBM[k] for k, j in enumerate(skin["joints"])])
    items = []
    for pr in mesh["primitives"]:
        at = pr["attributes"]
        V = acc(at["POSITION"]).astype(float).copy()
        N = acc(at["NORMAL"]).astype(float).copy()
        tw = {"fat": fat, "blink": 0, "mouth_open": 0, "brows_up": 0}
        for tn, tg in zip(mesh["extras"]["targetNames"], pr["targets"]):
            V += tw[tn] * acc(tg["POSITION"])
            N += tw[tn] * acc(tg["NORMAL"])
        Jt = acc(at["JOINTS_0"]).astype(int)
        Wt = acc(at["WEIGHTS_0"])
        M = (JM[Jt] * Wt[..., None, None]).sum(1)
        V = np.einsum("nij,nj->ni", M[:, :3, :3], V) + M[:, :3, 3]
        N = np.einsum("nij,nj->ni", M[:, :3, :3], N)
        Cc = acc(at["COLOR_0"])[:, :3]
        Cc = np.where(Cc <= 0.0031308, Cc * 12.92, 1.055 * Cc ** (1 / 2.4) - 0.055)
        mname = gl["materials"][pr["material"]]["name"]
        if mname == "Glint":
            N = np.tile([0, 0, 1.0], (len(V), 1))
        F = acc(pr["indices"]).reshape(-1, 3).astype(int)
        items.append((V, N, F, Cc, 0.5 * (1 - ROUGH[mname]) ** 2 + 0.05))
    ims.append(render(items, (2.4, 1.4, 3.6), (0, 0.75, 0), size=(360, 460)))
grid(ims, len(ims)).save(out)
print("saved", out)
