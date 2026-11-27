"""Orangutan - shop ka teesra naya character (Rahul ka 4-view reference, Nov 2026).

Gol-matol cartoon orangutan: naarangi-bhoora fur, halke bhoore skin wale hisse (chehra-plate,
kaan, seene ki patti, bada gol pet, haath-pair), sir par baalon ki choti, badi gol bhoori aankhein,
phoola muzzle aur band muskaan. Kapde nahi.

Skeleton Squeezy Man wala (cartoon proportions) -> game ki unchaiyan same (hip 0.6).
Rang paint() se (rig.vertex_colors). Fruit todne par (f: 0 -> 1) pet aur gol.
Banana:  CHAR=character_orangutan
"""
import numpy as np
from sdf import (sphere, ellipsoid, capsule, smin, smax, mirror_x)
from mesh import rot_euler
import character as SM

L = SM.L
J = SM.J
HIP_Y = 0.6

FUR = np.array([0.88, 0.55, 0.26])           # game ki lighting mein naarangi-bhoora
FUR_DARK = np.array([0.74, 0.42, 0.18])
SKIN = np.array([0.99, 0.76, 0.55])
SKIN_DARK = np.array([0.8, 0.52, 0.36])      # aankhon ke aas-paas

MAT = {
    "skin":   dict(color=tuple(FUR), rough=0.8, spec=0.1),       # rang paint() deta hai
    "iris":   dict(color=(0.62, 0.36, 0.16), rough=0.3, spec=0.3),
    "mouth":  dict(color=(0.45, 0.16, 0.12), rough=0.6, spec=0.1),
    "tongue": dict(color=(0.95, 0.48, 0.45), rough=0.5, spec=0.2),
}
AO_MIN = 0.86            # halki chhaanv: mota hone par silwat/dhabba na bane
FAT_RELAX = 10
SMILE_W = 0.095
SMILE_D = 0.04
BLUSH = True          # gaal par halki gulabi laali (BLUSH_SPOTS, file ke aakhir mein)
TARGET = {"body": 14500, "hands": 2400}


# ---------------------------------------------------------------- body
def arm_L(P, f):
    s, e, w = J["upperarm.L"], J["forearm.L"], J["hand.L"]
    up = capsule(P, s + [-0.01, -0.01, 0], e, L(0.11, 0.12, f), L(0.09, 0.098, f))
    fa = capsule(P, e, w, L(0.09, 0.098, f), L(0.07, 0.076, f))
    return smin(up, fa, 0.03)


def leg_L(P, f):
    h, k, a = J["thigh.L"], J["shin.L"], J["foot.L"]
    th = capsule(P, h + [0.0, 0.03, 0], k, L(0.145, 0.165, f), L(0.1, 0.11, f))
    sh = capsule(P, k, a + [0, 0.02, 0], L(0.1, 0.11, f), L(0.08, 0.085, f))
    leg = smin(th, sh, 0.04)
    # chauda chapta pair, lambi ungliyan
    foot = ellipsoid(P, [0.15, 0.05, 0.05], [0.085, 0.05, 0.13])
    for i, (dx, rr) in enumerate([(-0.05, 0.026), (-0.02, 0.022), (0.008, 0.021), (0.034, 0.02), (0.058, 0.018)]):
        foot = smin(foot, capsule(P, [0.15 + dx, 0.032, 0.13], [0.15 + dx * 1.15, 0.026, 0.19 - abs(dx) * 0.4 - i * 0.004], rr), 0.012)
    foot = smax(foot, -P[..., 1] + 0.014, 0.012)
    return smin(leg, foot, 0.04)


