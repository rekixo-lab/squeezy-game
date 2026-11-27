"""Polar Bear - shop ka paanchwa character (Lion ki jagah, Rahul, Nov 2026).

Gol-matol cartoon polar bear: safed-cream fur, chhote gol kaan, bear jaisa lamba thoothna,
kaali naak, gehri bhoori aankhein, muskurata munh, chhoti gol poonch, panjon par gehre nakhun.
Panda ka base (same skeleton = Squeezy Man, hip 0.6); rang paint() se.
Banana:  CHAR=character_polarbear
"""
import numpy as np
from sdf import (sphere, ellipsoid, capsule, smin, smax, mirror_x)
from mesh import rot_euler
import character as SM

L = SM.L
J = SM.J
HIP_Y = 0.6

FUR = np.array([0.98, 0.97, 0.94])          # safed-cream
FUR_SHADE = np.array([0.86, 0.88, 0.92])     # neeche/andar halka thanda saaya
CLAW = np.array([0.32, 0.3, 0.32])
NOSE = np.array([0.16, 0.14, 0.16])          # kaali naak

MAT = {
    "skin":   dict(color=tuple(FUR), rough=0.75, spec=0.12),       # rang paint() deta hai
    "iris":   dict(color=(0.42, 0.24, 0.12), rough=0.2, spec=0.5),    # gehri bhoori aankhein
    "mouth":  dict(color=(0.55, 0.12, 0.18), rough=0.6, spec=0.1),
    "tongue": dict(color=(0.98, 0.5, 0.55), rough=0.5, spec=0.2),
}
AO_MIN = 0.86            # halki chhaanv: mota hone par silwat/dhabba na bane
FAT_RELAX = 10
SMILE_W = 0.075
SMILE_D = 0.045
BLUSH = True          # gaal par halki gulabi laali (BLUSH_SPOTS, file ke aakhir mein)
TARGET = {"body": 14000, "hands": 2400}

# ---------------------------------------------------------------- body
def arm_L(P, f):
    s, e, w = J["upperarm.L"], J["forearm.L"], J["hand.L"]
    up = capsule(P, s + [-0.01, -0.01, 0], e, L(0.105, 0.115, f), L(0.088, 0.095, f))
    fa = capsule(P, e, w, L(0.088, 0.095, f), L(0.075, 0.08, f))
    return smin(up, fa, 0.03)


def leg_L(P, f):
    h, k, a = J["thigh.L"], J["shin.L"], J["foot.L"]
    th = capsule(P, h + [0.0, 0.03, 0], k, L(0.15, 0.17, f), L(0.11, 0.12, f))
    sh = capsule(P, k, a + [0, 0.02, 0], L(0.11, 0.12, f), L(0.1, 0.105, f))
    leg = smin(th, sh, 0.04)
    # gol paw: chapta talva, aage halka sa ubhaar (ungliyan)
    paw = ellipsoid(P, [0.15, 0.06, 0.04], [0.095, 0.06, 0.13])
    for dx in (-0.045, -0.015, 0.015, 0.045):
        paw = smin(paw, sphere(P, [0.15 + dx, 0.04, 0.15 - abs(dx) * 0.5], 0.032), 0.02)
    paw = smax(paw, -P[..., 1] + 0.014, 0.012)
    return smin(leg, paw, 0.04)


def torso(P, f):
    pelvis = ellipsoid(P, [0, 0.6, -0.01], [L(0.27, 0.31, f), 0.2, L(0.22, 0.26, f)])
    belly = ellipsoid(P, [0, 0.74, L(0.05, 0.09, f)], [L(0.3, 0.36, f), L(0.3, 0.34, f), L(0.28, 0.36, f)])
    chest = ellipsoid(P, [0, 0.99, -0.01], [L(0.29, 0.31, f), 0.18, L(0.21, 0.23, f)])
    t = smin(pelvis, belly, 0.08)
    t = smin(t, chest, 0.1)
    sh = mirror_x(lambda Q: capsule(Q, [0.0, 1.06, -0.02], [0.2, 1.03, -0.02], 0.12, 0.11))(P)
    t = smin(t, sh, 0.06)
    butt = mirror_x(lambda Q: ellipsoid(Q, [0.1, 0.6, -0.1], [0.16, 0.17, 0.16]))(P)
    t = smin(t, butt, 0.05)
    # gardan nahi dikhti: mota jod sir tak
    t = smin(t, capsule(P, [0, 1.0, -0.01], [0, 1.2, 0.0], 0.17), 0.06)
    tail = sphere(P, [0, 0.62, L(-0.27, -0.3, f)], 0.065)
    return smin(t, tail, 0.03)


