"""Lion - shop ka chautha naya character (Rahul ka 4-view reference, Nov 2026).

Gol-matol cartoon sher: sunehra-naarangi fur, cream pet / muzzle / haath / panje, badi laal-naarangi
nukeeli ayaal (sir ke charon taraf, seene par V aur peeth par neeche), gol kaan ayaal se bahar,
gehri bhauhen, bhoori aankhein, gehri bhoori naak, muzzle par moonchh ke bindu, muskaan,
poonch jiske sire par laal guchha, panjon par gehre nakhun.

Skeleton Squeezy Man wala (cartoon) -> game ki unchaiyan same (hip 0.6).
Ayaal = "hair" part (sir ke saath rigid). Rang paint() se. Fat par pet aur gol.
Banana:  CHAR=character_lion
"""
import numpy as np
from sdf import (sphere, ellipsoid, capsule, smin, smax, mirror_x)
from mesh import rot_euler
import character as SM

L = SM.L
J = SM.J
HIP_Y = 0.6

FUR = np.array([0.99, 0.72, 0.24])
CREAM = np.array([1.0, 0.9, 0.7])
MANE = np.array([0.97, 0.56, 0.22])         # game ki lighting mein laal-naarangi
MANE_DARK = np.array([0.86, 0.44, 0.16])
NOSE = np.array([0.42, 0.24, 0.18])
DARK = np.array([0.5, 0.3, 0.2])          # bhauhen, nakhun, moonchh ke bindu

MAT = {
    "skin":   dict(color=tuple(FUR), rough=0.8, spec=0.1),
    "hair":   dict(color=tuple(MANE), rough=0.6, spec=0.2),
    "iris":   dict(color=(0.6, 0.34, 0.14), rough=0.3, spec=0.3),
    "mouth":  dict(color=(0.45, 0.16, 0.12), rough=0.6, spec=0.1),
    "tongue": dict(color=(0.95, 0.48, 0.45), rough=0.5, spec=0.2),
}
AO_MIN = 0.82
BLUSH = False
TARGET = {"body": 14500, "hair": 6000, "hands": 2400}


# ---------------------------------------------------------------- body
def arm_L(P, f):
    s, e, w = J["upperarm.L"], J["forearm.L"], J["hand.L"]
    up = capsule(P, s + [-0.01, -0.01, 0], e, L(0.11, 0.12, f), L(0.092, 0.1, f))
    fa = capsule(P, e, w, L(0.092, 0.1, f), L(0.074, 0.08, f))
    return smin(up, fa, 0.03)


def leg_L(P, f):
    h, k, a = J["thigh.L"], J["shin.L"], J["foot.L"]
    th = capsule(P, h + [0.0, 0.03, 0], k, L(0.15, 0.17, f), L(0.11, 0.12, f))
    sh = capsule(P, k, a + [0, 0.02, 0], L(0.11, 0.12, f), L(0.1, 0.105, f))
    leg = smin(th, sh, 0.04)
    paw = ellipsoid(P, [0.15, 0.06, 0.05], [0.1, 0.06, 0.135])
    for dx in (-0.05, -0.017, 0.017, 0.05):                    # 4 gol ungliyan
        paw = smin(paw, sphere(P, [0.15 + dx, 0.042, 0.165 - abs(dx) * 0.45], 0.034), 0.018)
    paw = smax(paw, -P[..., 1] + 0.014, 0.012)
    return smin(leg, paw, 0.04)


TAIL = [np.array(p) for p in ([0, 0.56, -0.25], [0.03, 0.42, -0.36], [0.07, 0.25, -0.42], [0.1, 0.12, -0.45])]
TUFT_C = np.array([0.11, 0.07, -0.46])


def tail(P, f):
    d = capsule(P, TAIL[0], TAIL[1], 0.04, 0.035)
    d = smin(d, capsule(P, TAIL[1], TAIL[2], 0.035, 0.03), 0.02)
    d = smin(d, capsule(P, TAIL[2], TAIL[3], 0.03, 0.028), 0.02)
    tuft = ellipsoid(P, TUFT_C, [0.07, 0.09, 0.07])
    return smin(d, tuft, 0.03)


