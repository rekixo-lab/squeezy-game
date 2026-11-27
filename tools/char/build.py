"""Build every part of Squeezy Man as meshes (bind pose) + morph targets."""
import numpy as np, time, pickle, sys
from charsel import C
from mesh import sdf_to_mesh, taubin, finish, uv_sphere, Mesh, rot_euler, weld
from decimate import decimate
from sdf import project, grad, ambient_occlusion

import os
HI = "--hi" in sys.argv or bool(os.environ.get("CHAR_HI"))     # HI: baareek grid, zyada triangles, zyada smoothing

# material palette (linear-ish albedo used by preview + glTF baseColor)
MAT = {
    "skin":     dict(color=(0.98, 0.70, 0.52), rough=0.55, spec=0.18),
    "trunks":   dict(color=(0.90, 0.10, 0.12), rough=0.45, spec=0.25),
    "band":     dict(color=(0.97, 0.97, 0.95), rough=0.5, spec=0.15),
    "hair":     dict(color=(0.30, 0.17, 0.09), rough=0.4, spec=0.35),
    "brow":     dict(color=(0.22, 0.12, 0.06), rough=0.6, spec=0.05),
    "eye":      dict(color=(0.98, 0.98, 0.98), rough=0.15, spec=0.6),
    "iris":     dict(color=(0.22, 0.48, 0.85), rough=0.15, spec=0.6),
    "pupil":    dict(color=(0.03, 0.03, 0.05), rough=0.1, spec=0.8),
    "glint":    dict(color=(1.0, 1.0, 1.0), rough=0.1, spec=0.0, unlit=True),
    "mouth":    dict(color=(0.35, 0.06, 0.08), rough=0.6, spec=0.1),
    "teeth":    dict(color=(1.0, 0.99, 0.95), rough=0.3, spec=0.3),
    "tongue":   dict(color=(0.95, 0.42, 0.45), rough=0.5, spec=0.2),
    "sandal":   dict(color=(0.13, 0.62, 0.95), rough=0.6, spec=0.1),
    "strap":    dict(color=(1.0, 0.85, 0.15), rough=0.5, spec=0.15),
}
MAT.update(getattr(C, "MAT", {}))      # character apne rang badal sakta hai


TARGET = {"body": 12000, "trunks": 2600, "band": 1000, "string": 240, "head": 5200, "hair": 2400,
          "brows": 520, "mouth": 500, "teeth": 160, "tongue": 160, "hands": 2600, "sandals": 500, "straps": 420}


def sdf_part(name, fn, lo, hi, voxel, mat, smooth=6, fat=True):
    t = time.time()
    if HI:
        smooth = int(smooth * 1.7) + 2
    f0 = lambda P: fn(P, 0.0)
    m = sdf_to_mesh(f0, lo, hi, voxel, name)
    if smooth:
        taubin(m, f0, iters=smooth)
    tgt = TARGET.get(name)
    if tgt and m.ntri > tgt and "--nodec" not in sys.argv:
        V, F = decimate(m.V, m.F, tgt)
        m = Mesh(V, F, name)
        m.V = project(f0, m.V, iters=4)
        taubin(m, f0, iters=2, lam=0.3, mu=-0.31)
    finish(m, f0)
    m.material = mat
    m.sdf = f0
    if fat:
        f1 = lambda P: fn(P, 1.0)
        Vf = project(f1, m.V, iters=10)
        # mota shape par points ikatthe ho kar silwat/lakeer bana dete hain (pecs ke neeche, abs ke beech):
        # mote surface par hi relax karo, taaki points barabar phailen (Rahul: mote par kaali lakeer)
        if getattr(C, "FAT_RELAX", 0):
            mf = Mesh(Vf.copy(), m.F, name + "_fat")
            taubin(mf, f1, iters=int(getattr(C, "FAT_RELAX", 0)))
            Vf = mf.V
        m.morphs["fat"] = Vf - m.V
        m.morphN = {"fat": grad(f1, Vf) - m.N}
    print(f"{name:8s} verts={len(m.V):6d} tris={m.ntri:6d}  {time.time()-t:.1f}s", flush=True)
    return m


