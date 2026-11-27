"""Alligator - shop ka chhatha character (Rahul ka 4-view reference, Nov 2026).

Gol-matol cartoon magarmachh: hari body, peela-hara pet aadi dhaariyon (segments) ke saath,
bada sir, chauda lamba thoothna (sire par nathune), peela neeche ka jabda, upar ubhaar par badi
peeli aankhein, jabde ke kinaare safed daant (muskaan), peeth par sir se poonch tak gehre hare kaante,
moti lambi poonch zameen par, chhote mote pair, 3 ungliyon wale panje.

Skeleton Squeezy Man wala (cartoon) -> game ki unchaiyan same. Rang paint() se.
Poonch sirf kamar ke saath hilti hai (HIPS_ONLY). Fat par pet aur gol.
Banana:  CHAR=character_alligator
"""
import numpy as np
from sdf import (sphere, ellipsoid, capsule, smin, smax, mirror_x)
from mesh import rot_euler
import character as SM

L = SM.L
J = SM.J
HIP_Y = 0.6

GREEN = np.array([0.62, 0.8, 0.32])
DARK_GREEN = np.array([0.38, 0.58, 0.22])
BELLY = np.array([0.93, 0.92, 0.45])
BELLY_LINE = np.array([0.74, 0.74, 0.32])

MAT = {
    "skin":  dict(color=tuple(GREEN), rough=0.55, spec=0.18),     # rang paint() deta hai
    "iris":  dict(color=(1.0, 0.82, 0.08), rough=0.2, spec=0.5),   # peeli aankhein
    "teeth": dict(color=(1.0, 0.99, 0.95), rough=0.3, spec=0.3),
}
AO_MIN = 0.8
BLUSH = False
TARGET = {"body": 15000, "hands": 2000, "fangs": 900}


# ---------------------------------------------------------------- body
def arm_L(P, f):
    s, e, w = J["upperarm.L"], J["forearm.L"], J["hand.L"]
    up = capsule(P, s + [-0.01, -0.01, 0], e, L(0.1, 0.11, f), L(0.085, 0.092, f))
    fa = capsule(P, e, w, L(0.085, 0.092, f), L(0.075, 0.08, f))
    return smin(up, fa, 0.03)


def leg_L(P, f):
    h, k, a = J["thigh.L"], J["shin.L"], J["foot.L"]
    th = capsule(P, h + [0.0, 0.03, 0], k, L(0.155, 0.175, f), L(0.12, 0.13, f))
    sh = capsule(P, k, a + [0, 0.02, 0], L(0.12, 0.13, f), L(0.105, 0.11, f))
    leg = smin(th, sh, 0.04)
    foot = ellipsoid(P, [0.15, 0.06, 0.05], [0.105, 0.06, 0.13])
    for dx in (-0.05, 0.0, 0.05):                              # 3 gol ungliyan
        foot = smin(foot, sphere(P, [0.15 + dx, 0.045, 0.17 - abs(dx) * 0.4], 0.042), 0.018)
    foot = smax(foot, -P[..., 1] + 0.014, 0.012)
    return smin(leg, foot, 0.04)


TAIL = [np.array(p) for p in ([0, 0.58, -0.2], [0, 0.4, -0.36], [0, 0.2, -0.54], [0, 0.08, -0.74], [0, 0.05, -0.86])]
TAIL_R = [0.17, 0.14, 0.1, 0.06, 0.03]


def tail(P, f):
    d = None
    for i in range(len(TAIL) - 1):
        s = capsule(P, TAIL[i], TAIL[i + 1], TAIL_R[i], TAIL_R[i + 1])
        d = s if d is None else smin(d, s, 0.04)
    return smax(d, -P[..., 1] + 0.012, 0.01)            # zameen ke andar nahi


def _spine_pts():
    """Peeth ke kaanton ki jagah: sir ke upar se kamar, phir poonch ke saath."""
    pts = []
    for y, z, r in ((1.62, -0.06, 0.05), (1.53, -0.17, 0.055), (1.4, -0.21, 0.055), (1.22, -0.23, 0.06),
                    (1.07, -0.25, 0.06), (0.92, -0.29, 0.058), (0.77, -0.3, 0.055)):
        pts.append((np.array([0.0, y, z]), r))
    for i, t in enumerate(np.linspace(0.08, 0.92, 6)):
        k = min(int(t * (len(TAIL) - 1)), len(TAIL) - 2)
        u = t * (len(TAIL) - 1) - k
        p = TAIL[k] * (1 - u) + TAIL[k + 1] * u
        rr = TAIL_R[k] * (1 - u) + TAIL_R[k + 1] * u
        pts.append((p + [0, rr * 0.85, 0], 0.045 * (1 - 0.6 * t)))
    return pts