def HIPS_ONLY(V):
    """rig.py: poonch sirf kamar ke saath hile (pair ke saath nahi)."""
    d = tail(V, 0.0)
    return np.clip(0.5 - (d - 0.02) / 0.04, 0, 1) * (V[:, 2] < -0.22)


def torso(P, f):
    pelvis = ellipsoid(P, [0, 0.6, -0.01], [L(0.27, 0.31, f), 0.2, L(0.22, 0.26, f)])
    belly = ellipsoid(P, [0, 0.74, L(0.05, 0.09, f)], [L(0.3, 0.36, f), L(0.31, 0.34, f), L(0.28, 0.36, f)])
    chest = ellipsoid(P, [0, 1.0, -0.01], [L(0.3, 0.31, f), 0.18, L(0.21, 0.23, f)])
    t = smin(pelvis, belly, 0.08)
    t = smin(t, chest, 0.1)
    t = smin(t, mirror_x(lambda Q: capsule(Q, [0.0, 1.07, -0.02], [0.21, 1.03, -0.02], 0.13, 0.12))(P), 0.06)
    t = smin(t, mirror_x(lambda Q: ellipsoid(Q, [0.1, 0.6, -0.1], [0.16, 0.17, 0.16]))(P), 0.05)
    t = smin(t, capsule(P, [0, 1.0, -0.01], [0, 1.2, 0.0], 0.16), 0.06)
    return smin(t, tail(P, f), 0.03)


def body_no_arms(P, f):
    return smin(torso(P, f), mirror_x(lambda Q: leg_L(Q, f))(P), 0.05)


def body(P, f=0.0):
    b = smin(body_no_arms(P, f), mirror_x(lambda Q: arm_L(Q, f))(P), 0.05)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    b = b + 0.0012 * np.sin(y * 70 + np.sin(x * 23) * 2) * np.sin(x * 60 + z * 40)
    return smin(b, head(P, f), 0.04)


# ---------------------------------------------------------------- head
HEAD_C = np.array([0.0, 1.4, 0.0])
EYE_L = np.array([0.078, 1.44, 0.175])
EYE_R = EYE_L * [-1, 1, 1]
EYE_RAD = np.array([0.046, 0.05, 0.036])
EYE_ROT_L = rot_euler(x=-0.05, y=0.28)
EYE_ROT_R = rot_euler(x=-0.05, y=-0.28)
IRIS_SCALE = 1.0
LID_KEEP = 0.38
MOUTH_CY = 1.262
NOSE_C = np.array([0.0, 1.352, 0.262])
EAR_L = np.array([0.185, 1.585, 0.0])


def head(P, f=0.0):
    cran = ellipsoid(P, HEAD_C + [0, 0.02, 0], [0.215, 0.215, 0.2])
    h = smin(cran, mirror_x(lambda Q: ellipsoid(Q, [0.1, 1.32, 0.09], [L(0.12, 0.14, f), 0.11, 0.12]))(P), 0.07)
    # muzzle: do gol gaddiyan (moonchh wali) + thodi
    pads = mirror_x(lambda Q: sphere(Q, [0.048, 1.3, 0.2], 0.062))(P)
    h = smin(h, pads, 0.03)
    h = smin(h, ellipsoid(P, [0, 1.245, 0.16], [0.07, 0.05, 0.07]), 0.03)
    h = smin(h, ellipsoid(P, [0, 1.38, 0.2], [0.06, 0.07, 0.06]), 0.04)        # naak ka pul
    nose = smin(ellipsoid(P, NOSE_C, [0.05, 0.03, 0.032]), ellipsoid(P, NOSE_C + [0, -0.02, -0.005], [0.03, 0.02, 0.025]), 0.015)
    h = smin(h, nose, 0.02)
    brow = mirror_x(lambda Q: capsule(Q, [0.03, 1.5, 0.18], [0.125, 1.505, 0.15], 0.025))(P)
    h = smin(h, brow, 0.035)
    ear = mirror_x(lambda Q: ellipsoid(Q, EAR_L, [0.07, 0.07, 0.045]))(P)
    ear_in = mirror_x(lambda Q: ellipsoid(Q, EAR_L + [0, -0.005, 0.035], [0.045, 0.045, 0.03]))(P)
    h = smin(h, smax(ear, -ear_in, 0.012), 0.03)
    h = smin(h, capsule(P, [0, 1.1, -0.01], [0, 1.25, 0.0], 0.15), 0.05)
    sock = mirror_x(lambda Q: ellipsoid(Q, EYE_L, [0.05, 0.054, 0.04]))(P)
    return smax(h, -sock, 0.012)


