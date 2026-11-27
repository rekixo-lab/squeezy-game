"""Squeezy Man - shape definition.

Units ~ metres, Y up, character faces +Z, feet at y=0.
Every shape takes `f` = fatness (0 = starting chubby, 1 = max fat) so the
"fat" blend shape is just the same sculpt evaluated at f=1.
"""
import numpy as np
from sdf import (sphere, ellipsoid, capsule, box, smin, smax, sub, mirror_x)
from mesh import rot_euler

L = lambda a, b, t: a + (b - a) * t  # lerp

# ---------------------------------------------------------------- skeleton
J = {
    "root":        (0.0, 0.0, 0.0),
    "hips":        (0.0, 0.60, -0.01),
    "spine":       (0.0, 0.78, 0.0),
    "chest":       (0.0, 0.96, 0.0),
    "neck":        (0.0, 1.10, -0.01),
    "head":        (0.0, 1.19, 0.0),
    "head_end":    (0.0, 1.62, 0.0),
    "upperarm.L":  (0.215, 1.035, -0.01),
    "forearm.L":   (0.455, 0.875, -0.005),
    "hand.L":      (0.635, 0.725, 0.025),
    "hand_end.L":  (0.735, 0.615, 0.05),
    "thigh.L":     (0.125, 0.555, 0.0),
    "shin.L":      (0.14, 0.305, 0.025),
    "foot.L":      (0.145, 0.095, -0.005),
    "toe_end.L":   (0.15, 0.03, 0.17),
}
for k in list(J):
    if k.endswith(".L"):
        x, y, z = J[k]
        J[k[:-2] + ".R"] = (-x, y, z)
J = {k: np.array(v) for k, v in J.items()}


# ---------------------------------------------------------------- body (skin)
def arm_L(P, f):
    s, e, w = J["upperarm.L"], J["forearm.L"], J["hand.L"]
    a = capsule(P, s + [0.0, -0.005, 0], e, L(0.088, 0.112, f), L(0.068, 0.082, f))
    # bicep / flab under the upper arm
    flab = ellipsoid(P, L(s, e, 0.45) + [0.005, -0.015, -0.01],
                     [L(0.075, 0.1, f), L(0.07, 0.09, f), L(0.075, 0.1, f)])
    a = smin(a, flab, 0.04)
    fa = capsule(P, e, w, L(0.066, 0.08, f), L(0.05, 0.058, f))
    return smin(a, fa, 0.03)


def leg_L(P, f):
    h, k, a, t = J["thigh.L"], J["shin.L"], J["foot.L"], J["toe_end.L"]
    th = capsule(P, h + [0.0, 0.03, 0], k, L(0.13, 0.165, f), L(0.085, 0.098, f))
    sh = capsule(P, k, a, L(0.083, 0.095, f), L(0.056, 0.062, f))
    calf = ellipsoid(P, L(k, a, 0.32) + [0.0, 0, -0.025], [0.075 + 0.012 * f, 0.1, 0.07 + 0.012 * f])
    sh = smin(sh, calf, 0.04)
    leg = smin(th, sh, 0.035)
    foot = ellipsoid(P, [0.148, 0.062, 0.055], [0.068, 0.05, 0.125])
    foot = smin(foot, ellipsoid(P, [0.148, 0.075, -0.015], [0.055, 0.06, 0.06]), 0.03)
    # chunky little toes
    for i, (dx, rr) in enumerate([(-0.032, 0.022), (-0.008, 0.019), (0.014, 0.017), (0.032, 0.015), (0.048, 0.013)]):
        foot = smin(foot, sphere(P, [0.148 + dx - 0.008, 0.035, 0.168 - abs(dx) * 0.6 - i * 0.004], rr), 0.012)
    foot = smax(foot, -P[..., 1] + 0.016, 0.01)  # flat sole
    return smin(leg, foot, 0.04)


