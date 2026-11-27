"""Bake ke liye BAAREEK (high-poly) model: body + haath, rang (paint + AO) ke saath, .ply mein.
Game mein nahi jaata - Blender isse normal map aur rang ka texture bake karta hai (blender_bake.py).

  CHAR=character_panda PYTHONPATH=tools/char tools/char/.venv/bin/python tools/char/make_highpoly.py out.ply [voxel]
"""
import sys, time, struct
import numpy as np
from charsel import C
from mesh import sdf_to_mesh, taubin, finish, Mesh
from sdf import grad
import build            # MAT (character ke rang ke saath)
import rig

out = sys.argv[1]
voxel = float(sys.argv[2]) if len(sys.argv) > 2 else 0.004

parts = []
for args in build.PART_ARGS:
    name, fn = args[0], args[1]
    if name not in ("body", "hands"):
        continue
    t = time.time()
    f0 = lambda P, fn=fn: fn(P, 0.0)
    v = voxel if name == "body" else min(voxel, args[4])
    m = sdf_to_mesh(f0, args[2], args[3], v, name)
    taubin(m, f0, iters=4)
    finish(m, f0)
    m.material = args[5]
    m.morphs, m.morphN = {}, {}
    print(f"{name}: verts={len(m.V)} tris={m.ntri} {time.time()-t:.1f}s", flush=True)
    parts.append(m)

rig.vertex_colors(parts, build.MAT)

V = np.vstack([p.V for p in parts]).astype(np.float32)
N = np.vstack([p.N for p in parts]).astype(np.float32)
Cc = np.vstack([p.C for p in parts])
off = np.cumsum([0] + [len(p.V) for p in parts[:-1]])
F = np.vstack([p.F + o for p, o in zip(parts, off)]).astype(np.int32)
# glTF/Godot jaisa Y-up; Blender PLY import Y-up ko Z-up mein khud nahi badalta, isliye yahan Z-up likhte hain
Vb = np.stack([V[:, 0], -V[:, 2], V[:, 1]], 1)
Nb = np.stack([N[:, 0], -N[:, 2], N[:, 1]], 1)
col = (np.clip(Cc, 0, 1) * 255 + 0.5).astype(np.uint8)

with open(out, "wb") as fh:
    fh.write(b"ply\nformat binary_little_endian 1.0\n")
    fh.write(f"element vertex {len(V)}\n".encode())
    fh.write(b"property float x\nproperty float y\nproperty float z\n")
    fh.write(b"property float nx\nproperty float ny\nproperty float nz\n")
    fh.write(b"property uchar red\nproperty uchar green\nproperty uchar blue\n")
    fh.write(f"element face {len(F)}\n".encode())
    fh.write(b"property list uchar int vertex_indices\nend_header\n")
    vrec = np.zeros(len(V), dtype=[("p", "<f4", 3), ("n", "<f4", 3), ("c", "u1", 3)])
    vrec["p"], vrec["n"], vrec["c"] = Vb, Nb, col
    fh.write(vrec.tobytes())
    frec = np.zeros(len(F), dtype=[("k", "u1"), ("i", "<i4", 3)])
    frec["k"], frec["i"] = 3, F
    fh.write(frec.tobytes())
print("wrote", out, len(V), "verts", len(F), "tris")
