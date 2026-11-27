"""Render rigged character in given clips/times.  usage: posepreview.py out.png clip:t clip:t ... [--fat X] [--cam name]"""
import pickle, sys, numpy as np
from render import render, grid
from build import MAT
import rig, anims

args = sys.argv[1:]
out = args.pop(0)
fat = 0.0
cam = "q34"
morph = {}
if "--fat" in args:
    i = args.index("--fat"); fat = float(args[i + 1]); del args[i:i + 2]
if "--cam" in args:
    i = args.index("--cam"); cam = args[i + 1]; del args[i:i + 2]
if "--morph" in args:
    i = args.index("--morph")
    for kv in args[i + 1].split(","):
        k, v = kv.split("="); morph[k] = float(v)
    del args[i:i + 2]
parts = pickle.load(open("rigged.pkl", "rb"))
morph["fat"] = fat

CAMS = {
    "q34": ((2.4, 1.3, 3.4), (0, 0.75, 0)),
    "front": ((0, 0.9, 4.2), (0, 0.75, 0)),
    "side": ((4.2, 0.9, 0), (0, 0.75, 0)),
    "back": ((-1.2, 1.2, -4.0), (0, 0.75, 0)),
    "face": ((0.5, 1.45, 1.7), (0, 1.36, 0.1)),
}
ims = []
for spec in args:
    clip, t = spec.split(":")
    fn, L, loop = anims.CLIPS[clip]
    pose = fn(float(t) * L, L)
    _, Sk = rig.pose_mats(pose)
    its = []
    for p in parts:
        V = p.V.copy(); N = p.N.copy()
        for k, w in morph.items():
            if k in p.morphs:
                V += w * p.morphs[k]; N += w * p.morphN[k]
        V, N = rig.skin(V, N, p.J.astype(int), p.W, Sk)
        Cc = p.C
        if MAT[p.material].get("unlit"):
            N = np.tile([0, 0, 1.0], (len(V), 1)); Cc = Cc * 1.4
        its.append((V, N, p.F, Cc, MAT[p.material]["spec"]))
    ims.append(render(its, *CAMS[cam], size=(400, 520)))
grid(ims, min(len(ims), 5)).save(out)
print("saved", out)