def torso(P, f):
    pelvis = ellipsoid(P, [0, 0.6, -0.01], [L(0.27, 0.31, f), 0.2, L(0.22, 0.26, f)])
    belly = ellipsoid(P, [0, 0.74, L(0.05, 0.09, f)], [L(0.3, 0.36, f), L(0.31, 0.34, f), L(0.28, 0.36, f)])
    chest = ellipsoid(P, [0, 1.0, -0.02], [L(0.3, 0.31, f), 0.18, L(0.21, 0.23, f)])
    t = smin(pelvis, belly, 0.08)
    t = smin(t, chest, 0.1)
    sh = mirror_x(lambda Q: capsule(Q, [0.0, 1.07, -0.03], [0.21, 1.03, -0.02], 0.13, 0.12))(P)
    t = smin(t, sh, 0.06)
    butt = mirror_x(lambda Q: ellipsoid(Q, [0.1, 0.6, -0.1], [0.16, 0.17, 0.16]))(P)
    t = smin(t, butt, 0.05)
    return smin(t, capsule(P, [0, 1.0, -0.02], [0, 1.2, 0.0], 0.17), 0.06)


def body_no_arms(P, f):
    return smin(torso(P, f), mirror_x(lambda Q: leg_L(Q, f))(P), 0.05)


def body(P, f=0.0):
    b = smin(body_no_arms(P, f), mirror_x(lambda Q: arm_L(Q, f))(P), 0.05)
    # fur ka halka khurdurapan
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    return smin(b, head(P, f), 0.05)


# ---------------------------------------------------------------- head
HEAD_C = np.array([0.0, 1.4, 0.0])
EYE_L = np.array([0.07, 1.445, 0.205])
EYE_R = EYE_L * [-1, 1, 1]
EYE_RAD = np.array([0.052, 0.056, 0.038])
EYE_ROT_L = rot_euler(x=-0.05, y=0.2)
EYE_ROT_R = rot_euler(x=-0.05, y=-0.2)
IRIS_SCALE = 1.1
LID_KEEP = 0.5
MOUTH_CY = 1.272
FACE_C = np.array([0.0, 1.4, 0.11])          # chehre ki skin-plate
EAR_L = np.array([0.23, 1.43, -0.01])


def head(P, f=0.0):
    cran = ellipsoid(P, HEAD_C + [0, 0.03, -0.02], [0.24, 0.25, 0.22])
    # chehre ki plate (thodi aage nikli) + bhaari bhauhen
    plate = ellipsoid(P, FACE_C + [0, 0.02, 0.0], [0.17, 0.17, 0.13])
    h = smin(cran, plate, 0.05)
    brow = capsule(P, [-0.13, 1.5, 0.18], [0.13, 1.5, 0.18], 0.035)
    h = smin(h, brow, 0.04)
    # bada gol muzzle, beech mein chhoti naak
    muzzle = ellipsoid(P, [0, 1.29, 0.17], [L(0.15, 0.17, f), 0.105, 0.12])
    h = smin(h, muzzle, 0.05)
    nose = mirror_x(lambda Q: ellipsoid(Q, [0.02, 1.37, 0.235], [0.022, 0.016, 0.018]))(P)
    h = smin(h, nose, 0.02)
    h = smax(h, -mirror_x(lambda Q: sphere(Q, [0.022, 1.365, 0.252], 0.008))(P), 0.004)   # nathune
    ear = mirror_x(lambda Q: ellipsoid(Q, EAR_L, [0.045, 0.065, 0.06]))(P)
    ear_in = mirror_x(lambda Q: ellipsoid(Q, EAR_L + [0.03, 0, 0.0], [0.02, 0.04, 0.035]))(P)
    h = smin(h, smax(ear, -ear_in, 0.01), 0.025)
    # sir par baalon ki choti (tuft)
    for ang, ln in [(-0.5, 0.11), (-0.2, 0.15), (0.05, 0.17), (0.3, 0.13), (0.6, 0.1), (0.15, 0.12)]:
        base = HEAD_C + [np.sin(ang) * 0.05, 0.25, -0.02 + 0.03 * np.cos(ang * 3)]
        tip = base + [np.sin(ang) * ln * 0.8, ln, -0.02]
        h = smin(h, capsule(P, base, tip, 0.03, 0.006), 0.03)
    h = smin(h, capsule(P, [0, 1.1, -0.01], [0, 1.25, 0.0], 0.16), 0.05)
    sock = mirror_x(lambda Q: ellipsoid(Q, EYE_L, [0.056, 0.06, 0.042]))(P)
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
    return mirror_x(lambda Q: SM.hand_L(Q, f + 0.45))(P)


