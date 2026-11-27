"""Strongman - shop ka pehla naya character (Rahul ka 4-view reference, Nov 2026).

v2: ADULT proportions (Rahul: "bachcha jaisa dikh raha hai"): lambe pair, lamba dhad, chhota sir
(~1/5.5 body), kamar 0.86 par (Squeezy Man 0.60). Skin gori aur ek jaisi (halki AO, laali band).

Muscular body (pecs, 6-pack, bade kandhe/biceps, V-shape peeth, mote quads/calves),
lambe ghunghraale baal, chhoti ghani daadhi-moonchh, laal briefs safed piping, nange pair.
Fruit todne par (f: 0 -> 1) muscles ke upar pet nikalta hai.

Bones ke naam/kram Squeezy Man jaise hain (same 9 animations chalti hain), sirf jagah (J) alag.
Game mein: kamar ki unchai HIP_Y = J["hips"].y (player.gd ko per-character chahiye).

Sir / chehra / baal / daadhi "head-space" mein likhe hain (Squeezy-size sir, centre HEAD_C_H) aur
_hs() se HEAD_K guna chhote karke nayi gardan par lagte hain.
Units ~ metre, Y upar, chehra +Z, pair y=0.  Banana:  CHAR=character_strongman
"""
import numpy as np
from sdf import (sphere, ellipsoid, capsule, smin, smax, mirror_x)
from mesh import rot_euler
import character as SM          # haath ka shape (local frame) Squeezy Man se

L = SM.L

# ---------------------------------------------------------------- skeleton (adult)
J = {
    "root":        (0.0, 0.0, 0.0),
    "hips":        (0.0, 0.86, -0.01),
    "spine":       (0.0, 1.04, 0.0),
    "chest":       (0.0, 1.22, 0.0),
    "neck":        (0.0, 1.40, -0.01),
    "head":        (0.0, 1.47, 0.0),
    "head_end":    (0.0, 1.80, 0.0),
    "upperarm.L":  (0.215, 1.355, -0.01),
    "forearm.L":   (0.43, 1.115, -0.005),
    "hand.L":      (0.60, 0.915, 0.025),
    "hand_end.L":  (0.69, 0.80, 0.05),
    "thigh.L":     (0.115, 0.82, 0.0),
    "shin.L":      (0.13, 0.46, 0.025),
    "foot.L":      (0.135, 0.095, -0.005),
    "toe_end.L":   (0.14, 0.03, 0.17),
}
for k in list(J):
    if k.endswith(".L"):
        x, y, z = J[k]
        J[k[:-2] + ".R"] = (-x, y, z)
J = {k: np.array(v) for k, v in J.items()}
HIP_Y = float(J["hips"][1])

# ---------------------------------------------------------------- rang / look
MAT = {
    "skin":   dict(color=(1.0, 0.79, 0.64), rough=0.45, spec=0.22),        # gora, garam cartoon
    "trunks": dict(color=(0.93, 0.07, 0.09), rough=0.4, spec=0.3),
    "band":   dict(color=(0.98, 0.95, 0.93), rough=0.5, spec=0.15),
    "hair":   dict(color=(0.47, 0.32, 0.27), rough=0.42, spec=0.3),       # gehra chocolate-bhoora (reference)
    "brow":   dict(color=(0.36, 0.24, 0.2), rough=0.6, spec=0.05),
    "iris":   dict(color=(0.3, 0.17, 0.08), rough=0.15, spec=0.6),
}
FAT_RELAX = 10        # build.py: mota shape relax (silwat/lakeer na bane)
AO_MIN = 0.93         # bahut halki chhaanv: mota hone par purani chhaanv pet par kaali lakeer na bane
BLUSH = True          # Squeezy Man jaisi gulabi laali (jagah: BLUSH_SPOTS, sir banne ke baad neeche)
TARGET = {"body": 15000, "hair": 6000, "band": 1400}

