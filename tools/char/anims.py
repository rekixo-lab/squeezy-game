"""Hand-keyed + procedural animations for Squeezy Man.
Rotations are degrees (x, y, z) in the bone's rest frame (rest frames are
aligned with world axes: +X = character's left, +Y up, +Z forward).
 - thigh  -X : leg swings forward/up          shin +X : knee bends
 - spine  +X : bend forward                   head +X : nod down
 - upperarm.L +Z : raise arm sideways, +X : swing arm back, -Y : swing forward
 .R bones are mirrored automatically by sym()."""
import numpy as np

TAU = 2 * np.pi
ARM_DOWN = (0, -4, -32)     # relaxed arms from the modelled A-pose
FORE_DOWN = (0, -14, 0)


def sym(p, bone, r=(0, 0, 0), t=None, s=None):
    for side, m in (("L", 1), ("R", -1)):
        d = {"r": (r[0], r[1] * m, r[2] * m)}
        p[f"{bone}.{side}"] = d


def side(p, bone, sd, r):
    m = 1 if sd == "L" else -1
    p[f"{bone}.{sd}"] = {"r": (r[0], r[1] * m, r[2] * m)}


def ease(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def back_out(x, k=1.70158):
    x = np.clip(x, 0, 1) - 1
    return 1 + (k + 1) * x ** 3 + k * x ** 2


def lerp_pose(a, b, w):
    out = {}
    for k in set(a) | set(b):
        pa, pb = a.get(k, {}), b.get(k, {})
        d = {}
        for ch, dv in (("r", (0, 0, 0)), ("t", (0, 0, 0)), ("s", (1, 1, 1))):
            va, vb = np.asarray(pa.get(ch, dv), float), np.asarray(pb.get(ch, dv), float)
            if ch in pa or ch in pb:
                d[ch] = tuple(va + (vb - va) * w)
        out[k] = d
    return out


def keyed(keys, t, easing=ease):
    """keys: list of (time, pose). Piecewise eased interpolation."""
    if t <= keys[0][0]:
        return keys[0][1]
    for i, ((t0, p0), (t1, p1)) in enumerate(zip(keys, keys[1:])):
        if t <= t1:
            w = (t - t0) / (t1 - t0)
            e = easing[i] if isinstance(easing, list) else easing
            return lerp_pose(p0, p1, e(w))
    return keys[-1][1]


# ---------------------------------------------------------------- base poses
def p_idle(b=0.0, h=0.0):
    p = {}
    p["hips"] = {"t": (0, 0.004 * b, 0)}
    p["spine"] = {"r": (1.5 * b, 0, 0), "s": (1 + 0.012 * b, 1 + 0.006 * b, 1 + 0.02 * b)}
    p["chest"] = {"r": (-1.0 * b, 0, 0)}
    p["head"] = {"r": (2 * h - 2, 4 * h, 1.5 * h)}
    sym(p, "upperarm", (2 * b, ARM_DOWN[1], ARM_DOWN[2] + 2.5 * b))
    sym(p, "forearm", (0, FORE_DOWN[1] - 3 * b, 0))
    sym(p, "hand", (0, 10, 0))
    sym(p, "thigh", (0, 0, 2))
    sym(p, "shin", (0, 0, 0))
    sym(p, "foot", (0, 0, -2))
    return p


def p_crouch():
    p = {}
    p["hips"] = {"t": (0, -0.11, -0.03), "s": (1.06, 0.94, 1.06)}
    p["spine"] = {"r": (18, 0, 0)}
    p["chest"] = {"r": (8, 0, 0)}
    p["head"] = {"r": (-14, 0, 0)}
    sym(p, "upperarm", (48, -10, -38))
    sym(p, "forearm", (0, -20, 0))
    sym(p, "thigh", (-58, 0, 4))
    sym(p, "shin", (92, 0, 0))
    sym(p, "foot", (-34, 0, 0))
    return p


def p_launch():
    p = {}
    p["hips"] = {"t": (0, 0.05, 0), "s": (0.94, 1.08, 0.94)}
    p["spine"] = {"r": (-8, 0, 0)}
    p["chest"] = {"r": (-6, 0, 0)}
    p["head"] = {"r": (-12, 0, 0)}
    sym(p, "upperarm", (-10, 0, 108))
    sym(p, "forearm", (0, 0, 18))
    sym(p, "thigh", (-8, 0, 3))
    sym(p, "shin", (12, 0, 0))
    sym(p, "foot", (34, 0, 0))
    return p


def p_tuck(w=0.0):
    p = {}
    p["hips"] = {"r": (-28, 0, 0)}
    p["spine"] = {"r": (30 + 2 * w, 0, 0)}
    p["chest"] = {"r": (22, 0, 0)}
    p["neck"] = {"r": (8, 0, 0)}
    p["head"] = {"r": (-4, 0, 0)}
    sym(p, "upperarm", (-52, -26, -20 + 2 * w))
    sym(p, "forearm", (0, -100, 0))
    sym(p, "hand", (0, -25, 0))
    sym(p, "thigh", (-96, 0, 30))
    sym(p, "shin", (138, 0, 0))
    sym(p, "foot", (26, 0, 0))
    return p


def p_fall(w=0.0, w2=0.0):
    p = {}
    p["hips"] = {"r": (0, 0, 0)}
    p["spine"] = {"r": (-14, 0, 0)}
    p["chest"] = {"r": (-6, 0, 0)}
    p["head"] = {"r": (-6, 0, 0)}
    side(p, "upperarm", "L", (0, 0, 112 + 16 * w))
    side(p, "upperarm", "R", (0, 0, 112 - 16 * w))
    side(p, "forearm", "L", (0, 0, 22 + 22 * w2))
    side(p, "forearm", "R", (0, 0, 22 - 22 * w2))
    sym(p, "hand", (0, 0, 10))
    side(p, "thigh", "L", (-82 + 6 * w, 0, 12))
    side(p, "thigh", "R", (-82 - 6 * w, 0, 12))
    sym(p, "shin", (14, 0, 0))
    sym(p, "foot", (12, 0, 0))
    return p


def p_impact():
    p = {}
    p["hips"] = {"t": (0, -0.07, 0), "s": (1.24, 0.76, 1.24)}
    p["spine"] = {"r": (-26, 0, 0)}
    p["chest"] = {"r": (-8, 0, 0)}
    p["head"] = {"r": (-22, 0, 0)}
    sym(p, "upperarm", (-10, 0, 82))
    sym(p, "forearm", (0, 0, 34))
    sym(p, "hand", (0, 0, 20))
    sym(p, "thigh", (-104, 0, 34))
    sym(p, "shin", (4, 0, 0))
    sym(p, "foot", (-18, 0, 0))
    return p


def p_rebound():
    p = p_impact()
    p["hips"] = {"t": (0, 0.0, 0), "s": (0.93, 1.09, 0.93)}
    p["spine"] = {"r": (-14, 0, 0)}
    p["head"] = {"r": (-8, 0, 0)}
    sym(p, "upperarm", (-10, 0, 96))
    sym(p, "thigh", (-96, 0, 26))
    return p


def p_sit(b=0.0):
    p = {}
    p["hips"] = {"t": (0, 0.0, 0)}
    p["spine"] = {"r": (-4 + 1.5 * b, 0, 0), "s": (1 + 0.01 * b, 1, 1 + 0.015 * b)}
    p["chest"] = {"r": (2, 0, 0)}
    p["head"] = {"r": (-4, 6 * b, 0)}
    sym(p, "upperarm", (-40, -14, -22))
    sym(p, "forearm", (0, -30, 0))
    sym(p, "hand", (20, 0, 0))
    sym(p, "thigh", (-88, 0, 16))
    sym(p, "shin", (24, 0, 0))
    sym(p, "foot", (6, 0, 0))
    return p


# ---------------------------------------------------------------- clips
def a_idle(t, L):
    ph = TAU * t / L
    return p_idle(np.sin(ph), np.sin(ph * 0.5))


def a_jump(t, L):
    return keyed([(0.0, p_idle()), (0.12, p_crouch()), (0.28, p_launch()), (L, p_tuck())], t,
                 [ease, back_out, ease])


def a_tuck(t, L):
    return p_tuck(np.sin(TAU * t / L))


def a_fall(t, L):
    ph = TAU * t / L
    return p_fall(np.sin(ph), np.sin(ph * 2))


def a_smash(t, L):
    return keyed([(0.0, p_fall()), (0.05, p_impact()), (0.16, p_rebound()), (0.34, p_sit(0)), (L, p_sit(0))], t,
                 [ease, ease, back_out, ease])


def a_sit(t, L):
    return p_sit(np.sin(TAU * t / L))


def a_victory(t, L):
    ph = TAU * t / L
    s, c = np.sin(ph), np.cos(ph)
    bounce = np.abs(np.sin(ph))
    p = {}
    p["hips"] = {"t": (0, 0.045 * bounce - 0.03, 0), "r": (0, 14 * s, 0),
                 "s": (1 + 0.04 * (1 - bounce), 1 - 0.04 * (1 - bounce), 1 + 0.04 * (1 - bounce))}
    p["spine"] = {"r": (-6, -6 * s, 5 * s)}
    p["chest"] = {"r": (-4, 0, 3 * c)}
    p["head"] = {"r": (-10, 0, 8 * s)}
    side(p, "upperarm", "L", (0, 0, 108 + 14 * s))
    side(p, "upperarm", "R", (0, 0, 108 - 14 * s))
    side(p, "forearm", "L", (0, 0, 18 + 12 * c))
    side(p, "forearm", "R", (0, 0, 18 - 12 * c))
    sym(p, "hand", (0, 0, 10))
    sym(p, "thigh", (-22 * (1 - bounce), 0, 5))
    sym(p, "shin", (40 * (1 - bounce), 0, 0))
    sym(p, "foot", (-18 * (1 - bounce), 0, 0))
    return p


def a_fail(t, L):
    ph = TAU * t / L
    p = {}
    p["spine"] = {"r": (-12, 0, 6 * np.sin(ph))}
    p["head"] = {"r": (-18, 0, 0)}
    side(p, "upperarm", "L", (-360 * t / L, 0, 70))
    side(p, "upperarm", "R", (-360 * t / L + 180, 0, 70))
    sym(p, "forearm", (0, 0, 25))
    side(p, "thigh", "L", (-35 + 40 * np.sin(ph * 2), 0, 12))
    side(p, "thigh", "R", (-35 - 40 * np.sin(ph * 2), 0, 12))
    side(p, "shin", "L", (35 + 25 * np.cos(ph * 2), 0, 0))
    side(p, "shin", "R", (35 - 25 * np.cos(ph * 2), 0, 0))
    return p


def a_sad(t, L):
    ph = TAU * t / L
    b = np.sin(ph)
    p = p_idle(b * 0.5, 0)
    p["spine"] = {"r": (10, 0, 0)}
    p["chest"] = {"r": (10, 0, 0)}
    p["neck"] = {"r": (12, 0, 0)}
    p["head"] = {"r": (18, 6 * b, 0)}
    sym(p, "upperarm", (6, -10, -40))
    sym(p, "forearm", (0, -6, 0))
    return p


# name: (fn, length, loop)
CLIPS = {
    "idle": (a_idle, 2.4, True),
    "jump": (a_jump, 0.42, False),
    "tuck": (a_tuck, 0.6, True),
    "fall": (a_fall, 0.5, True),
    "smash": (a_smash, 0.7, False),
    "sit": (a_sit, 2.0, True),
    "victory": (a_victory, 0.9, True),
    "fail": (a_fail, 0.8, True),
    "sad": (a_sad, 2.4, True),
}
FPS = 30