def eye_parts(side):
    c = C.EYE_L if side == "L" else C.EYE_R
    R = C.EYE_ROT_L if side == "L" else C.EYE_ROT_R
    r = C.EYE_RAD
    fwd = R @ np.array([0, 0, 1.0])
    parts = []
    white = uv_sphere(c, r, 22, 16, f"eye{side}", rot=R)
    white.material = "eye"
    parts.append(white)
    # iris + pupil sit on the front of the eyeball, looking slightly down-in (cute)
    look = R @ np.array([(-0.12 if side == "L" else 0.12), -0.05, 1.0])
    look /= np.linalg.norm(look)
    # point on ellipsoid surface along `look`
    def on_surf(d, inset=0.0):
        dl = R.T @ d
        t = 1 / np.sqrt(((dl / r) ** 2).sum())
        return c + d * (t - inset)
    from mesh import rot_from_to
    Rl = rot_from_to([0, 0, 1], look)
    k = getattr(C, "IRIS_SCALE", 1.0)      # character chhoti putli maang sakta hai
    iris = uv_sphere(on_surf(look, 0.012 * k), [0.03 * k, 0.033 * k, 0.016 * k], 18, 10, f"iris{side}", rot=Rl)
    iris.material = "iris"
    pupil = uv_sphere(on_surf(look, 0.006), [0.017 * k, 0.02 * k, 0.011 * k], 14, 8, f"pupil{side}", rot=Rl)
    pupil.material = "pupil"
    up_l = R @ np.array([0.35 if side == "R" else 0.35, 0.45, 1.0]); up_l /= np.linalg.norm(up_l)
    glint = uv_sphere(on_surf(up_l * 0.5 + look * 0.5, -0.002) , [0.0085 * k] * 3, 10, 8, f"glint{side}")
    glint.material = "glint"
    glint2 = uv_sphere(on_surf((look * 0.7 - up_l * 0.3) / np.linalg.norm(look * 0.7 - up_l * 0.3), -0.001), [0.0045 * k] * 3, 8, 6, f"glintb{side}")
    glint2.material = "glint"
    parts += [iris, pupil, glint, glint2]
    # eyelid: skin shell over the top of the eye; "blink" rotates it down
    lid_r = r * [1.16, 1.16, 1.2]
    lid = uv_sphere([0, 0, 0], lid_r, 22, 16, f"lid{side}")
    keep_y = getattr(C, "LID_KEEP", 0.30)  # keep top cap above this (in units of radius) => open lid covers top bit
    sel = lid.V[:, 1] / lid_r[1] > keep_y
    lid = submesh(lid, sel)
    # make it double-sided-ish: add inner copy flipped so edge reads as a solid lid
    lid = shellify(lid, 0.004)
    tilt = rot_euler(x=-0.15)
    base = (lid.V @ tilt.T) @ R.T + c
    closed = (lid.V @ rot_euler(x=1.36).T @ tilt.T) @ R.T + c
    lidm = Mesh(base, lid.F, f"lid{side}")
    lidm.N = (lid.N @ tilt.T) @ R.T
    lidm.material = "skin"
    lidm.morphs["blink"] = closed - base
    lidm.morphN = {"blink": ((lid.N @ rot_euler(x=1.36).T @ tilt.T) @ R.T) - lidm.N}
    parts.append(lidm)
    return parts


def submesh(m, vsel):
    keep = vsel[m.F].all(1)
    F = m.F[keep]
    used = np.unique(F)
    remap = -np.ones(len(m.V), int)
    remap[used] = np.arange(len(used))
    out = Mesh(m.V[used], remap[F], m.name)
    out.N = m.N[used]
    return out