# ---------------------------------------------------------------- head-space -> asli jagah
HEAD_K = 0.85                                  # cartoon: sir thoda bada (Squeezy size ka 0.85)
HEAD_C_H = np.array([0.0, 1.4, 0.0])           # head-space mein sir ka centre
HEAD_C = np.array([0.0, 1.635, 0.0])           # asli sir ka centre
EYE_L_H = np.array([0.068, 1.412, 0.158])
EYE_RAD_H = np.array([0.046, 0.046, 0.034])


def _to_real(p):
    return HEAD_C + (np.asarray(p) - HEAD_C_H) * HEAD_K


def _hs(fn):
    """head-space SDF ko asli jagah par: chhota karo aur nayi gardan par rakho."""
    return lambda P, f=0.0: HEAD_K * fn((P - HEAD_C) / HEAD_K + HEAD_C_H, f)


EYE_L = _to_real(EYE_L_H)
EYE_R = EYE_L * [-1, 1, 1]
EYE_RAD = EYE_RAD_H * HEAD_K
IRIS_SCALE = 0.85 * HEAD_K  # cartoon: badi, chamakdar putli
LID_KEEP = 0.22             # khuli, dosti bhari aankhein
EYE_ROT_L = rot_euler(x=-0.04, y=0.25)
EYE_ROT_R = rot_euler(x=-0.04, y=-0.25)
MOUTH_CY = float(_to_real([0, 1.262, 0])[1])
# Laali (rig.vertex_colors): (jagah, radius, kitni). Sir wali jagah head-space se asli mein.
_HK = HEAD_K
BLUSH_SPOTS = [(_to_real([0, 1.336, 0.255]), 0.05 * _HK, 0.5)]                    # naak ki nok
for _sx in (1, -1):
    BLUSH_SPOTS += [
        (_to_real([0.11 * _sx, 1.32, 0.15]), 0.07 * _HK, 0.55),                      # gaal
        (_to_real([0.19 * _sx, 1.36, 0.0]), 0.06 * _HK, 0.35),                       # kaan
        (np.array([0.115 * _sx, 1.255, 0.2]), 0.02, 0.45),                           # seena
        # ghutne / kohni ki laali nahi: dhoop mein gande dhabbe jaisi lagti thi (Rahul)
    ]   # rig.py face_morphs (mouth_open) ke liye


def _front_groove(P, x0, y0, y1, zmin, depth, width):
    """SDF me chhoti si naali (+ve jodne se surface andar dabti hai)."""
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    in_y = np.clip(1 - np.abs((y - (y0 + y1) / 2) / ((y1 - y0) / 2)), 0, 1) ** 0.5
    return depth * np.exp(-((x - x0) / width) ** 2) * in_y * (z > zmin)


# ---------------------------------------------------------------- body
def arm_L(P, f):
    s, e, w = J["upperarm.L"], J["forearm.L"], J["hand.L"]
    up = capsule(P, s + [0.0, -0.005, 0], e, L(0.104, 0.112, f), L(0.078, 0.086, f))
    bi = sphere(P, L(s, e, 0.5) + [0, 0, 0.038], 0.1 + 0.006 * f)          # gol bada bicep
    tri = capsule(P, L(s, e, 0.15) + [0.01, 0, -0.035], L(s, e, 0.6) + [0, 0, -0.032], 0.088 + 0.008 * f, 0.06)
    a = smin(up, smin(bi, tri, 0.03), 0.03)
    fa = capsule(P, e, w, L(0.08, 0.088, f), L(0.055, 0.06, f))
    br = sphere(P, L(e, w, 0.3) + [0.005, 0, 0.012], 0.088)                    # mota gol forearm
    fa = smin(fa, br, 0.025)
    return smin(a, fa, 0.03)


