import pickle, numpy as np, time
from build import MAT
import rig
from charsel import C

ORDER = ["body", "trunks", "band", "string", "hair", "brows", "mouth", "teeth", "tongue",
         "hands", "sandals", "straps", "eyes"]

if __name__ == "__main__":
    t = time.time()
    ORDER = getattr(C, "ORDER", ORDER)
    parts = []
    for n in ORDER:
        parts += pickle.load(open(f"cache/{n}.pkl", "rb"))
    for p in parts:
        if not hasattr(p, "morphN"):
            p.morphN = {}
        # sanity: outward winding
        a, b, c = (p.V[p.F[:, i]] for i in range(3))
        fn = np.cross(b - a, c - a)
        if ((fn * p.N[p.F].mean(1)).sum(1) > 0).mean() < 0.5:
            p.F = p.F[:, ::-1].copy()
    # shells (cloth / hair / mouth decals): keep their offset from the skin when fat
    from charsel import C
    from sdf import project, grad
    refs = {"trunks": C.body_no_arms, "band": C.body_no_arms, "string": C.body_no_arms,
            "hair": C.head, "mouth": C.head, "teeth": C.head, "tongue": C.head}
    refs.update(getattr(C, "SHELL_REFS", {}))
    for p in parts:
        if p.name in refs:
            r = refs[p.name]
            o = r(p.V, 0.0)
            fn = lambda P, r=r, o=o: r(P, 1.0) - o
            Vf = project(fn, p.V, iters=8)
            p.morphs["fat"] = Vf - p.V
            # keep the part's own normals, rotated by how the reference surface turned
            n0, n1 = grad(lambda P: r(P, 0.0), p.V), grad(lambda P: r(P, 1.0), Vf)
            p.morphN["fat"] = (p.N + (n1 - n0)) / np.linalg.norm(p.N + (n1 - n0), axis=1, keepdims=True) - p.N
    rig.assign_weights(parts)
    rig.vertex_colors(parts, MAT)
    rig.face_morphs(parts)
    pickle.dump(parts, open("rigged.pkl", "wb"))
    print("tris", sum(p.ntri for p in parts), "verts", sum(len(p.V) for p in parts), f"{time.time()-t:.1f}s")