def torso(P, f):
    pelvis = ellipsoid(P, [0, 0.62, -0.01], [L(0.25, 0.3, f), 0.2, L(0.2, 0.24, f)])
    belly = ellipsoid(P, [0, L(0.765, 0.75, f), L(0.05, 0.085, f)],
                      [L(0.285, 0.35, f), L(0.27, 0.32, f), L(0.27, 0.36, f)])
    chest = ellipsoid(P, [0, 0.97, -0.005], [L(0.255, 0.285, f), 0.17, L(0.19, 0.215, f)])
    t = smin(pelvis, belly, 0.08)
    t = smin(t, chest, 0.09)
    # moobs
    moob = mirror_x(lambda Q: ellipsoid(Q, [0.105, L(0.965, 0.95, f), L(0.11, 0.125, f)],
                                        [L(0.09, 0.11, f), L(0.08, 0.095, f), L(0.075, 0.09, f)]))(P)
    t = smin(t, moob, 0.05)
    # butt cheeks
    butt = mirror_x(lambda Q: ellipsoid(Q, [0.105, L(0.6, 0.585, f), L(-0.1, -0.13, f)],
                                        [L(0.15, 0.185, f), L(0.16, 0.185, f), L(0.14, 0.175, f)]))(P)
    t = smin(t, butt, 0.05)
    # love handles
    lh = mirror_x(lambda Q: ellipsoid(Q, [L(0.2, 0.245, f), 0.74, -0.03], [0.1 + 0.03 * f, 0.09, 0.14 + 0.03 * f]))(P)
    t = smin(t, lh, 0.06)
    # trapezius / shoulders
    tr = mirror_x(lambda Q: capsule(Q, [0.0, 1.06, -0.02], [0.2, 1.04, -0.015], 0.085, 0.09 + 0.01 * f))(P)
    t = smin(t, tr, 0.06)
    neck = capsule(P, [0, 1.02, -0.01], [0, 1.16, 0.0], L(0.105, 0.125, f))
    t = smin(t, neck, 0.05)
    # belly button
    bb_c = np.array([0, 0.735, L(0.05, 0.085, f) + L(0.27, 0.36, f) - 0.006])
    t = smax(t, -sphere(P, bb_c, 0.017), 0.012)
    # butt crack (subtle groove at the back)
    crack = capsule(P, [0, 0.66, -0.3], [0, 0.48, -0.2], 0.012)
    t = smax(t, -crack, 0.03)
    return t


def body_no_arms(P, f):
    t = torso(P, f)
    legs = mirror_x(lambda Q: leg_L(Q, f))(P)
    return smin(t, legs, 0.05)


def body(P, f=0.0):
    b = body_no_arms(P, f)
    arms = mirror_x(lambda Q: arm_L(Q, f))(P)
    b = smin(b, arms, 0.045)
    return smin(b, head(P, f), 0.03)


# ---------------------------------------------------------------- trunks
def waist_plane(P):
    # top edge of the trunks: low under the belly in front, higher at the back
    return P[..., 1] - (0.70 - 0.32 * P[..., 2])


def trunks(P, f=0.0):
    b = body_no_arms(P, f)
    shell = np.maximum(b - 0.016, -(b + 0.006))   # hollow cloth shell
    top = waist_plane(P) + 0.03           # below the waistband
    legcut = 0.40 - P[..., 1]             # leg openings
    # leg openings slightly angled: lower on the outside
    legcut = (0.405 - 0.25 * (np.abs(P[..., 0]) - 0.14)) - P[..., 1]
    d = smax(shell, top, 0.004)
    d = smax(d, legcut, 0.004)
    return d


def waistband(P, f=0.0):
    b = body_no_arms(P, f)
    shell = np.maximum(b - 0.025, -(b + 0.004))
    w = waist_plane(P)
    band = np.maximum(w, -w - 0.042)
    return smax(shell, band, 0.004)


def drawstring(P, f=0.0):
    zf = L(0.05, 0.085, f) + L(0.27, 0.36, f)  # belly front
    # bow sits just under the belly overhang at the front
    y0 = 0.70 - 0.32 * 0.26
    knot = sphere(P, [0, y0 - 0.025, 0.268 + 0.02 * f], 0.014)
    s1 = capsule(P, [0.008, y0 - 0.03, 0.27 + 0.02 * f], [0.025, y0 - 0.12, 0.27 + 0.025 * f], 0.006)
    s2 = capsule(P, [-0.008, y0 - 0.03, 0.27 + 0.02 * f], [-0.02, y0 - 0.11, 0.272 + 0.025 * f], 0.006)
    return np.minimum(knot, np.minimum(s1, s2))


# ---------------------------------------------------------------- head
HEAD_C = np.array([0.0, 1.38, 0.0])