def mouth_region(P):
    """Halki band muskaan, muzzle ki gaddiyon ke neeche."""
    x, y = P[..., 0], P[..., 1]
    cy = MOUTH_CY
    e = (np.sqrt((x / 0.085) ** 2 + ((y - cy) / 0.026) ** 2) - 1.0) * 0.026
    upper = (y - cy) - 0.006 + 0.045 * (x / 0.085) ** 2
    lower = -(y - cy) - 0.012 + 0.03 * (x / 0.085) ** 2
    return np.maximum(np.maximum(e, upper), lower)


def mouth(P, f=0.0):
    return smax(np.abs(head(P, f) - 0.0015) - 0.0025, mouth_region(P), 0.002)


def teeth(P, f=0.0):
    s = np.abs(head(P, f) - 0.003) - 0.002
    return smax(s, np.maximum(-(P[..., 1] - MOUTH_CY) - 0.008, mouth_region(P) + 0.003), 0.002)


def tongue(P, f=0.0):
    s = np.abs(head(P, f) - 0.003) - 0.002
    t = ellipsoid(P * [1, 1, 0], [0.0, MOUTH_CY - 0.012, 0.0], [0.035, 0.01, 1.0])
    return smax(s, np.maximum(t, mouth_region(P) + 0.003), 0.002)


def hands(P, f=0.0):
    return mirror_x(lambda Q: SM.hand_L(Q, f + 0.5))(P)


# ---------------------------------------------------------------- ayaal (mane)
def _lock(P, a, b, c, r0, r1=0.014):
    """Ek behti lat: a (jad) -> b (bahar) -> c (nok, patli). Do capsule, narm jod."""
    a, b, c = np.asarray(a, float), np.asarray(b, float), np.asarray(c, float)
    rm = (r0 + r1) * 0.62
    return smin(capsule(P, a, b, r0, rm), capsule(P, b, c, rm, r1), 0.03)


MANE_C = HEAD_C + [0, 0.0, -0.03]