SPINES = _spine_pts()


def spikes(P):
    d = None
    for c, r in SPINES:
        s = ellipsoid(P, c, [r * 0.75, r, r * 1.1])
        d = s if d is None else np.minimum(d, s)
    return d


def torso(P, f):
    pelvis = ellipsoid(P, [0, 0.6, -0.02], [L(0.28, 0.32, f), 0.2, L(0.23, 0.27, f)])
    belly = ellipsoid(P, [0, 0.76, L(0.04, 0.09, f)], [L(0.29, 0.35, f), L(0.32, 0.35, f), L(0.26, 0.35, f)])
    chest = ellipsoid(P, [0, 1.0, -0.02], [L(0.28, 0.3, f), 0.19, L(0.22, 0.24, f)])
    t = smin(smin(pelvis, belly, 0.08), chest, 0.1)
    t = smin(t, mirror_x(lambda Q: capsule(Q, [0.0, 1.06, -0.03], [0.2, 1.03, -0.02], 0.12, 0.11))(P), 0.06)
    t = smin(t, capsule(P, [0, 1.0, -0.02], [0, 1.25, 0.0], 0.18), 0.06)
    t = smin(t, tail(P, f), 0.06)
    return smin(t, spikes(P), 0.02)


def body_no_arms(P, f):
    return smin(torso(P, f), mirror_x(lambda Q: leg_L(Q, f))(P), 0.05)


def body(P, f=0.0):
    b = smin(body_no_arms(P, f), mirror_x(lambda Q: arm_L(Q, f))(P), 0.05)
    # pet ke segments: halki aadi naaliyan (sirf aage, fat par mit jaati hain)
    y, z = P[..., 1], P[..., 2]
    seg = np.exp(-((np.mod(y - 0.5, 0.08) - 0.04) / 0.007) ** 2)
    zone = (z > 0.12) * np.clip(1 - np.abs((y - 0.76) / 0.3), 0, 1) * np.clip(1 - np.abs(P[..., 0]) / 0.2, 0, 1)
    b = b + 0.004 * (1 - f) * seg * zone
    return smin(b, head(P, f), 0.05)


def HIPS_ONLY(V):
    """rig.py: poonch sirf kamar ke saath hile."""
    d = tail(V, 0.0)
    return np.clip(0.5 - (d - 0.02) / 0.04, 0, 1) * (V[:, 2] < -0.3)


# ---------------------------------------------------------------- head
HEAD_C = np.array([0.0, 1.42, 0.0])
EYE_L = np.array([0.105, 1.585, 0.105])
EYE_R = EYE_L * [-1, 1, 1]
EYE_RAD = np.array([0.062, 0.066, 0.05])
EYE_ROT_L = rot_euler(x=-0.15, y=0.18)
EYE_ROT_R = rot_euler(x=-0.15, y=-0.18)
IRIS_SCALE = 1.5
LID_KEEP = 0.55
JAW_Y = 1.318                         # upar-neeche jabde ki lakeer (muskaan)
NOSTRIL_L = np.array([0.055, 1.425, 0.43])


def _snout_edge(t):
    """Thoothne ke kinaare ki ellipse (top view): t = 0 (daayein) .. pi (baayein), aage z bada."""
    return np.array([0.205 * np.cos(t), JAW_Y, 0.13 + 0.27 * np.sin(t)])


