"""Skeleton, skin weights, vertex colours, face morphs and CPU posing."""
import numpy as np
from scipy.spatial import cKDTree
from charsel import C
from sdf import ambient_occlusion, project, grad
from mesh import rot_euler

# (name, parent, tail-joint used for weight segment)
BONES = [
    ("root", None, None),
    ("hips", "root", "spine"),
    ("spine", "hips", "chest"),
    ("chest", "spine", "neck"),
    ("neck", "chest", "head"),
    ("head", "neck", "head_end"),
]
for s in "LR":
    BONES += [
        (f"upperarm.{s}", "chest", f"forearm.{s}"),
        (f"forearm.{s}", f"upperarm.{s}", f"hand.{s}"),
        (f"hand.{s}", f"forearm.{s}", f"hand_end.{s}"),
        (f"thigh.{s}", "hips", f"shin.{s}"),
        (f"shin.{s}", f"thigh.{s}", f"foot.{s}"),
        (f"foot.{s}", f"shin.{s}", f"toe_end.{s}"),
    ]
NAMES = [b[0] for b in BONES]
IDX = {n: i for i, n in enumerate(NAMES)}
PARENT = [IDX[b[1]] if b[1] else -1 for b in BONES]
HEADPOS = np.array([C.J[n] for n in NAMES])


def seg_dist(V, a, b):
    ab = b - a
    t = np.clip(((V - a) @ ab) / (ab @ ab), 0, 1)
    return np.linalg.norm(V - (a + t[:, None] * ab), axis=1), ((V - a) @ ab) / (ab @ ab)


def auto_weights(V, F):
    # Unchaiyan joints se (Squeezy Man par purane number hi bante hain: neck 1.10, thigh 0.555, upperarm x 0.215)
    ny, ty, ux = C.J["neck"][1], C.J["thigh.L"][1], C.J["upperarm.L"][0]
    nb = len(NAMES)
    W = np.zeros((len(V), nb))
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    ax = np.abs(x)
    for i, (n, p, tail) in enumerate(BONES):
        if tail is None:
            continue
        a, b = C.J[n], C.J[tail]
        d, t = seg_dist(V, a, b)
        side = 1 if n.endswith(".L") else (-1 if n.endswith(".R") else 0)
        pen = np.zeros(len(V))
        if side:
            pen += np.where(np.sign(x) == side, 0, 1.0)  # never cross the midline
        if n.startswith("upperarm"):
            pen += 4.0 * np.clip(ux - 0.015 - ax, 0, None) + 0.6 * np.clip(-t, 0, None)
        if n.startswith("thigh"):
            pen += 3.0 * np.clip(y - (ty - 0.055), 0, None) + 0.4 * np.clip(-t, 0, None)
            pen += 1.5 * np.clip(-z - 0.05, 0, None) * np.clip(y - (ty - 0.135), 0, None) * 10  # butt stays on hips
        if n in ("head",):
            pen += 3.0 * np.clip(ny + 0.07 - y, 0, None)
        if n in ("neck",):
            pen += 2.0 * np.clip(ny - 0.08 - y, 0, None) + 2.0 * np.clip(y - (ny + 0.2), 0, None)
        if n in ("spine", "chest", "hips"):
            # torso bones have a large radius: normalise by approximate body thickness
            d = d * 0.55
        if n.startswith(("forearm", "shin", "foot", "hand")):
            pen += 0.5 * np.clip(-t, 0, None)
        de = d + pen
        W[:, i] = 1.0 / np.maximum(de, 0.01) ** 6
    W /= W.sum(1, keepdims=True)
    W = smooth_weights(W, F, iters=6)
    # the whole skull/face must follow the head bone rigidly (eyes, hair are rigid to it)
    h = np.clip((y - (ny + 0.04)) / 0.08, 0, 1)
    h = h * h * (3 - 2 * h) * (ax < 0.32)
    W[:, IDX["head"]] = 0
    W = W / np.maximum(W.sum(1, keepdims=True), 1e-9) * (1 - h)[:, None]
    W[:, IDX["head"]] = h
    return W


def smooth_weights(W, F, iters=6, a=0.5):
    n = len(W)
    E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    E = np.unique(np.sort(E, 1), axis=0)
    deg = np.bincount(E.ravel(), minlength=n).astype(float)
    deg[deg == 0] = 1
    for _ in range(iters):
        acc = np.zeros_like(W)
        np.add.at(acc, E[:, 0], W[E[:, 1]])
        np.add.at(acc, E[:, 1], W[E[:, 0]])
        W = (1 - a) * W + a * acc / deg[:, None]
    return W / W.sum(1, keepdims=True)