def head(P, f=0.0):
    cran = ellipsoid(P, HEAD_C, [0.215, 0.225, 0.205])
    jowl = ellipsoid(P, [0, L(1.275, 1.265, f), 0.035], [L(0.205, 0.235, f), L(0.145, 0.16, f), L(0.18, 0.195, f)])
    h = smin(cran, jowl, 0.07)
    chin = ellipsoid(P, [0, L(1.19, 1.175, f), L(0.07, 0.085, f)], [L(0.13, 0.17, f), L(0.06, 0.08, f), L(0.12, 0.14, f)])
    h = smin(h, chin, 0.05)
    # chubby cheeks
    ck = mirror_x(lambda Q: sphere(Q, [L(0.105, 0.12, f), 1.3, L(0.145, 0.155, f)], L(0.075, 0.095, f)))(P)
    h = smin(h, ck, 0.05)
    # brow ridge
    br = mirror_x(lambda Q: capsule(Q, [0.03, 1.462, 0.175], [0.13, 1.468, 0.145], 0.03))(P)
    h = smin(h, br, 0.04)
    # nose: big round bulb
    nose = smin(sphere(P, [0, 1.335, 0.245], 0.05),
                capsule(P, [0, 1.42, 0.2], [0, 1.35, 0.235], 0.025), 0.03)
    nostr = mirror_x(lambda Q: sphere(Q, [0.035, 1.318, 0.225], 0.03))(P)
    nose = smin(nose, nostr, 0.02)
    h = smin(h, nose, 0.025)
    # ears
    ear = mirror_x(lambda Q: ellipsoid(Q, [0.212, 1.35, -0.01], [0.035, 0.065, 0.05]))(P)
    ear_in = mirror_x(lambda Q: ellipsoid(Q, [0.235, 1.35, 0.0], [0.02, 0.042, 0.03]))(P)
    ear = smax(ear, -ear_in, 0.01)
    h = smin(h, ear, 0.02)
    # neck plug (overlaps the body's neck so the seam is hidden)
    h = smin(h, capsule(P, [0, 1.1, -0.01], [0, 1.25, 0.0], L(0.103, 0.123, f)), 0.04)
    # eye sockets: shallow so the eyeballs sit snug
    sock = mirror_x(lambda Q: ellipsoid(Q, EYE_L, [0.058, 0.066, 0.04]))(P)
    h = smax(h, -sock, 0.015)
    return h


# ---------------------------------------------------------------- face parts
EYE_L = np.array([0.077, 1.405, 0.17])
EYE_R = EYE_L * [-1, 1, 1]
EYE_RAD = np.array([0.054, 0.064, 0.042])
EYE_ROT_L = rot_euler(x=-0.05, y=0.28)   # eyes look slightly outward like a real face
EYE_ROT_R = rot_euler(x=-0.05, y=-0.28)


def mouth_region(P):
    """2D (x,y) big open smile, extruded along z; negative inside."""
    x, y = P[..., 0], P[..., 1]
    cy = 1.268
    e = np.sqrt((x / 0.092) ** 2 + ((y - cy) / 0.07) ** 2) - 1.0
    e = e * 0.07
    top = (y - cy) - 0.012 * (1 - (x / 0.092) ** 2)  # upper lip line, slight curve
    upper_lip = (y - cy) - 0.0 + 0.03 * (x / 0.09) ** 2   # corners curl up
    return np.maximum(e, upper_lip)


def mouth(P, f=0.0):
    s = np.abs(head(P, f) - 0.0015) - 0.0025
    return smax(s, mouth_region(P), 0.002)


def teeth(P, f=0.0):
    s = np.abs(head(P, f) - 0.003) - 0.002
    x, y = P[..., 0], P[..., 1]
    cy = 1.268
    band = np.maximum(-(y - cy) - 0.026 + 0.03 * (x / 0.09) ** 2, mouth_region(P) + 0.006)
    return smax(s, band, 0.002)


def tongue(P, f=0.0):
    s = np.abs(head(P, f) - 0.003) - 0.002
    t = ellipsoid(P * [1, 1, 0], [0.012, 1.215, 0.0], [0.05, 0.03, 1.0])
    return smax(s, np.maximum(t, mouth_region(P) + 0.006), 0.002)


def hair(P, f=0.0):
    hd = head(P, f)
    y, z = P[..., 1], P[..., 2]
    # hairline: high on the forehead, down to the nape at the back
    edge_y = np.where(z > 0.02, 1.47 + 0.22 * np.clip(z, 0, 1), 1.27 + 0.5 * np.clip(z + 0.1, 0, None))
    rise = np.clip((y - edge_y) / 0.09, 0, 1)
    thick = 0.004 + 0.026 * rise * rise * (3 - 2 * rise)
    cap = hd - thick
    d = smax(cap, edge_y - y, 0.01)
    # swoopy quiff at the front
    q1 = capsule(P, [0.06, 1.58, 0.05], [-0.04, 1.63, 0.16], 0.075, 0.05)
    q2 = capsule(P, [-0.05, 1.6, 0.0], [-0.11, 1.6, 0.12], 0.06, 0.035)
    q3 = capsule(P, [0.12, 1.55, 0.02], [0.08, 1.6, 0.13], 0.055, 0.03)
    tip = sphere(P, [-0.055, 1.645, 0.175], 0.035)
    quiff = smin(smin(q1, q2, 0.05), smin(q3, tip, 0.04), 0.05)
    d = smin(d, quiff, 0.05)
    # cut away anything below the brow so it never covers the face
    d = smax(d, (1.455 - P[..., 1]) - 2.0 * np.clip(-P[..., 2] + 0.12, 0, None), 0.01)
    # sideburns
    sb = mirror_x(lambda Q: capsule(Q, [0.2, 1.42, 0.05], [0.2, 1.32, 0.06], 0.022, 0.014))(P)
    d = smin(d, sb, 0.02)
    # hollow: hug the scalp instead of being a solid helmet
    d = np.maximum(d, -(head(P, f) + 0.004))
    return d


