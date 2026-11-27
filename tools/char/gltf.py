"""Write the rigged character to a single .glb (glTF 2.0)."""
import json, struct, pickle, sys
import numpy as np
from build import MAT
import rig, anims

GROUPS = {   # primitive/material -> source part materials
    "Skin":  dict(mats=["skin"], rough=0.62, extras=None),
    "Cloth": dict(mats=["trunks", "band", "sandal", "strap"], rough=0.5),
    "Hair":  dict(mats=["hair", "brow"], rough=0.42),
    "Eyes":  dict(mats=["eye", "iris", "pupil"], rough=0.12),
    "Mouth": dict(mats=["mouth", "teeth", "tongue"], rough=0.45),
    "Glint": dict(mats=["glint"], rough=1.0, unlit=True),
}
MORPHS = ["fat", "blink", "mouth_open", "brows_up"]


def srgb_to_linear(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


class Writer:
    def __init__(self):
        self.bin = bytearray()
        self.views, self.accs = [], []

    def add(self, arr, comp, typ, target=None, minmax=False, normalized=False):
        arr = np.ascontiguousarray(arr)
        while len(self.bin) % 4:
            self.bin += b"\0"
        off = len(self.bin)
        self.bin += arr.tobytes()
        v = {"buffer": 0, "byteOffset": off, "byteLength": arr.nbytes}
        if target:
            v["target"] = target
        self.views.append(v)
        ct = {np.float32: 5126, np.uint16: 5123, np.uint32: 5125, np.uint8: 5121}[arr.dtype.type]
        count = arr.shape[0]
        a = {"bufferView": len(self.views) - 1, "componentType": ct, "count": int(count), "type": typ}
        if normalized:
            a["normalized"] = True
        if minmax:
            a["min"] = [float(x) for x in np.atleast_1d(arr.min(0))]
            a["max"] = [float(x) for x in np.atleast_1d(arr.max(0))]
        self.accs.append(a)
        return len(self.accs) - 1


def export(parts, path, scale=1.0):
    w = Writer()
    # ---------------- nodes: bones
    nodes = []
    for i, n in enumerate(rig.NAMES):
        par = rig.PARENT[i]
        rel = rig.HEADPOS[i] - (rig.HEADPOS[par] if par >= 0 else 0)
        nodes.append({"name": n, "translation": [float(x) * scale for x in rel]})
    for i, par in enumerate(rig.PARENT):
        if par >= 0:
            nodes[par].setdefault("children", []).append(i)
    # ---------------- mesh
    prims, materials = [], []
    for gname, g in GROUPS.items():
        ps = [p for p in parts if p.material in g["mats"]]
        if not ps:
            continue
        V = np.vstack([p.V for p in ps]) * scale
        N = np.vstack([p.N for p in ps])
        Cc = np.vstack([p.C for p in ps])
        Jt = np.vstack([p.J for p in ps]).astype(np.uint16)
        Wt = np.vstack([p.W for p in ps]).astype(np.float32)
        off, F = 0, []
        for p in ps:
            F.append(p.F + off)
            off += len(p.V)
        F = np.vstack(F)
        idx_t = np.uint16 if len(V) < 65535 else np.uint32
        attr = {
            "POSITION": w.add(V.astype(np.float32), None, "VEC3", 34962, True),
            "NORMAL": w.add((N / np.linalg.norm(N, axis=1, keepdims=True)).astype(np.float32), None, "VEC3", 34962),
            "COLOR_0": w.add(np.c_[srgb_to_linear(Cc), np.ones(len(Cc))].astype(np.float32), None, "VEC4", 34962),
            "JOINTS_0": w.add(Jt, None, "VEC4", 34962),
            "WEIGHTS_0": w.add(Wt, None, "VEC4", 34962),
        }
        targets = []
        for m in MORPHS:
            dV = np.vstack([p.morphs[m] for p in ps]) * scale
            dN = np.vstack([p.morphN[m] for p in ps])
            targets.append({"POSITION": w.add(dV.astype(np.float32), None, "VEC3", 34962, True),
                            "NORMAL": w.add(dN.astype(np.float32), None, "VEC3", 34962)})
        ind = w.add(F.reshape(-1).astype(idx_t), None, "SCALAR", 34963)
        mat = {"name": gname, "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0.0,
                                                        "roughnessFactor": g["rough"]}}
        if g.get("unlit"):
            mat["extensions"] = {"KHR_materials_unlit": {}}
        materials.append(mat)
        prims.append({"attributes": attr, "indices": ind, "material": len(materials) - 1, "targets": targets})
        print(f"  {gname:6s} verts={len(V):6d} tris={len(F):6d}")
    mesh = {"name": "SqueezyMan", "primitives": prims, "weights": [0.0] * len(MORPHS),
            "extras": {"targetNames": MORPHS}}
    # ---------------- skin
    ibm = np.zeros((len(rig.NAMES), 4, 4), np.float32)
    for i in range(len(rig.NAMES)):
        M = np.eye(4)
        M[:3, 3] = -rig.HEADPOS[i] * scale
        ibm[i] = M.T  # column-major
    skin = {"name": "Armature", "joints": list(range(len(rig.NAMES))), "skeleton": 0,
            "inverseBindMatrices": w.add(ibm.reshape(len(rig.NAMES), 16), None, "MAT4")}
    mesh_node = len(nodes)
    nodes.append({"name": "SqueezyMan_Mesh", "mesh": 0, "skin": 0})
    armature = len(nodes)
    nodes.append({"name": "Armature", "children": [0]})
    top = len(nodes)
    nodes.append({"name": "SqueezyMan", "children": [armature, mesh_node]})
    # ---------------- animations
    animations = []
    for name, (fn, L, loop) in anims.CLIPS.items():
        n = int(round(L * anims.FPS)) + 1
        ts = np.linspace(0, L, n).astype(np.float32)
        T = np.zeros((n, len(rig.NAMES), 3)); R = np.zeros((n, len(rig.NAMES), 4)); S = np.ones((n, len(rig.NAMES), 3))
        for k, t in enumerate(ts):
            loc, _ = rig.pose_mats(fn(float(t), L))
            for b, (tr, q, s) in enumerate(loc):
                T[k, b], R[k, b], S[k, b] = tr * scale, q, s
        # quaternion continuity
        for b in range(len(rig.NAMES)):
            for k in range(1, n):
                if np.dot(R[k, b], R[k - 1, b]) < 0:
                    R[k, b] *= -1
        tin = w.add(ts, None, "SCALAR", None, True)
        samplers, channels = [], []
        for b, bn in enumerate(rig.NAMES):
            for path_, arr, typ, rest in (("rotation", R, "VEC4", np.array([0, 0, 0, 1.0])),
                                          ("translation", T, "VEC3", None), ("scale", S, "VEC3", np.ones(3))):
                data = arr[:, b]
                if bn == "root":
                    continue
                if path_ != "rotation" and bn not in ("hips", "spine", "chest"):
                    continue
                samplers.append({"input": tin, "output": w.add(data.astype(np.float32), None, typ),
                                 "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": b, "path": path_}})
        animations.append({"name": name, "samplers": samplers, "channels": channels})
    gl = {
        "asset": {"version": "2.0", "generator": "squeezy-man procedural builder"},
        "extensionsUsed": ["KHR_materials_unlit"],
        "scene": 0, "scenes": [{"name": "Scene", "nodes": [top]}],
        "nodes": nodes, "meshes": [mesh], "skins": [skin], "materials": materials,
        "animations": animations,
        "accessors": w.accs, "bufferViews": w.views,
        "buffers": [{"byteLength": len(w.bin)}],
    }
    js = json.dumps(gl, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    while len(w.bin) % 4:
        w.bin += b"\0"
    out = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(w.bin))
    out += struct.pack("<II", len(js), 0x4E4F534A) + js
    out += struct.pack("<II", len(w.bin), 0x004E4942) + bytes(w.bin)
    open(path, "wb").write(out)
    print("wrote", path, len(out) // 1024, "KB")


if __name__ == "__main__":
    parts = pickle.load(open("rigged.pkl", "rb"))
    export(parts, sys.argv[1] if len(sys.argv) > 1 else "squeezy_man.glb")