def leg_L(P, f):
    h, k, a = J["thigh.L"], J["shin.L"], J["foot.L"]
    th = capsule(P, h + [0.0, 0.03, 0], k, L(0.132, 0.165, f), L(0.08, 0.094, f))
    quad = capsule(P, L(h, k, 0.15) + [0.014, 0, 0.035], L(h, k, 0.8) + [0.006, 0, 0.03], 0.105 + 0.008 * f, 0.07)
    vmo = sphere(P, L(h, k, 0.86) + [-0.03, 0, 0.032], 0.05)
    ham = capsule(P, L(h, k, 0.18) + [0, 0, -0.04], L(h, k, 0.82) + [0, 0, -0.03], 0.098, 0.066)
    th = smin(th, smin(quad, smin(vmo, ham, 0.03), 0.03), 0.035)
    # ghutna: patla (bachchon jaisa gol-mol nahi)
    sh = capsule(P, k, a, L(0.066, 0.08, f), L(0.046, 0.052, f))
    calf = ellipsoid(P, L(k, a, 0.27) + [0.006, 0, -0.03], [0.074 + 0.01 * f, 0.12, 0.07 + 0.01 * f])
    calf_in = ellipsoid(P, L(k, a, 0.32) + [-0.018, 0, -0.026], [0.06, 0.1, 0.062])
    sh = smin(sh, smin(calf, calf_in, 0.02), 0.035)
    leg = smin(th, sh, 0.035)
    # nange pair, ungliyon ke saath
    fx = a[0] + 0.003
    foot = ellipsoid(P, [fx, 0.062, 0.055], [0.064, 0.05, 0.13])
    foot = smin(foot, ellipsoid(P, [fx, 0.075, -0.015], [0.052, 0.06, 0.06]), 0.03)
    for i, (dx, rr) in enumerate([(-0.032, 0.02), (-0.008, 0.017), (0.014, 0.0155), (0.032, 0.014), (0.048, 0.012)]):
        foot = smin(foot, sphere(P, [fx + dx - 0.008, 0.033, 0.172 - abs(dx) * 0.6 - i * 0.004], rr), 0.01)
    foot = smax(foot, -P[..., 1] + 0.016, 0.01)
    return smin(leg, foot, 0.04)


def torso(P, f):
    zf = L(0.01, 0.07, f)
    rz = L(0.15, 0.32, f)
    pelvis = ellipsoid(P, [0, 0.875, -0.01], [L(0.19, 0.25, f), 0.15, L(0.15, 0.2, f)])
    abd = ellipsoid(P, [0, L(1.03, 1.01, f), zf], [L(0.155, 0.3, f), L(0.21, 0.26, f), rz])     # patli kamar
    chest = ellipsoid(P, [0, 1.24, 0.0], [L(0.32, 0.33, f), 0.2, L(0.19, 0.2, f)])          # chaudi chhaati
    t = smin(pelvis, abd, 0.06)
    t = smin(t, chest, 0.08)
    lats = mirror_x(lambda Q: ellipsoid(Q, [0.16, 1.16, -0.045], [0.11, 0.17, 0.1]))(P)
    t = smin(t, lats, 0.05)
    obl = mirror_x(lambda Q: ellipsoid(Q, [0.15, 1.05, 0.06], [0.065, 0.1, 0.08]))(P)
    t = smin(t, obl, 0.04)
    pec = mirror_x(lambda Q: ellipsoid(Q, [0.11, 1.265, 0.11], [0.15, 0.1, 0.092 + 0.01 * f]))(P)
    t = smin(t, pec, 0.025)
    zfront = zf + rz - 0.012
    for y in (1.15, 1.078, 1.006):
        ab = mirror_x(lambda Q, y=y: ellipsoid(Q, [0.045, y, zfront - 0.008 - 0.25 * f], [0.046, 0.034, 0.026]))(P)
        t = smin(t, ab, 0.02)
    tr = mirror_x(lambda Q: capsule(Q, [0.0, 1.4, -0.04], [0.18, 1.375, -0.03], 0.1, 0.095))(P)
    t = smin(t, tr, 0.05)
    delt = mirror_x(lambda Q: ellipsoid(Q, [0.255, 1.35, 0.0], [0.142, 0.13, 0.14]))(P)       # bade gol kandhe
    t = smin(t, delt, 0.035)
    neck = capsule(P, [0, 1.3, -0.01], [0, 1.5, 0.0], L(0.078, 0.092, f))
    t = smin(t, neck, 0.04)
    butt = mirror_x(lambda Q: ellipsoid(Q, [0.088, L(0.86, 0.85, f), L(-0.085, -0.115, f)],
                                        [L(0.115, 0.16, f), L(0.125, 0.16, f), L(0.11, 0.155, f)]))(P)
    t = smin(t, butt, 0.04)
    lh = mirror_x(lambda Q: ellipsoid(Q, [L(0.14, 0.23, f), 0.99, -0.02], [0.05 + 0.08 * f, 0.07 + 0.03 * f, 0.08 + 0.07 * f]))(P)
    t = smin(t, lh, 0.05)
    t = smax(t, -sphere(P, [0, 0.965, zf + rz - 0.004], 0.013), 0.01)       # naabhi
    t = t + _front_groove(P, 0.0, 0.95, 1.2, 0.08, 0.006 * (1 - f), 0.012)
    zb = -P[..., 2]
    t = t + 0.007 * (1 - f) * np.exp(-(P[..., 0] / 0.016) ** 2) * (zb > 0.08) * np.clip(1 - np.abs((P[..., 1] - 1.16) / 0.2), 0, 1)
    return t


