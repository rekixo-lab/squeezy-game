"""Tiny numpy SDF toolkit used to sculpt the Squeezy Man character."""
import numpy as np


def _v(p):
    return np.asarray(p, dtype=np.float64)


def sphere(P, c, r):
    return np.linalg.norm(P - _v(c), axis=-1) - r


def ellipsoid(P, c, r):
    # Inigo Quilez' bound-corrected ellipsoid
    q = (P - _v(c)) / _v(r)
    k0 = np.linalg.norm(q, axis=-1)
    k1 = np.linalg.norm(q / _v(r), axis=-1)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-9)


def capsule(P, a, b, ra, rb=None):
    """Round cone between a (radius ra) and b (radius rb)."""
    if rb is None:
        rb = ra
    a, b = _v(a), _v(b)
    ba = b - a
    L = np.linalg.norm(ba)
    t = np.clip(((P - a) @ ba) / (L * L), 0.0, 1.0)
    closest = a + t[..., None] * ba
    return np.linalg.norm(P - closest, axis=-1) - (ra + (rb - ra) * t)


def box(P, c, half, r=0.0):
    q = np.abs(P - _v(c)) - (_v(half) - r)
    out = np.linalg.norm(np.maximum(q, 0.0), axis=-1)
    inside = np.minimum(np.max(q, axis=-1), 0.0)
    return out + inside - r


def slab_y(P, y0, y1):
    """Negative between y0 and y1."""
    y = P[..., 1]
    return np.maximum(y0 - y, y - y1)


def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1 - h) + a * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def sub(a, b, k=0.0):
    """a minus b."""
    return smax(a, -b, k)


def mirror_x(fn):
    """Evaluate a one-sided shape on both sides of x=0."""
    def g(P):
        Q = P.copy()
        Q[..., 0] = np.abs(Q[..., 0])
        return fn(Q)
    return g


def grad(fn, P, eps=1e-4):
    d = np.zeros_like(P)
    for i in range(3):
        e = np.zeros(3)
        e[i] = eps
        d[:, i] = fn(P + e) - fn(P - e)
    n = np.linalg.norm(d, axis=-1, keepdims=True)
    return d / np.maximum(n, 1e-12)


def project(fn, P, iters=6):
    """Pull points onto fn's zero surface (used for morph targets)."""
    Q = P.copy()
    for _ in range(iters):
        d = fn(Q)
        Q = Q - d[:, None] * grad(fn, Q)
    return Q


def ambient_occlusion(fn, P, N, steps=5, delta=0.035, k=1.6):
    """Classic SDF AO; returns 0..1 (1 = open)."""
    occ = np.zeros(len(P))
    w = 1.0
    for i in range(1, steps + 1):
        h = delta * i
        d = fn(P + N * h)
        occ += w * np.clip(h - d, 0, None)
        w *= 0.5
    return np.clip(1.0 - k * occ / delta, 0.0, 1.0)