def shellify(m, th):
    n = len(m.V)
    V = np.vstack([m.V, m.V - m.N * th])
    N = np.vstack([m.N, -m.N])
    F = np.vstack([m.F, m.F[:, ::-1] + n])
    # stitch boundary edges
    E = np.concatenate([m.F[:, [0, 1]], m.F[:, [1, 2]], m.F[:, [2, 0]]])
    key = np.sort(E, 1)
    _, inv, cnt = np.unique(key, axis=0, return_inverse=True, return_counts=True)
    bnd = E[cnt[inv.reshape(-1)] == 1]
    extra = []
    for a, b in bnd:
        extra.append([b, a, a + n])
        extra.append([b, a + n, b + n])
    F = np.vstack([F, np.array(extra)])
    out = Mesh(V, F, m.name)
    out.N = N
    return out


VOX = 0.0065 if HI else 0.009
def _default_parts():
    return [
    ("body", C.body, [-0.8, -0.02, -0.45], [0.8, 1.7, 0.5], VOX * 0.85, "skin"),
    ("trunks", C.trunks, [-0.42, 0.3, -0.45], [0.42, 0.85, 0.5], VOX * 0.85, "trunks"),
    ("band", C.waistband, [-0.42, 0.55, -0.45], [0.42, 0.9, 0.5], VOX * 0.7, "band"),
    ("string", C.drawstring, [-0.06, 0.45, 0.2], [0.06, 0.65, 0.4], 0.004, "band", 2),
    # ("head", C.head, [-0.3, 0.92, -0.28], [0.3, 1.7, 0.36], VOX * 0.75, "skin"),
    ("hair", C.hair, [-0.3, 1.25, -0.3], [0.3, 1.75, 0.32], VOX * 0.75, "hair"),
    ("brows", C.brows, [-0.18, 1.43, 0.12], [0.18, 1.54, 0.25], 0.0035, "brow", 3, False),
    ("mouth", C.mouth, [-0.12, 1.17, 0.12], [0.12, 1.31, 0.33], 0.003, "mouth", 2),
    ("teeth", C.teeth, [-0.12, 1.2, 0.12], [0.12, 1.31, 0.33], 0.003, "teeth", 2),
    ("tongue", C.tongue, [-0.12, 1.17, 0.12], [0.12, 1.29, 0.33], 0.003, "tongue", 2),
    ("hands", C.hands, [-0.9, 0.45, -0.2], [0.9, 0.95, 0.25], 0.0045, "skin"),
    ("sandals", C.sandals, [-0.27, -0.01, -0.15], [0.27, 0.04, 0.3], 0.004, "sandal", 6, False),
    ("straps", C.straps, [-0.25, 0.0, -0.02], [0.25, 0.14, 0.22], 0.0035, "strap", 2, False),
]


# character apni parts list de sakta hai, warna Squeezy Man wali
PART_ARGS = C.part_args(VOX) if hasattr(C, "part_args") else _default_parts()
TARGET.update(getattr(C, "TARGET", {}))
if HI:                                   # HI: 2.5 guna triangles
    TARGET = {k: int(v * 2.5) for k, v in TARGET.items()}


def build():
    parts = []
    for a in PART_ARGS:
        parts.append(sdf_part(*a))
    for s in "LR":
        parts += eye_parts(s)
    return parts


def eyes():
    parts = []
    for s in "LR":
        parts += eye_parts(s)
    return parts



def build_one(name):
    if name == "eyes":
        return eyes()
    for args in PART_ARGS:
        if args[0] == name:
            return [sdf_part(*args)]
    raise KeyError(name)


if __name__ == "__main__" and len(sys.argv) > 1 and sys.argv[1] == "part":
    name = sys.argv[2]
    ps = build_one(name)
    for p in ps:
        p.sdf = None
    pickle.dump(ps, open(f"cache/{name}.pkl", "wb"))
    sys.exit(0)

if __name__ == "__main__":
    parts = build()
    tot = sum(p.ntri for p in parts)
    print("TOTAL tris", tot)
    for p in parts:
        p.sdf = None
    pickle.dump(parts, open("parts.pkl", "wb"))