def brows(P, f=0.0):
    b = mirror_x(lambda Q: smin(capsule(Q, [0.03, 1.487, 0.205], [0.08, 1.503, 0.2], 0.016, 0.019),
                                capsule(Q, [0.08, 1.503, 0.2], [0.127, 1.48, 0.17], 0.019, 0.011), 0.01))(P)
    return b


def hand_L_local(Q, f=0.0):
    """Left hand in local frame: +Y fingers, +X thumb side, +Z back of hand."""
    k = 1.0 + 0.12 * f
    palm = ellipsoid(Q, [0, 0.05, 0], [0.047 * k, 0.055, 0.03 * k])
    h = smin(palm, capsule(Q, [0, -0.01, 0], [0, 0.03, 0], 0.045 * k, 0.045 * k), 0.02)
    fingers = [(-0.028, 0.145, 0.019), (0.0, 0.155, 0.02), (0.028, 0.148, 0.02)]
    for x, ln, r in fingers:
        r = r * k
        a = np.array([x, 0.085, 0.0])
        b = np.array([x * 1.1, 0.085 + (ln - 0.085) * 0.6, -0.012])
        c = np.array([x * 1.15, ln, -0.04])
        h = smin(h, capsule(Q, a, b, r, r * 0.95), 0.012)
        h = smin(h, capsule(Q, b, c, r * 0.95, r * 0.85), 0.008)
    th = smin(capsule(Q, [0.035, 0.02, -0.01], [0.065, 0.06, -0.025], 0.022 * k, 0.02 * k),
              capsule(Q, [0.065, 0.06, -0.025], [0.075, 0.095, -0.04], 0.02 * k, 0.017 * k), 0.008)
    h = smin(h, th, 0.015)
    # wrist stub overlapping the forearm
    h = smin(h, capsule(Q, [0, -0.06, 0], [0, 0.0, 0], 0.05 * k, 0.046 * k), 0.02)
    return h


def hand_frame_L():
    w, e = J["hand.L"], J["forearm.L"]
    d = (J["hand_end.L"] - w)
    d /= np.linalg.norm(d)
    x = np.array([0, 0, 1.0]) - d[2] * d
    x /= np.linalg.norm(x)
    z = np.cross(x, d)
    R = np.stack([x, d, z], axis=1)   # local->world
    return w, R


def hand_L(P, f=0.0):
    w, R = hand_frame_L()
    Q = (P - w) @ R
    return hand_L_local(Q, f)


def hands(P, f=0.0):
    return mirror_x(lambda Q: hand_L(Q, f))(P)


# ---------------------------------------------------------------- flip-flops
def sandal_L(P):
    sole = box(P, [0.15, 0.011, 0.055], [0.072, 0.011, 0.15], 0.01)
    sole = smin(sole, ellipsoid(P, [0.15, 0.011, 0.19], [0.07, 0.011, 0.04]), 0.0)
    sole = smax(sole, ellipsoid(P * [1, 0, 1], [0.15, 0, 0.06], [0.085, 1, 0.175]), 0.01)
    return sole


def _seg2(px, pz, a, b):
    a, b = np.asarray(a, float), np.asarray(b, float)
    ab = b - a
    t = np.clip(((px - a[0]) * ab[0] + (pz - a[1]) * ab[1]) / (ab @ ab), 0, 1)
    return np.hypot(px - a[0] - t * ab[0], pz - a[1] - t * ab[1])


def strap_L(P):
    foot = leg_L(P, 0.0)
    shell = np.maximum(foot - 0.011, -(foot + 0.002))
    px, pz = P[..., 0], P[..., 2]
    v = np.minimum(_seg2(px, pz, (0.128, 0.15), (0.07, 0.04)), _seg2(px, pz, (0.128, 0.15), (0.226, 0.04)))
    s = smax(shell, v - 0.012, 0.004)
    s = smax(s, 0.02 - P[..., 1], 0.004)
    post = capsule(P, [0.128, 0.012, 0.155], [0.128, 0.05, 0.15], 0.007)
    return smin(s, post, 0.008)


def sandals(P, f=0.0):
    return mirror_x(sandal_L)(P)


def straps(P, f=0.0):
    return mirror_x(strap_L)(P)