def _mane_locks():
    """Saari laton ki (a, b, c, r0) list - ek baar banti hai."""
    c = MANE_C
    L_ = []
    # 1) aage: chehre ke charon taraf 20 latein, bahar nikal kar neeche mudti
    n = 22
    for i in range(n):
        t = 2 * np.pi * i / n + np.pi / 2            # upar se shuru
        d2 = np.array([np.cos(t), np.sin(t)])
        j = 0.025 * np.sin(i * 2.7)
        down = 0.08 + (0.1 if d2[1] < -0.55 else 0.0)  # neeche wali lambi (daadhi)
        base = c + [d2[0] * 0.19, d2[1] * 0.2, 0.05]
        mid = c + [d2[0] * 0.34, d2[1] * 0.33 - 0.03, 0.0]
        tip = c + [d2[0] * (0.47 + j), d2[1] * 0.43 - down, -0.04]
        L_.append((base, mid, tip, 0.09))
    # 1b) doosri parat: pehli ke beech, thodi peeche aur choti -> ghani ayaal
    for i in range(n):
        t = 2 * np.pi * (i + 0.5) / n + np.pi / 2
        d2 = np.array([np.cos(t), np.sin(t)])
        base = c + [d2[0] * 0.17, d2[1] * 0.18, -0.02]
        mid = c + [d2[0] * 0.3, d2[1] * 0.29 - 0.03, -0.06]
        tip = c + [d2[0] * 0.4, d2[1] * 0.36 - 0.07, -0.11]
        L_.append((base, mid, tip, 0.085))
    # 2) upar ki khadi latein (choti)
    for x, h, zz in ((-0.07, 0.4, 0.02), (0.01, 0.44, -0.01), (0.09, 0.39, 0.0)):
        L_.append((c + [x * 0.4, 0.2, -0.02], c + [x * 0.8, 0.33, zz + 0.03], c + [x * 1.3, h, zz + 0.06], 0.07))
    # 3) peeche: 4 parat, sir ke peeche se peeth par neeche (beech wali sabse lambi -> V)
    for row in range(4):
        yb = 1.6 - row * 0.11
        cnt = 7 if row < 3 else 5
        for k in range(cnt):
            u = (k - (cnt - 1) / 2) / ((cnt - 1) / 2)          # -1 .. 1
            x = u * (0.2 + row * 0.03)
            base = np.array([x, yb, -0.1 - row * 0.03])
            ln = 0.34 + 0.12 * (1 - abs(u)) + row * 0.03
            mid = base + [u * 0.07, -ln * 0.45, -0.13]
            tip = base + [u * 0.1 * (1 - 0.5 * abs(u)) - u * 0.03, -ln, -0.2 - 0.03 * (1 - abs(u))]
            L_.append((base, mid, tip, 0.082 - row * 0.004))
    # 4) seene par V: jabde se neeche ek nok par
    for k, sx in enumerate((-0.12, -0.06, 0.0, 0.06, 0.12)):
        base = np.array([sx, 1.23, 0.1])
        mid = np.array([sx * 0.7, 1.1, 0.2])
        tip = np.array([sx * 0.25, 0.93 + 0.4 * abs(sx), 0.25])
        L_.append((base, mid, tip, 0.075))
    return L_


_LOCKS = _mane_locks()


def hair(P, f=0.0):
    hd = head(P, f)
    # andar ki phooli bharaai (latein iske upar)
    d = ellipsoid(P, MANE_C + [0, -0.02, -0.06], [0.27, 0.29, 0.24])
    d = smin(d, ellipsoid(P, [0, 1.3, -0.17], [0.24, 0.26, 0.14]), 0.06)       # peeche ki gardan dhakne ko
    for a, b, c, r in _LOCKS:
        d = smin(d, _lock(P, a, b, c, r), 0.035)
    # halki strand lines
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    d = d + 0.0035 * np.sin(x * 48 + z * 40 + y * 6) + 0.002 * np.sin(x * 90 - z * 70)
    # chehra aur kaan khule
    d = smax(d, -ellipsoid(P, [0, 1.36, 0.2], [0.2, 0.23, 0.17]), 0.03)
    d = smax(d, -mirror_x(lambda Q: ellipsoid(Q, EAR_L + [0, 0, 0.03], [0.085, 0.085, 0.07]))(P), 0.02)
    d = np.maximum(d, -(hd + 0.004))
    d = np.maximum(d, -(torso(P, f) + 0.01))
    return d


# ---------------------------------------------------------------- rang (paint)
def _soft(d, w=0.012):
    return np.clip(0.5 - d / (2 * w), 0, 1)


