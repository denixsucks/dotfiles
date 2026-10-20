import math
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

W, H = 1920, 1080
random.seed(7)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def vertical_gradient(size, stops):
    w, h = size
    img = Image.new("RGB", size)
    px = img.load()
    for y in range(h):
        t = y / (h - 1)
        for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
            if p0 <= t <= p1:
                col = lerp(c0, c1, (t - p0) / (p1 - p0))
                break
        for x in range(w):
            px[x, y] = col
    return img


sky = vertical_gradient((W, H), [
    (0.00, (18, 92, 170)),
    (0.35, (60, 160, 225)),
    (0.62, (150, 218, 248)),
    (0.78, (225, 246, 255)),
    (1.00, (240, 250, 255)),
]).convert("RGBA")

glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
g = ImageDraw.Draw(glow)
sun = (int(W * 0.72), int(H * 0.30))
for r, a in ((520, 40), (340, 70), (190, 120), (90, 200)):
    g.ellipse((sun[0] - r, sun[1] - r, sun[0] + r, sun[1] + r), fill=(255, 255, 240, a))
glow = glow.filter(ImageFilter.GaussianBlur(70))
sky = Image.alpha_composite(sky, glow)

rays = Image.new("RGBA", (W, H), (0, 0, 0, 0))
rd = ImageDraw.Draw(rays)
for i in range(14):
    ang = math.radians(-160 + i * 11 + random.uniform(-3, 3))
    spread = math.radians(2.2)
    far = 2600
    p1 = (sun[0] + far * math.cos(ang - spread), sun[1] + far * math.sin(ang - spread))
    p2 = (sun[0] + far * math.cos(ang + spread), sun[1] + far * math.sin(ang + spread))
    rd.polygon([sun, p1, p2], fill=(255, 255, 255, 26))
rays = rays.filter(ImageFilter.GaussianBlur(18))
sky = Image.alpha_composite(sky, rays)

clouds = Image.new("RGBA", (W, H), (0, 0, 0, 0))
cd = ImageDraw.Draw(clouds)
for _ in range(26):
    cx = random.randint(-200, W + 200)
    cy = random.randint(int(H * 0.08), int(H * 0.55))
    for _ in range(6):
        rx, ry = random.randint(90, 220), random.randint(30, 70)
        ox, oy = random.randint(-160, 160), random.randint(-25, 25)
        cd.ellipse((cx + ox - rx, cy + oy - ry, cx + ox + rx, cy + oy + ry), fill=(255, 255, 255, 34))
clouds = clouds.filter(ImageFilter.GaussianBlur(26))
sky = Image.alpha_composite(sky, clouds)


def hill(base_y, amp, freq, phase, top, bottom, shine):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    pts = [(x, base_y - amp * math.sin(x / W * math.pi * freq + phase)) for x in range(0, W + 8, 8)]
    md.polygon(pts + [(W, H), (0, H)], fill=255)
    grad = vertical_gradient((W, H), [(0.0, top), (base_y / H, top), (1.0, bottom)]).convert("RGBA")
    layer.paste(grad, (0, 0), mask)
    hl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hl)
    hd.line(pts, fill=(255, 255, 255, shine), width=10)
    hl = hl.filter(ImageFilter.GaussianBlur(8))
    hl.putalpha(Image.composite(hl.getchannel("A"), Image.new("L", (W, H), 0), mask))
    return Image.alpha_composite(layer, hl)


sky = Image.alpha_composite(sky, hill(int(H * 0.80), 55, 1.6, 0.4, (120, 205, 95), (40, 130, 45), 110))
sky = Image.alpha_composite(sky, hill(int(H * 0.88), 45, 2.3, 2.1, (95, 190, 70), (25, 105, 35), 140))

bubbles = Image.new("RGBA", (W, H), (0, 0, 0, 0))
for _ in range(34):
    r = random.choice([random.randint(10, 30)] * 3 + [random.randint(40, 90)])
    x, y = random.randint(0, W), random.randint(int(H * 0.05), int(H * 0.85))
    b = Image.new("RGBA", (r * 2 + 4, r * 2 + 4), (0, 0, 0, 0))
    bd = ImageDraw.Draw(b)
    bd.ellipse((2, 2, r * 2 + 2, r * 2 + 2), fill=(200, 240, 255, 38), outline=(255, 255, 255, 150), width=max(2, r // 14))
    hr = max(3, r // 3)
    bd.ellipse((r // 2, r // 3, r // 2 + hr, r // 3 + int(hr * 0.7)), fill=(255, 255, 255, 190))
    b = b.filter(ImageFilter.GaussianBlur(max(0.6, r / 40)))
    bubbles.alpha_composite(b, (x - r, y - r))
sky = Image.alpha_composite(sky, bubbles)

out = sys.argv[1] if len(sys.argv) > 1 else "wallpaper.png"
sky.convert("RGB").save(out, optimize=True)
print(out)