def body_no_arms(P, f):
    t = torso(P, f)
    legs = mirror_x(lambda Q: leg_L(Q, f))(P)
    return smin(t, legs, 0.05)


def body(P, f=0.0):
    b = body_no_arms(P, f)
    arms = mirror_x(lambda Q: arm_L(Q, f))(P)
    b = smin(b, arms, 0.04)
    return smin(b, head(P, f), 0.025)


# ---------------------------------------------------------------- briefs
def waist_plane(P):
    return P[..., 1] - (0.925 - 0.08 * P[..., 2])


def leg_cut_y(P):
    ax = np.abs(P[..., 0])
    front = 0.735 + 0.85 * np.clip(ax - 0.045, 0, None)
    back = 0.765 + 0.35 * np.clip(ax - 0.05, 0, None)
    s = np.clip((P[..., 2] + 0.05) / 0.15, 0, 1)
    return back + (front - back) * s


def trunks(P, f=0.0):
    b = body_no_arms(P, f)
    shell = np.maximum(b - 0.014, -(b + 0.006))
    d = smax(shell, waist_plane(P) + 0.016, 0.004)
    d = smax(d, leg_cut_y(P) - P[..., 1], 0.004)
    return d


def waistband(P, f=0.0):
    b = body_no_arms(P, f)
    shell = np.maximum(b - 0.019, -(b + 0.004))
    w = waist_plane(P)
    top = np.maximum(w, -w - 0.02)
    lc = leg_cut_y(P) - P[..., 1]
    legp = np.maximum(np.maximum(lc, -lc - 0.012), w)
    return smax(shell, np.minimum(top, legp), 0.003)


# ================================================================ HEAD-SPACE (Squeezy-size sir)
def _L(a, b, t):
    return a + (b - a) * t