def paint(part, V, Cc):
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    if part == "hair":
        streak = 0.5 + 0.5 * np.sin(x * 48 + z * 40 + y * 6)
        k = 0.45 * streak[:, None]
        out = MANE[None, :] * (1 - k) + MANE_DARK[None, :] * k
        # andar (sir ke paas) thoda gehra, bahar ki nok halki
        r = np.linalg.norm(V - MANE_C, axis=1)
        out = out * (0.88 + 0.12 * np.clip((r - 0.2) / 0.2, 0, 1))[:, None]
        return out
    if part not in ("body", "hands"):
        return Cc
    streak = 0.5 + 0.5 * np.sin(x * 55 + np.sin(y * 9) * 3 + z * 30)
    col = FUR[None, :] * (1 - 0.05 * streak[:, None])
    if part == "hands":
        m = np.ones(len(V))
    else:
        m = np.zeros(len(V))
        m = np.maximum(m, _soft(ellipsoid(V, [0, 0.74, 0.14], [0.25, 0.27, 0.3]), 0.014) * (z > 0.08))      # pet
        m = np.maximum(m, _soft(ellipsoid(V, [0, 1.29, 0.2], [0.13, 0.085, 0.1]), 0.01) * (z > 0.1))       # muzzle
        m = np.maximum(m, _soft(mirror_x(lambda Q: ellipsoid(Q, [0.15, 0.04, 0.08], [0.11, 0.07, 0.17]))(V), 0.012))   # panje
        m = np.maximum(m, _soft(mirror_x(lambda Q: ellipsoid(Q, EAR_L + [0, 0, 0.03], [0.05, 0.05, 0.03]))(V), 0.008))  # kaan andar
    out = col * (1 - m[:, None]) + CREAM[None, :] * m[:, None]
    if part == "body":
        # poonch ka guchha laal
        t = _soft(ellipsoid(V, TUFT_C, [0.08, 0.1, 0.08]), 0.01)
        out = out * (1 - t[:, None]) + MANE[None, :] * t[:, None]
        # naak, bhauhen, moonchh ke bindu, nakhun
        nose = _soft(ellipsoid(V, NOSE_C, [0.058, 0.04, 0.045]), 0.006) * (y > 1.3)
        brow = _soft(mirror_x(lambda Q: capsule(Q, [0.03, 1.502, 0.19], [0.125, 1.508, 0.16], 0.02))(V), 0.006)
        dots = np.zeros(len(V))
        for px, py in ((0.035, 1.305), (0.06, 1.295), (0.045, 1.28), (0.072, 1.31)):
            dots = np.maximum(dots, _soft(mirror_x(lambda Q, px=px, py=py: sphere(Q, [px, py, 0.25], 0.007))(V), 0.003))
        claws = np.zeros(len(V))
        for dx in (-0.05, -0.017, 0.017, 0.05):
            claws = np.maximum(claws, _soft(mirror_x(lambda Q, dx=dx: sphere(Q, [0.15 + dx, 0.03, 0.2 - abs(dx) * 0.45], 0.012))(V), 0.004))
        for mk, colr in ((nose, NOSE), (np.maximum(brow, np.maximum(dots, claws)), DARK)):
            out = out * (1 - mk[:, None]) + colr[None, :] * mk[:, None]
    return out


# ---------------------------------------------------------------- parts
ORDER = ["body", "hair", "mouth", "teeth", "tongue", "hands", "eyes"]
SHELL_REFS = {}


def part_args(VOX):
    return [
        ("body", body, [-0.85, -0.02, -0.56], [0.85, 1.72, 0.5], VOX * 0.8, "skin"),
        ("hair", hair, [-0.5, 0.85, -0.6], [0.5, 1.92, 0.42], VOX * 0.75, "hair"),
        ("mouth", mouth, [-0.12, 1.2, 0.14], [0.12, 1.32, 0.34], 0.003, "mouth", 2),
        ("teeth", teeth, [-0.12, 1.2, 0.14], [0.12, 1.32, 0.34], 0.003, "teeth", 2),
        ("tongue", tongue, [-0.12, 1.2, 0.14], [0.12, 1.32, 0.34], 0.003, "tongue", 2),
        ("hands", hands, [-0.92, 0.42, -0.22], [0.92, 0.98, 0.27], 0.0045, "skin"),
    ]