def body_no_arms(P, f):
    return smin(torso(P, f), mirror_x(lambda Q: leg_L(Q, f))(P), 0.05)


def body(P, f=0.0):
    b = smin(body_no_arms(P, f), mirror_x(lambda Q: arm_L(Q, f))(P), 0.05)
    return smin(b, head(P, f), 0.05)


# ---------------------------------------------------------------- head
HEAD_C = np.array([0.0, 1.4, 0.0])
EYE_L = np.array([0.085, 1.44, 0.188])
EYE_R = EYE_L * [-1, 1, 1]
EYE_RAD = np.array([0.047, 0.052, 0.036])
EYE_ROT_L = rot_euler(x=-0.05, y=0.32)
EYE_ROT_R = rot_euler(x=-0.05, y=-0.32)
IRIS_SCALE = 1.1
LID_KEEP = 0.4
NOSE_C = np.array([0.0, 1.36, 0.318])
MOUTH_CY = 1.272            # munh thoothne ke neeche (rig.py face_morphs bhi yahi use karta hai)
EAR_L = np.array([0.19, 1.6, -0.03])


def head(P, f=0.0):
    cran = ellipsoid(P, HEAD_C + [0, 0.03, 0], [0.27, 0.24, 0.225])
    cheeks = mirror_x(lambda Q: ellipsoid(Q, [0.15, 1.3, 0.05], [L(0.165, 0.18, f), 0.135, 0.155]))(P)
    h = smin(cran, cheeks, 0.08)
    muzzle = smin(ellipsoid(P, [0, 1.31, 0.18], [0.115, 0.09, 0.12]), ellipsoid(P, [0, 1.33, 0.26], [0.075, 0.06, 0.07]), 0.04)   # lamba bear thoothna
    h = smin(h, muzzle, 0.05)
    nose = ellipsoid(P, NOSE_C, [0.05, 0.032, 0.03])
    nose = smin(nose, mirror_x(lambda Q: sphere(Q, [0.02, 1.352, 0.312], 0.024))(P), 0.01)   # dil jaisi naak
    h = smin(h, nose, 0.025)
    ear = mirror_x(lambda Q: ellipsoid(Q, EAR_L, [0.068, 0.064, 0.045]))(P)
    ear_in = mirror_x(lambda Q: ellipsoid(Q, EAR_L + [0, -0.005, 0.03], [0.04, 0.036, 0.025]))(P)
    h = smin(h, smax(ear, -ear_in, 0.012), 0.03)
    h = smin(h, capsule(P, [0, 1.1, -0.01], [0, 1.25, 0.0], 0.16), 0.05)
    sock = mirror_x(lambda Q: ellipsoid(Q, EYE_L, [0.052, 0.057, 0.041]))(P)
    return smax(h, -sock, 0.012)


def _smile_top(x):
    """Muskaan ki upar wali lakeer: beech mein seedhi, kone upar."""
    return MOUTH_CY - 0.004 + 0.032 * (x / SMILE_W) ** 2


def mouth_region(P):
    """Khush khula smile (tarbooz ki phaank jaisa): upar lakeer kone upar, neeche gol."""
    x, y = P[..., 0], P[..., 1]
    u2 = np.clip((x / SMILE_W) ** 2, 0, 1)
    top = _smile_top(x)
    bot = top - SMILE_D * (1 - u2)
    return np.maximum(np.maximum(y - top, bot - y), np.abs(x) - SMILE_W)