def _head_h(P, f=0.0):
    cran = ellipsoid(P, HEAD_C_H, [0.185, 0.215, 0.2])
    jaw = ellipsoid(P, [0, 1.29, 0.045], [_L(0.165, 0.2, f), 0.14, 0.165])
    h = smin(cran, jaw, 0.06)
    h = smin(h, ellipsoid(P, [0, 1.205, 0.1], [0.085, 0.06, 0.09]), 0.04)              # thodi
    h = smin(h, mirror_x(lambda Q: sphere(Q, [0.105, 1.355, 0.125], 0.055))(P), 0.04)   # gaal ki haddi
    h = smin(h, mirror_x(lambda Q: capsule(Q, [0.025, 1.468, 0.168], [0.122, 1.47, 0.138], 0.03))(P), 0.035)
    nose = smin(capsule(P, [0, 1.45, 0.182], [0, 1.345, 0.236], 0.021), sphere(P, [0, 1.336, 0.232], 0.03), 0.02)
    nose = smin(nose, mirror_x(lambda Q: sphere(Q, [0.026, 1.322, 0.214], 0.022))(P), 0.015)
    h = smin(h, nose, 0.02)
    ear = mirror_x(lambda Q: ellipsoid(Q, [0.19, 1.36, -0.01], [0.03, 0.058, 0.045]))(P)
    ear_in = mirror_x(lambda Q: ellipsoid(Q, [0.21, 1.36, 0.0], [0.018, 0.038, 0.028]))(P)
    h = smin(h, smax(ear, -ear_in, 0.008), 0.02)
    # gardan ka plug (body ki gardan me ghus kar jod chhupata hai)
    h = smin(h, capsule(P, [0, 1.12, -0.01], [0, 1.25, 0.0], 0.108), 0.04)
    sock = mirror_x(lambda Q: ellipsoid(Q, EYE_L_H, [0.045, 0.042, 0.03]))(P)
    return smax(h, -sock, 0.012)


def _mouth_region_h(P):
    """Cartoon band muskaan: daadhi ke beech mudi hui lakeer, kone upar (U jaisi)."""
    x, y = P[..., 0], P[..., 1]
    cy = 1.262
    smile_y = cy - 0.006 + 0.028 * (x / 0.062) ** 2           # beech neeche, kone upar
    line = np.abs(y - smile_y) - (0.0055 - 0.003 * (x / 0.062) ** 2)   # beech mein moti, kone patle
    return np.maximum(line, np.abs(x) - 0.062)


def _mouth_h(P, f=0.0):
    return smax(np.abs(_head_h(P, f) - 0.0015) - 0.0025, _mouth_region_h(P), 0.002)


def _teeth_h(P, f=0.0):
    """Upar ke daant: munh ke andhere wale hisse ke aage (thoda bahar), taaki muskaan mein safed dikhen."""
    s = np.abs(_head_h(P, f) + 0.0028) - 0.0016
    band = np.maximum(-(P[..., 1] - 1.262) - 0.013, _mouth_region_h(P) + 0.0018)
    return smax(s, band, 0.002)


def _tongue_h(P, f=0.0):
    s = np.abs(_head_h(P, f) - 0.003) - 0.002
    t = ellipsoid(P * [1, 1, 0], [0.0, 1.252, 0.0], [0.03, 0.014, 1.0])
    return smax(s, np.maximum(t, _mouth_region_h(P) + 0.004), 0.002)


def _lock(P, a, b, c, r0, r1):
    """Ek lat: a -> b -> c, aakhir me chhota curl."""
    s1 = capsule(P, a, b, r0, (r0 + r1) / 2)
    s2 = capsule(P, b, c, (r0 + r1) / 2, r1)
    curl = sphere(P, np.asarray(c) + [0, 0.012, 0.0], r1 * 1.25)
    return smin(smin(s1, s2, 0.03), curl, 0.02)


def _leaf(P, a, b, c, w):
    """Patti jaisi nukeeli lat: jad (a) se beech (b) tak chaudi, phir nok (c) par patli."""
    return smin(capsule(P, a, b, w * 0.6, w), capsule(P, b, c, w, 0.004), 0.02)