def top4(W):
    J = np.argsort(-W, axis=1)[:, :4]
    w = np.take_along_axis(W, J, 1)
    w[w < 0.01] = 0
    w /= w.sum(1, keepdims=True)
    return J.astype(np.uint16), w.astype(np.float32)


def rigid(n, bone):
    W = np.zeros((n, len(NAMES)))
    W[:, IDX[bone]] = 1
    return W


def assign_weights(parts):
    body = next(p for p in parts if p.name == "body")
    Wb = auto_weights(body.V, body.F)
    # poonch jaisa hissa: character bata sakta hai ki ye sirf kamar (hips) ke saath hile
    hip_mask = getattr(C, "HIPS_ONLY", None)
    if hip_mask is not None:
        m = np.clip(hip_mask(body.V), 0, 1)[:, None]
        oh = np.zeros_like(Wb)
        oh[:, IDX["hips"]] = 1
        Wb = Wb * (1 - m) + oh * m
    tree = cKDTree(body.V)
    for p in parts:
        n = len(p.V)
        if p.name == "body":
            W = Wb
        elif p.name in ("trunks", "band", "string"):
            d, idx = tree.query(p.V, k=6)
            w = 1 / np.maximum(d, 1e-4) ** 2
            W = (Wb[idx] * w[..., None]).sum(1) / w.sum(1)[:, None]
        elif p.name in ("hands",):
            W = np.zeros((n, len(NAMES)))
            for s, sg in (("L", 1), ("R", -1)):
                m = np.sign(p.V[:, 0]) == sg
                w0 = C.J[f"hand.{s}"]
                dvec = C.J[f"hand_end.{s}"] - w0
                dvec /= np.linalg.norm(dvec)
                t = (p.V[m] - w0) @ dvec
                h = np.clip((t + 0.04) / 0.05, 0, 1)
                h = h * h * (3 - 2 * h)
                W[np.where(m)[0], IDX[f"hand.{s}"]] = h
                W[np.where(m)[0], IDX[f"forearm.{s}"]] = 1 - h
        elif p.name in ("sandals", "straps"):
            W = np.zeros((n, len(NAMES)))
            W[p.V[:, 0] > 0, IDX["foot.L"]] = 1
            W[p.V[:, 0] <= 0, IDX["foot.R"]] = 1
        else:  # face parts, hair, eyes, lids
            W = rigid(n, "head")
        p.J, p.W = top4(W)


# ------------------------------------------------------------- vertex colours
def _blob(V, c, r):
    d = np.linalg.norm(V - np.asarray(c), axis=1) / r
    return np.clip(1 - d * d, 0, 1) ** 2


def occluders(P):
    d = C.body(P, 0)
    for n in ("trunks", "hair", "hands"):       # jo character mein ho (Panda ke kapde/baal nahi)
        fn = getattr(C, n, None)
        if fn is not None:
            d = np.minimum(d, fn(P, 0))
    return d


def vertex_colors(parts, MAT):
    for p in parts:
        base = np.array(MAT[p.material]["color"], float)
        Cc = np.tile(base, (len(p.V), 1))
        paint = getattr(C, "paint", None)       # character jagah ke hisaab se rang de sakta hai (Panda)
        if paint is not None:
            Cc = paint(p.name, p.V, Cc)
        if p.name in ("body", "trunks", "band", "hair", "hands", "string", "sandals", "straps"):
            ao = ambient_occlusion(occluders, p.V + p.N * 0.004, p.N, steps=5, delta=0.03, k=1.2)
            ao_min = getattr(C, "AO_MIN", 0.72)     # character halki chhaanv maang sakta hai
            ao = ao_min + (1 - ao_min) * ao
            Cc *= ao[:, None]
        if p.material == "skin" and getattr(C, "BLUSH", True):
            V = p.V
            pink = np.array([1.0, 0.5, 0.45])
            blush = np.zeros(len(V))
            spots = getattr(C, "BLUSH_SPOTS", None)      # character apni laali ki jagah de sakta hai
            if spots is not None:
                for c, r, k in spots:
                    blush += k * _blob(V, c, r)
            else:
                for sx in (1, -1):
                    blush += 0.55 * _blob(V, [0.125 * sx, 1.29, 0.19], 0.07)
                    blush += 0.35 * _blob(V, [0.215 * sx, 1.35, 0.0], 0.06)   # ears
                    blush += 0.35 * _blob(V, [0.14 * sx, 0.305, 0.1], 0.07)   # knees
                    blush += 0.25 * _blob(V, [0.455 * sx, 0.875, -0.07], 0.06)  # elbows
                    blush += 0.8 * _blob(V, [0.112 * sx, 0.968, 0.2], 0.022)   # nipples
                blush += 0.55 * _blob(V, [0, 1.335, 0.29], 0.06)                # nose tip
            blush = np.clip(blush, 0, 0.85)
            Cc = Cc * (1 - blush[:, None]) + Cc * np.array([1.03, 0.66, 0.64]) * blush[:, None]
        p.C = np.clip(Cc, 0, 1)