# ---------------------------------------------------------------- rang (paint)
def _soft(d, w=0.012):
    return np.clip(0.5 - d / (2 * w), 0, 1)


def _skin_mask(V):
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    # chehra-plate + muzzle (sirf aage)
    face = smin(ellipsoid(V, FACE_C + [0, 0.02, 0.06], [0.16, 0.18, 0.12]),
                ellipsoid(V, [0, 1.29, 0.2], [0.17, 0.12, 0.12]), 0.03)
    m = _soft(face, 0.01) * (z > 0.05)
    # kaan
    m = np.maximum(m, _soft(mirror_x(lambda Q: ellipsoid(Q, EAR_L, [0.06, 0.08, 0.075]))(V), 0.008))
    # pet ka bada oval + seene ki patti (crescent)
    m = np.maximum(m, _soft(ellipsoid(V, [0, 0.74, 0.14], [0.25, 0.25, 0.3]), 0.012) * (z > 0.08))
    chest = smax(ellipsoid(V, [0, 0.99, 0.12], [0.21, 0.07, 0.25]), -ellipsoid(V, [0, 0.93, 0.15], [0.17, 0.07, 0.3]), 0.01)
    m = np.maximum(m, _soft(chest, 0.01) * (z > 0.05))
    # pair (talva + upar) skin
    feet = mirror_x(lambda Q: ellipsoid(Q, [0.15, 0.04, 0.08], [0.1, 0.07, 0.17]))(V)
    m = np.maximum(m, _soft(feet, 0.012))
    return np.clip(m, 0, 1)


def paint(part, V, Cc):
    if part not in ("body", "hands"):
        return Cc
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    # fur: halki dhaariyan (lambi lat jaisi) + upar thoda gehra
    streak = 0.5 + 0.5 * np.sin(x * 55 + np.sin(y * 9) * 3 + z * 30)
    fur = FUR[None, :] * (1 - 0.015 * streak[:, None]) + (FUR_DARK - FUR)[None, :] * 0.25 * np.clip((y[:, None] - 1.0) / 0.6, 0, 1)
    if part == "hands":
        m = np.ones(len(V))
    else:
        m = _skin_mask(V)
    skin = np.tile(SKIN, (len(V), 1))
    # aankhon ke aas-paas gehri skin
    eye_ring = _soft(mirror_x(lambda Q: ellipsoid(Q, EYE_L, [0.075, 0.075, 0.06]))(V), 0.008)
    skin = skin * (1 - eye_ring[:, None]) + SKIN_DARK[None, :] * eye_ring[:, None]
    return fur * (1 - m[:, None]) + skin * m[:, None]


# ---------------------------------------------------------------- parts
ORDER = ["body", "mouth", "teeth", "tongue", "hands", "eyes"]
SHELL_REFS = {}


def part_args(VOX):
    return [
        ("body", body, [-0.85, -0.02, -0.42], [0.85, 1.9, 0.5], VOX * 0.8, "skin"),
        ("mouth", mouth, [-0.14, 1.2, 0.14], [0.14, 1.33, 0.34], 0.003, "mouth", 2),
        ("teeth", teeth, [-0.14, 1.2, 0.14], [0.14, 1.33, 0.34], 0.003, "teeth", 2),
        ("tongue", tongue, [-0.14, 1.2, 0.14], [0.14, 1.33, 0.34], 0.003, "tongue", 2),
        ("hands", hands, [-0.92, 0.42, -0.22], [0.92, 0.98, 0.27], 0.0045, "skin"),
    ]


# ---------------------------------------------------------------- laali (rig.vertex_colors)
BLUSH_SPOTS = [(np.array([0.11 * s, 1.31, 0.22]), 0.045, 0.4) for s in (1, -1)]