def mouth(P, f=0.0):
    return smax(np.abs(head(P, f) - 0.0015) - 0.0025, mouth_region(P), 0.002)


def teeth(P, f=0.0):
    """Upar ke daant: muskaan ki upar wali patti."""
    s = np.abs(head(P, f) - 0.003) - 0.002
    band = np.maximum((_smile_top(P[..., 0]) - 0.013) - P[..., 1], mouth_region(P) + 0.004)
    return smax(s, band, 0.002)


def tongue(P, f=0.0):
    """Neeche gulabi jeebh."""
    s = np.abs(head(P, f) - 0.003) - 0.002
    t = ellipsoid(P * [1, 1, 0], [0.0, MOUTH_CY - SMILE_D * 0.72, 0.0], [SMILE_W * 0.5, SMILE_D * 0.4, 1.0])
    return smax(s, np.maximum(t, mouth_region(P) + 0.004), 0.002)


def hands(P, f=0.0):
    # mote gol panje (Squeezy ka haath, zyada mota)
    return mirror_x(lambda Q: SM.hand_L(Q, f + 0.6))(P)


# ---------------------------------------------------------------- rang (paint)
def _soft(d, w=0.012):
    """d < 0 andar = 1, bahar = 0, kinara halka narm (fur jaisa)."""
    return np.clip(0.5 - d / (2 * w), 0, 1)


def paint(part, V, Cc):
    if part not in ("body", "hands"):
        return Cc
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    # fur ki halki dhaariyan + neeche / pair par thoda thanda saaya
    streak = 0.5 + 0.5 * np.sin(x * 55 + np.sin(y * 9) * 3 + z * 30)
    shade = np.clip((0.55 - y) / 0.5, 0, 1) * 0.5
    out = FUR[None, :] * (1 - 0.012 * streak[:, None])     # dhaariyan bahut halki (daag na lagen)
    out = out * (1 - shade[:, None]) + FUR_SHADE[None, :] * shade[:, None]
    if part == "body":
        ns = _soft(ellipsoid(V, NOSE_C, [0.052, 0.036, 0.04]), 0.006) * (y > 1.25)
        claws = np.zeros(len(V))
        for dx in (-0.045, -0.015, 0.015, 0.045):
            claws = np.maximum(claws, _soft(mirror_x(lambda Q, dx=dx: sphere(Q, [0.15 + dx, 0.03, 0.18 - abs(dx) * 0.5], 0.012))(V), 0.004))
        for mk, colr in ((ns, NOSE), (claws, CLAW)):
            out = out * (1 - mk[:, None]) + colr[None, :] * mk[:, None]
    return out


# ---------------------------------------------------------------- parts
ORDER = ["body", "mouth", "teeth", "tongue", "hands", "eyes"]
SHELL_REFS = {}


def part_args(VOX):
    return [
        ("body", body, [-0.85, -0.02, -0.42], [0.85, 1.72, 0.5], VOX * 0.8, "skin"),
        ("mouth", mouth, [-0.13, 1.19, 0.12], [0.13, 1.34, 0.33], 0.003, "mouth", 2),
        ("teeth", teeth, [-0.13, 1.2, 0.12], [0.13, 1.34, 0.33], 0.003, "teeth", 2),
        ("tongue", tongue, [-0.13, 1.19, 0.12], [0.13, 1.32, 0.33], 0.003, "tongue", 2),
        ("hands", hands, [-0.92, 0.42, -0.22], [0.92, 0.98, 0.27], 0.0045, "skin"),
    ]


# ---------------------------------------------------------------- laali (rig.vertex_colors)
BLUSH_SPOTS = [(np.array([0.14 * s, 1.31, 0.17]), 0.055, 0.45) for s in (1, -1)] + [(EAR_L * [s, 1, 1] + [0, -0.005, 0.03], 0.035, 0.6) for s in (1, -1)]
