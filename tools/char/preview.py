import pickle, sys, numpy as np
from render import render, grid
from build import MAT

parts = pickle.load(open(sys.argv[1] if len(sys.argv) > 1 else "parts.pkl", "rb"))
fat = float(sys.argv[2]) if len(sys.argv) > 2 else 0.0
out = sys.argv[3] if len(sys.argv) > 3 else "preview.png"
views = sys.argv[4].split(",") if len(sys.argv) > 4 else ["front", "q34", "side", "back"]


def items(parts):
    its = []
    for p in parts:
        V = p.V + fat * p.morphs.get("fat", 0)
        N = p.N + fat * getattr(p, "morphN", {}).get("fat", 0) if "fat" in p.morphs else p.N
        col = np.array(MAT[p.material]["color"])
        Cc = np.tile(col, (len(V), 1))
        if p.C is not None:
            Cc = Cc * p.C
        if MAT[p.material].get("unlit"):
            N = np.tile([0, 0, 1.0], (len(V), 1))
            Cc = Cc * 1.4
        its.append((V, N, p.F, Cc, MAT[p.material]["spec"]))
    return its


CAM = {
    "front": ((0, 0.85, 4.2), (0, 0.8, 0)),
    "q34": ((2.6, 1.3, 3.2), (0, 0.8, 0)),
    "side": ((4.2, 0.85, 0), (0, 0.8, 0)),
    "back": ((0, 1.0, -4.2), (0, 0.8, 0)),
    "face": ((0.35, 1.42, 1.6), (0, 1.36, 0.1)),
    "face_front": ((0, 1.38, 1.6), (0, 1.36, 0.1)),
}
its = items(parts)
ims = [render(its, *CAM[v], size=(420, 560)) for v in views]
grid(ims, len(ims)).save(out)
print("saved", out)