def _hair_h(P, f=0.0):
    """Cartoon baal (Rahul ka reference): moti nukeeli latein, maathe par bangs, side mein kaan dhakti
    latein jinke sire bahar mude, peeche gardan tak parat, upar ek khadi mudi lat (ahoge)."""
    hd = _head_h(P, f)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    # scalp ki parat (maathe par bangs dhakte hain, peeche gardan tak)
    edge_y = np.where(z > 0.05, 1.52, 1.24 + 0.5 * np.clip(z + 0.05, 0, None))
    rise = np.clip((y - edge_y) / 0.07, 0, 1)
    d = smax(hd - (0.006 + 0.034 * rise * rise * (3 - 2 * rise)), edge_y - y, 0.012)
    L_ = []
    # bangs: maathe par aage girti latein (beech wali lambi)
    for x0, ty, dx in ((-0.14, 1.49, -0.03), (-0.075, 1.465, -0.01), (0.0, 1.452, 0.01), (0.07, 1.468, 0.02), (0.135, 1.49, 0.035)):
        L_.append(([x0 * 0.4, 1.615, 0.08], [x0 * 0.9, 1.56, 0.19], [x0 + dx, ty, 0.225], 0.056))
    # side: kaan dhakti latein + bahar mude sire
    for sx in (1.0, -1.0):
        L_.append(([0.15 * sx, 1.57, 0.06], [0.215 * sx, 1.43, 0.06], [0.215 * sx, 1.3, 0.1], 0.05))
        L_.append(([0.17 * sx, 1.56, -0.03], [0.23 * sx, 1.41, -0.04], [0.27 * sx, 1.3, -0.02], 0.058))
        L_.append(([0.17 * sx, 1.5, -0.1], [0.24 * sx, 1.4, -0.11], [0.3 * sx, 1.36, -0.1], 0.04))      # bahar ko flick
        L_.append(([0.13 * sx, 1.62, 0.02], [0.22 * sx, 1.58, 0.05], [0.29 * sx, 1.55, 0.07], 0.035))  # upar side flick
    # upar se charon taraf phaili latein (parat)
    for i in range(9):
        ang = -2.6 + 5.2 * i / 8.0
        dirv = np.array([np.sin(ang), 0.0, -np.cos(ang)])
        base = HEAD_C_H + [0, 0.24, -0.02]
        mid = HEAD_C_H + dirv * 0.17 + [0, 0.18, 0]
        tip = HEAD_C_H + dirv * 0.25 + [0, 0.06 + 0.03 * np.cos(i * 1.7), 0]
        L_.append((base, mid, tip, 0.06))
    # peeche: gardan tak parat-dar nukeeli latein
    for x0 in (-0.16, -0.1, -0.035, 0.035, 0.1, 0.16):
        L_.append(([x0 * 0.7, 1.6, -0.1], [x0 * 1.05, 1.45, -0.215], [x0 * 1.15, 1.22, -0.17], 0.064))
    for a_, b_, c_, w_ in L_:
        d = smin(d, _leaf(P, np.array(a_, float), np.array(b_, float), np.array(c_, float), w_), 0.03)
    # ahoge: upar ek khadi mudi lat + do chhote kaante
    ah = smin(capsule(P, [0.0, 1.6, 0.0], [0.01, 1.71, 0.01], 0.022, 0.013), capsule(P, [0.01, 1.71, 0.01], [0.06, 1.77, 0.07], 0.013, 0.003), 0.015)
    ah = np.minimum(ah, capsule(P, [-0.04, 1.6, 0.03], [-0.1, 1.67, 0.07], 0.02, 0.003))
    ah = np.minimum(ah, capsule(P, [0.05, 1.6, -0.03], [0.11, 1.65, -0.01], 0.018, 0.003))
    d = smin(d, ah, 0.02)
    # halki strand lines
    d = d + 0.0025 * np.sin(x * 70 + z * 50) * np.sin(y * 30)
    # chehra khula (bangs bhauhon ke upar ruk jaate)
    d = smax(d, -ellipsoid(P, [0, 1.3, 0.17], [0.15, 0.165, 0.13]), 0.02)
    return np.maximum(d, -(hd + 0.004))