# ------------------------------------------------------------- face morphs
def face_morphs(parts):
    names = ["fat", "blink", "mouth_open", "brows_up"]
    cy = getattr(C, "MOUTH_CY", 1.268)
    for p in parts:
        if not hasattr(p, "morphN"):
            p.morphN = {}
        if p.name in ("mouth", "teeth", "tongue"):
            V = p.V.copy()
            dy = V[:, 1] - cy
            if p.name == "teeth":
                V[:, 0] *= 0.8
                V[:, 1] += 0.004
            elif p.name == "tongue":
                V[:, 0] *= 0.8
                V[:, 1] = cy + dy * 1.6 - 0.022
            else:
                V[:, 0] *= 0.78
                V[:, 1] = cy + np.where(dy < 0, dy * 2.1, dy * 1.15) + 0.006
            off = {"mouth": 0.0015, "teeth": 0.003, "tongue": 0.003}[p.name]
            fn = lambda P: C.head(P, 0.0) - off
            V = project(fn, V, iters=5)
            p.morphs["mouth_open"] = V - p.V
            p.morphN["mouth_open"] = grad(fn, V) - p.N
        if p.name == "brows":
            d = np.zeros_like(p.V)
            ax = np.abs(p.V[:, 0])
            d[:, 1] = 0.03 + 0.014 * np.clip(1 - np.abs(ax - 0.08) / 0.06, 0, 1)
            d[:, 2] = -0.004
            p.morphs["brows_up"] = d
        for n in names:
            if n not in p.morphs:
                p.morphs[n] = np.zeros_like(p.V)
            if n not in p.morphN:
                p.morphN[n] = np.zeros_like(p.V)
    return names


# ------------------------------------------------------------- posing
def quat_from_mat(R):
    t = np.trace(R)
    if t > 0:
        s = np.sqrt(t + 1) * 2
        return np.array([(R[2, 1] - R[1, 2]) / s, (R[0, 2] - R[2, 0]) / s, (R[1, 0] - R[0, 1]) / s, 0.25 * s])
    i = np.argmax(np.diag(R))
    if i == 0:
        s = np.sqrt(1 + R[0, 0] - R[1, 1] - R[2, 2]) * 2
        return np.array([0.25 * s, (R[0, 1] + R[1, 0]) / s, (R[0, 2] + R[2, 0]) / s, (R[2, 1] - R[1, 2]) / s])
    if i == 1:
        s = np.sqrt(1 + R[1, 1] - R[0, 0] - R[2, 2]) * 2
        return np.array([(R[0, 1] + R[1, 0]) / s, 0.25 * s, (R[1, 2] + R[2, 1]) / s, (R[0, 2] - R[2, 0]) / s])
    s = np.sqrt(1 + R[2, 2] - R[0, 0] - R[1, 1]) * 2
    return np.array([(R[0, 2] + R[2, 0]) / s, (R[1, 2] + R[2, 1]) / s, 0.25 * s, (R[1, 0] - R[0, 1]) / s])


def pose_mats(pose):
    """pose: bone -> dict(r=(deg x,y,z), t=(x,y,z), s=(x,y,z)). Returns local TRS and skin matrices."""
    G = np.zeros((len(NAMES), 4, 4))
    loc = []
    for i, n in enumerate(NAMES):
        pb = pose.get(n, {})
        r = np.radians(pb.get("r", (0, 0, 0)))
        R = rot_euler(*r)
        S = np.diag(pb.get("s", (1, 1, 1)))
        T = np.asarray(pb.get("t", (0, 0, 0)), float)
        par = PARENT[i]
        rel = HEADPOS[i] - (HEADPOS[par] if par >= 0 else 0)
        M = np.eye(4)
        M[:3, :3] = R @ S
        M[:3, 3] = rel + T
        G[i] = G[par] @ M if par >= 0 else M
        loc.append((rel + T, quat_from_mat(R), np.asarray(pb.get("s", (1, 1, 1)), float)))
    Sk = G.copy()
    for i in range(len(NAMES)):
        IB = np.eye(4)
        IB[:3, 3] = -HEADPOS[i]
        Sk[i] = G[i] @ IB
    return loc, Sk


def skin(V, N, J, W, Sk):
    M = (Sk[J] * W[..., None, None]).sum(1)  # (n,4,4)
    Vo = np.einsum("nij,nj->ni", M[:, :3, :3], V) + M[:, :3, 3]
    No = np.einsum("nij,nj->ni", M[:, :3, :3], N)
    No /= np.linalg.norm(No, axis=1, keepdims=True)
    return Vo, No
