"""Minimal numpy software rasterizer for checking the character."""
import numpy as np
from PIL import Image


def look_at(eye, target, up=(0, 1, 0)):
    eye, target, up = (np.asarray(x, float) for x in (eye, target, up))
    f = target - eye
    f /= np.linalg.norm(f)
    r = np.cross(f, up)
    r /= np.linalg.norm(r)
    u = np.cross(r, f)
    M = np.eye(4)
    M[0, :3], M[1, :3], M[2, :3] = r, u, -f
    M[:3, 3] = -M[:3, :3] @ eye
    return M


def render(items, eye, target, size=(512, 640), fov=30, bg=(0.93, 0.95, 0.98),
           light=(-0.45, 0.8, 0.6), ss=2, outline=True):
    """items: list of (V, N, F, colors(n,3), spec)"""
    W, H = size[0] * ss, size[1] * ss
    view = look_at(eye, target)
    f = 1 / np.tan(np.radians(fov) / 2)
    aspect = W / H
    zbuf = np.full((H, W), np.inf)
    img = np.zeros((H, W, 3))
    img[:] = bg
    # vertical gradient bg
    g = np.linspace(0, 1, H)[:, None, None]
    img = img * (1 - 0.12 * g)
    idbuf = np.full((H, W), -1, np.int32)
    L = np.asarray(light, float)
    L /= np.linalg.norm(L)
    eyev = np.asarray(eye, float)
    obj = 0
    for (V, N, F, C, spec) in items:
        obj += 1
        Vh = np.c_[V, np.ones(len(V))] @ view.T
        z = -Vh[:, 2]
        sx = (Vh[:, 0] / z * f / aspect * 0.5 + 0.5) * W
        sy = (0.5 - Vh[:, 1] / z * f * 0.5) * H
        # lighting per vertex (gouraud is fine at our density, plus per-pixel interp)
        Nn = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
        ndl = Nn @ L
        diff = np.clip(ndl, 0, 1)
        # wrap lighting for soft cartoon look
        wrap = np.clip((ndl + 0.35) / 1.35, 0, 1)
        sky = 0.5 + 0.5 * Nn[:, 1]
        amb = 0.32 * sky + 0.16 * (1 - sky)
        Vd = eyev - V
        Vd /= np.linalg.norm(Vd, axis=1, keepdims=True)
        Hh = L + Vd
        Hh /= np.linalg.norm(Hh, axis=1, keepdims=True)
        sp = np.clip((Nn * Hh).sum(1), 0, 1) ** 40 * spec
        rim = (1 - np.clip((Nn * Vd).sum(1), 0, 1)) ** 3 * 0.25
        shade = C * (amb[:, None] + 0.78 * (0.6 * wrap + 0.4 * diff)[:, None]) + sp[:, None] + rim[:, None] * C
        for t in F:
            xs, ys, zs = sx[t], sy[t], z[t]
            if np.any(zs <= 0.01):
                continue
            x0, x1 = int(max(np.floor(xs.min()), 0)), int(min(np.ceil(xs.max()), W - 1))
            y0, y1 = int(max(np.floor(ys.min()), 0)), int(min(np.ceil(ys.max()), H - 1))
            if x0 > x1 or y0 > y1:
                continue
            area = (xs[1] - xs[0]) * (ys[2] - ys[0]) - (xs[2] - xs[0]) * (ys[1] - ys[0])
            if area >= 0:  # backface (screen y down => CCW becomes negative)
                continue
            px, py = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            w0 = ((xs[1] - px) * (ys[2] - py) - (xs[2] - px) * (ys[1] - py)) / area
            w1 = ((xs[2] - px) * (ys[0] - py) - (xs[0] - px) * (ys[2] - py)) / area
            w2 = 1 - w0 - w1
            m = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
            if not m.any():
                continue
            iz = w0 / zs[0] + w1 / zs[1] + w2 / zs[2]
            depth = 1 / iz
            sub = zbuf[y0:y1 + 1, x0:x1 + 1]
            upd = m & (depth < sub)
            if not upd.any():
                continue
            sub[upd] = depth[upd]
            col = (w0[..., None] * shade[t[0]] / zs[0] + w1[..., None] * shade[t[1]] / zs[1]
                   + w2[..., None] * shade[t[2]] / zs[2]) * depth[..., None]
            img[y0:y1 + 1, x0:x1 + 1][upd] = col[upd]
            idbuf[y0:y1 + 1, x0:x1 + 1][upd] = obj
    if outline:
        # depth / object-id edge detection for a cartoon outline
        zb = np.where(np.isinf(zbuf), 1e3, zbuf)
        e = np.zeros((H, W), bool)
        for dy, dx in ((1, 0), (0, 1), (1, 1), (1, -1)):
            a = np.roll(np.roll(zb, dy, 0), dx, 1)
            e |= np.abs(a - zb) > 0.04 * np.minimum(a, zb)
            ia = np.roll(np.roll(idbuf, dy, 0), dx, 1)
            e |= (ia != idbuf) & (np.minimum(ia, idbuf) == -1)
        img[e] = img[e] * 0.25
    img = np.clip(img, 0, 1) ** (1 / 1.0)
    im = Image.fromarray((img * 255).astype(np.uint8))
    return im.resize(size, Image.LANCZOS)


def grid(images, cols):
    w, h = images[0].size
    rows = (len(images) + cols - 1) // cols
    out = Image.new("RGB", (w * cols, h * rows), (255, 255, 255))
    for i, im in enumerate(images):
        out.paste(im, ((i % cols) * w, (i // cols) * h))
    return out