def _beard_h(P, f=0.0):
    hd = _head_h(P, f)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    ax = np.abs(x)
    shell = np.maximum(hd - 0.017, -(hd + 0.003))
    d = smax(shell, y - (1.312 + 0.075 * np.clip((ax - 0.05) / 0.13, 0, 1)), 0.008)
    d = smax(d, -z - 0.01, 0.012)
    d = smax(d, 1.14 - y, 0.012)
    d = smin(d, ellipsoid(P, [0, 1.198, 0.118], [0.068, 0.05, 0.058]), 0.03)
    d = smin(d, mirror_x(lambda Q: capsule(Q, [0.01, 1.312, 0.218], [0.07, 1.293, 0.19], 0.0105, 0.007))(P), 0.012)
    d = smax(d, -ellipsoid(P, [0, 1.262, 0.22], [0.075, 0.024, 0.07]), 0.006)    # muskaan ke liye jagah (honth dikhen)
    d = d + 0.0028 * np.sin(x * 95) * np.sin(y * 80) + 0.002 * np.sin(z * 70 + x * 40)
    return np.maximum(d, -(hd + 0.003))


def _brows_h(P, f=0.0):
    return mirror_x(lambda Q: smin(capsule(Q, [0.022, 1.474, 0.19], [0.075, 1.484, 0.186], 0.016, 0.019),
                                   capsule(Q, [0.075, 1.484, 0.186], [0.125, 1.474, 0.156], 0.019, 0.011), 0.01))(P)


# ---------------------------------------------------------------- asli jagah wale (pipeline yahi use karti hai)
head = _hs(_head_h)
mouth = _hs(_mouth_h)
teeth = _hs(_teeth_h)
tongue = _hs(_tongue_h)
beard = _hs(_beard_h)
brows = _hs(_brows_h)
_hair_real = _hs(_hair_h)


def hair(P, f=0.0):
    # peeth/kandhon ke andar na ghuse
    return np.maximum(_hair_real(P, f), -(torso(P, f) + 0.012))


def _hand_frame(s="L"):
    w = J[f"hand.{s}"]
    d = J[f"hand_end.{s}"] - w
    d = d / np.linalg.norm(d)
    x = np.array([0, 0, 1.0]) - d[2] * d
    x /= np.linalg.norm(x)
    return w, np.stack([x, d, np.cross(x, d)], axis=1)


def hands(P, f=0.0):
    w, R = _hand_frame("L")
    return mirror_x(lambda Q: SM.hand_L_local((Q - w) @ R, f + 0.45))(P)


# ---------------------------------------------------------------- build.py ke liye parts
ORDER = ["body", "trunks", "band", "hair", "brows", "mouth", "teeth", "tongue", "hands", "eyes"]   # daadhi nahi (Rahul)
SHELL_REFS = {}
_hy = HEAD_C[1]


def part_args(VOX):
    fy = lambda y: float(_to_real([0, y, 0])[1])        # head-space y -> asli y
    return [
        ("body", body, [-0.8, -0.02, -0.42], [0.8, 1.86, 0.48], VOX * 0.8, "skin"),
        ("trunks", trunks, [-0.34, 0.65, -0.34], [0.34, 1.04, 0.4], VOX * 0.8, "trunks"),
        ("band", waistband, [-0.34, 0.65, -0.34], [0.34, 1.04, 0.4], VOX * 0.6, "band"),
        ("hair", hair, [-0.32, fy(1.15), -0.3], [0.32, fy(1.85), 0.3], VOX * 0.55, "hair"),
        ("brows", brows, [-0.13, fy(1.44), 0.08], [0.13, fy(1.52), 0.18], 0.0028, "brow", 3, False),
        ("mouth", mouth, [-0.06, fy(1.22), 0.1], [0.06, fy(1.31), 0.22], 0.0024, "mouth", 2),
        ("teeth", teeth, [-0.06, fy(1.22), 0.1], [0.06, fy(1.31), 0.22], 0.0024, "teeth", 2),
        ("tongue", tongue, [-0.06, fy(1.22), 0.1], [0.06, fy(1.31), 0.22], 0.0024, "tongue", 2),
        ("hands", hands, [-0.85, 0.6, -0.2], [0.85, 1.05, 0.25], 0.0045, "skin"),
    ]
