"""Quadric edge-collapse decimation (Garland-Heckbert), pure python+numpy.
Collapses to one endpoint or the midpoint; caller re-projects onto the SDF."""
import heapq
import numpy as np


def decimate(V, F, target_tris, max_cost=None):
    V = V.copy()
    F = F.copy()
    nv = len(V)
    # face quadrics
    a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]
    n = np.cross(b - a, c - a)
    area = np.linalg.norm(n, axis=1)
    n = n / np.maximum(area, 1e-15)[:, None]
    d = -(n * a).sum(1)
    p = np.c_[n, d]
    Kf = p[:, :, None] * p[:, None, :] * area[:, None, None]
    Q = np.zeros((nv, 4, 4))
    for i in range(3):
        np.add.at(Q, F[:, i], Kf)
    # boundary edges: add strong perpendicular planes so open rims keep shape
    E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    fid = np.tile(np.arange(len(F)), 3)
    key = np.sort(E, 1)
    uk, inv, cnt = np.unique(key, axis=0, return_inverse=True, return_counts=True)
    inv = inv.reshape(-1)
    bmask = cnt[inv] == 1
    for (i, j), f in zip(E[bmask], fid[bmask]):
        e = V[j] - V[i]
        pn = np.cross(e, n[f])
        ln = np.linalg.norm(pn)
        if ln < 1e-12:
            continue
        pn /= ln
        pp = np.r_[pn, -pn @ V[i]]
        K = np.outer(pp, pp) * 1000.0 * (e @ e)
        Q[i] += K
        Q[j] += K

    vfaces = [set() for _ in range(nv)]
    for fi, (x, y, z) in enumerate(F):
        vfaces[x].add(fi); vfaces[y].add(fi); vfaces[z].add(fi)
    alive_f = np.ones(len(F), bool)
    alive_v = np.ones(nv, bool)
    ver = np.zeros(nv, np.int64)
    nfaces = len(F)

    def cost(i, j):
        Qs = Q[i] + Q[j]
        best = None
        for cand in (V[i], V[j], 0.5 * (V[i] + V[j])):
            h = np.r_[cand, 1.0]
            cst = h @ Qs @ h
            if best is None or cst < best[0]:
                best = (cst, cand)
        return best

    heap = []
    for i, j in uk:
        cst, pos = cost(i, j)
        heap.append((cst, i, j, 0, 0))
    heapq.heapify(heap)
    stamp = {}

    def neighbors(v):
        s = set()
        for fi in vfaces[v]:
            s.update(F[fi])
        s.discard(v)
        return s

    while nfaces > target_tris and heap:
        cst, i, j, vi, vj = heapq.heappop(heap)
        if not (alive_v[i] and alive_v[j]):
            continue
        if ver[i] != vi or ver[j] != vj:
            continue
        if max_cost is not None and cst > max_cost:
            break
        # keep valence sane (avoids huge fans on flat areas + quadratic slowdown)
        if len(vfaces[i]) + len(vfaces[j]) > 22:
            continue
        # link condition (keeps manifold)
        ni, nj = neighbors(i), neighbors(j)
        if j not in ni:
            continue
        shared = vfaces[i] & vfaces[j]
        common = ni & nj
        if len(common) != len(shared):
            continue
        _, pos = cost(i, j)
        # fold-over test
        bad = False
        for v in (i, j):
            for fi in vfaces[v]:
                if fi in shared:
                    continue
                tri = F[fi]
                pts = V[tri].copy()
                n0 = np.cross(pts[1] - pts[0], pts[2] - pts[0])
                k = list(tri).index(v)
                pts[k] = pos
                n1 = np.cross(pts[1] - pts[0], pts[2] - pts[0])
                l0, l1 = np.linalg.norm(n0), np.linalg.norm(n1)
                if l1 < 1e-14 or (n0 @ n1) / (l0 * l1 + 1e-30) < 0.3:
                    bad = True
                    break
            if bad:
                break
        if bad:
            continue
        # collapse j -> i
        V[i] = pos
        Q[i] = Q[i] + Q[j]
        for fi in shared:
            alive_f[fi] = False
            nfaces -= 1
            for v in F[fi]:
                vfaces[v].discard(fi)
        for fi in list(vfaces[j]):
            tri = F[fi]
            tri[tri == j] = i
            vfaces[i].add(fi)
        vfaces[j] = set()
        alive_v[j] = False
        ver[i] += 1
        for nb in neighbors(i):
            c2, _ = cost(i, nb)
            ver_nb = ver[nb]
            heapq.heappush(heap, (c2, i, nb, ver[i], ver_nb) if True else None)
            heapq.heappush(heap, (c2, nb, i, ver_nb, ver[i]))
    Fo = F[alive_f]
    used = np.unique(Fo)
    remap = -np.ones(nv, int)
    remap[used] = np.arange(len(used))
    return V[used], remap[Fo]
