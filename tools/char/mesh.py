"""Meshing helpers: SDF -> triangle mesh, primitives, cleanup."""
import numpy as np
from skimage.measure import marching_cubes
from sdf import grad, project


class Mesh:
    def __init__(self, V, F, name="mesh"):
        self.V = np.asarray(V, np.float64)
        self.F = np.asarray(F, np.int64)
        self.name = name
        self.N = None
        self.C = None          # vertex colour rgb (0..1)
        self.W = None          # (n,4) weights
        self.J = None          # (n,4) joint idx
        self.morphs = {}       # name -> delta positions
        self.material = None
        self.UV = None

    @property
    def ntri(self):
        return len(self.F)

    def compute_normals(self):
        n = np.zeros_like(self.V)
        a, b, c = (self.V[self.F[:, i]] for i in range(3))
        fn = np.cross(b - a, c - a)
        for i in range(3):
            np.add.at(n, self.F[:, i], fn)
        self.N = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        return self.N


def sdf_to_mesh(fn, lo, hi, voxel, name="mesh", chunk=2_000_000):
    lo, hi = np.asarray(lo, float), np.asarray(hi, float)
    shape = np.ceil((hi - lo) / voxel).astype(int) + 1
    xs = [lo[i] + np.arange(shape[i]) * voxel for i in range(3)]
    vol = np.empty(shape, np.float32)
    # evaluate slab by slab along x to bound memory
    per = max(1, chunk // (shape[1] * shape[2]))
    Y, Z = np.meshgrid(xs[1], xs[2], indexing="ij")
    for i0 in range(0, shape[0], per):
        xi = xs[0][i0:i0 + per]
        P = np.empty((len(xi), shape[1], shape[2], 3))
        P[..., 0] = xi[:, None, None]
        P[..., 1] = Y[None]
        P[..., 2] = Z[None]
        vol[i0:i0 + per] = fn(P.reshape(-1, 3)).reshape(len(xi), shape[1], shape[2])
    V, F, _, _ = marching_cubes(vol, 0.0, spacing=(voxel,) * 3, allow_degenerate=False)
    V = V + lo
    m = Mesh(V, F, name)
    m = weld(m)
    return m


def weld(m, tol=1e-7):
    key = np.round(m.V / tol).astype(np.int64)
    _, idx, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    F = inv[m.F]
    good = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])
    out = Mesh(m.V[idx], F[good], m.name)
    return out


def taubin(m, fn=None, iters=8, lam=0.5, mu=-0.53, reproject=True):
    """Relax triangle quality, then snap back onto the exact SDF surface."""
    V = m.V.copy()
    n = len(V)
    E = np.concatenate([m.F[:, [0, 1]], m.F[:, [1, 2]], m.F[:, [2, 0]]])
    E = np.unique(np.sort(E, axis=1), axis=0)
    deg = np.bincount(E.ravel(), minlength=n).astype(float)
    deg[deg == 0] = 1
    for _ in range(iters):
        for f in (lam, mu):
            acc = np.zeros_like(V)
            np.add.at(acc, E[:, 0], V[E[:, 1]])
            np.add.at(acc, E[:, 1], V[E[:, 0]])
            V = V + f * (acc / deg[:, None] - V)
    if reproject and fn is not None:
        V = project(fn, V, iters=4)
    m.V = V
    return m


def finish(m, fn):
    """Exact normals from SDF gradient."""
    m.N = grad(fn, m.V)
    return m


def uv_sphere(center, radii, seg=24, rings=16, name="sphere", rot=None):
    c = np.asarray(center, float)
    r = np.asarray(radii, float)
    verts = []
    for i in range(rings + 1):
        th = np.pi * i / rings
        for j in range(seg):
            ph = 2 * np.pi * j / seg
            verts.append([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)])
    U = np.array(verts)
    F = []
    for i in range(rings):
        for j in range(seg):
            a = i * seg + j
            b = i * seg + (j + 1) % seg
            cc = (i + 1) * seg + j
            d = (i + 1) * seg + (j + 1) % seg
            F.append([a, b, cc])  # outward with this ordering checked below
            F.append([b, d, cc])
    F = np.array(F)
    V = U * r
    N = U / r
    N /= np.linalg.norm(N, axis=1, keepdims=True)
    if rot is not None:
        V = V @ rot.T
        N = N @ rot.T
    V = V + c
    m = Mesh(V, F, name)
    m = weld(m)
    m.compute_normals()
    _fix_winding(m)
    return m


def _fix_winding(m):
    a, b, c = (m.V[m.F[:, i]] for i in range(3))
    fn = np.cross(b - a, c - a)
    nn = (m.N[m.F[:, 0]] + m.N[m.F[:, 1]] + m.N[m.F[:, 2]])
    flip = (fn * nn).sum(1) < 0
    m.F[flip] = m.F[flip][:, ::-1]


def rot_from_to(a, b):
    a = np.asarray(a, float) / np.linalg.norm(a)
    b = np.asarray(b, float) / np.linalg.norm(b)
    v = np.cross(a, b)
    c = np.dot(a, b)
    if np.linalg.norm(v) < 1e-9:
        return np.eye(3) if c > 0 else -np.eye(3)
    vx = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + vx + vx @ vx * (1 / (1 + c))


def rot_euler(x=0, y=0, z=0):
    cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    Rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Rz @ Ry @ Rx