def head(P, f=0.0):
    cran = ellipsoid(P, HEAD_C + [0, 0.02, -0.03], [L(0.23, 0.26, f), 0.2, 0.21])
    # aankhon ke ubhaar
    h = smin(cran, mirror_x(lambda Q: sphere(Q, EYE_L + [0, -0.015, -0.03], 0.085))(P), 0.05)
    # upar ka chauda chapta thoothna + sire par nathune ke ubhaar
    snout = ellipsoid(P, [0, 1.375, 0.17], [0.205, 0.085, 0.27])
    h = smin(h, snout, 0.06)
    h = smin(h, mirror_x(lambda Q: sphere(Q, NOSTRIL_L, 0.04))(P), 0.03)
    h = smax(h, -mirror_x(lambda Q: sphere(Q, NOSTRIL_L + [0, 0.018, 0.022], 0.017))(P), 0.008)   # nathune
    # neeche ka jabda (peela), thoda chauda gol
    jaw = ellipsoid(P, [0, 1.255, 0.12], [L(0.22, 0.25, f), 0.085, 0.24])
    h = smin(h, jaw, 0.05)
    # jabde ki lakeer (halki naali) - muskaan
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    line_y = JAW_Y + 0.02 * np.clip(1 - z / 0.3, 0, 1)          # peeche kone upar (muskaan)
    h = h + 0.006 * np.exp(-((y - line_y) / 0.008) ** 2) * (z > -0.02)
    h = smin(h, capsule(P, [0, 1.1, -0.02], [0, 1.28, 0.0], 0.17), 0.05)
    sock = mirror_x(lambda Q: ellipsoid(Q, EYE_L, [0.064, 0.068, 0.054]))(P)
    return smax(h, -sock, 0.01)


def fangs(P, f=0.0):
    """Upar ke jabde ke kinaare safed daant (neeche ko nukeele)."""
    d = None
    for t in np.linspace(0.32, np.pi - 0.32, 9):
        c = _snout_edge(t)
        if abs(np.cos(t)) < 0.25 and np.sin(t) > 0.95:
            continue                                   # beech mein khaali (cartoon)
        s = ellipsoid(P, c + [0, -0.012, 0.0], [0.017, 0.024, 0.017])
        d = s if d is None else np.minimum(d, s)
    return d


def hands(P, f=0.0):
    return mirror_x(lambda Q: SM.hand_L(Q, f + 0.55))(P)


# ---------------------------------------------------------------- rang (paint)
def _soft(d, w=0.012):
    return np.clip(0.5 - d / (2 * w), 0, 1)


def paint(part, V, Cc):
    if part not in ("body", "hands"):
        return Cc
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    out = np.tile(GREEN, (len(V), 1))
    if part == "body":
        # pet: peela plate, aadi dhaariyan (segments)
        bel = _soft(ellipsoid(V, [0, 0.76, 0.14], [0.22, 0.33, 0.3]), 0.012) * (z > 0.06)
        seg = np.exp(-((np.mod(y - 0.5, 0.08) - 0.04) / 0.009) ** 2)          # seedhi aadi lakeerein
        bcol = BELLY[None, :] * (1 - 0.85 * seg[:, None]) + BELLY_LINE[None, :] * 0.85 * seg[:, None]
        out = out * (1 - bel[:, None]) + bcol * bel[:, None]
        # neeche ka jabda peela
        jaw = _soft(ellipsoid(V, [0, 1.255, 0.12], [0.235, 0.075, 0.255]), 0.01) * (y < JAW_Y - 0.004) * (z > -0.05)
        out = out * (1 - jaw[:, None]) + BELLY[None, :] * jaw[:, None]
        # peeth ke kaante gehre hare
        sp = _soft(spikes(V) - 0.008, 0.01)
        out = out * (1 - sp[:, None]) + DARK_GREEN[None, :] * sp[:, None]
        # jabde ki lakeer gehri
        line_y = JAW_Y + 0.02 * np.clip(1 - z / 0.3, 0, 1)
        ln = np.exp(-((y - line_y) / 0.006) ** 2) * (z > 0.0) * (np.abs(y - JAW_Y) < 0.04)
        out = out * (1 - 0.6 * ln[:, None]) + DARK_GREEN[None, :] * 0.6 * ln[:, None]
    return out


# ---------------------------------------------------------------- parts
ORDER = ["body", "fangs", "hands", "eyes"]
SHELL_REFS = {"fangs": head}


def part_args(VOX):
    return [
        ("body", body, [-0.85, -0.02, -0.92], [0.85, 1.72, 0.5], VOX * 0.85, "skin"),
        ("fangs", fangs, [-0.24, 1.26, 0.05], [0.24, 1.34, 0.44], 0.0028, "teeth", 2, False),
        ("hands", hands, [-0.92, 0.42, -0.22], [0.92, 0.98, 0.27], 0.0045, "skin"),
    ]
