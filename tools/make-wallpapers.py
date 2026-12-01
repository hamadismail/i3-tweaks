#!/usr/bin/env python3
"""
Crimson wallpaper generator — renders the motivational wallpaper set.

    python3 tools/make-wallpapers.py                 # 2560x1440 into Pictures/Wallpapers/
    python3 tools/make-wallpapers.py 1920 1200       # any resolution (e.g. a 16:10 laptop)
    python3 tools/make-wallpapers.py 2560 1440 out/  # custom output folder
    ONLY=ship python3 tools/make-wallpapers.py       # render just one

Needs Pillow (python3-pil). Edit the text in each w_*() function to make the
lines your own. Fonts: Noto Sans Black for headlines, JetBrains Mono for code;
falls back to DejaVu if they're missing.
"""
import os
import random
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

# ── palette ───────────────────────────────────────────────────────────────────
BG      = (8, 8, 10)
SURFACE = (17, 17, 22)
OVERLAY = (31, 31, 39)
BORDER  = (43, 18, 24)
MUTED   = (92, 79, 85)
SUBTLE  = (139, 125, 131)
FG      = (232, 226, 228)
RED     = (255, 42, 79)
RED_DIM = (196, 18, 47)
DEEP    = (110, 10, 27)
ORANGE  = (255, 107, 53)
AMBER   = (255, 179, 71)
MINT    = (123, 216, 143)

# ── fonts ─────────────────────────────────────────────────────────────────────
def find(*paths):
    for p in paths:
        if os.path.exists(p):
            return p
    raise SystemExit(f"none of these fonts exist: {paths}")

HEAVY = find("/usr/share/fonts/truetype/noto/NotoSans-Black.ttf",
             "/usr/share/fonts/noto/NotoSans-Black.ttf",
             "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf")
MONO_B = find("/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-ExtraBold.ttf",
              "/usr/share/fonts/TTF/JetBrainsMono-ExtraBold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf")
MONO = find("/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Regular.ttf",
            "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf")

W, H = (int(sys.argv[1]), int(sys.argv[2])) if len(sys.argv) >= 3 else (2560, 1440)
OUT = sys.argv[3] if len(sys.argv) >= 4 else os.path.join(
    os.path.dirname(os.path.abspath(__file__)), "..", "Pictures", "Wallpapers")
S = H / 1440                      # everything is designed at 1440p and scaled
def px(v): return max(1, int(v * S))
def font(path, size): return ImageFont.truetype(path, px(size))


# ── shared building blocks ────────────────────────────────────────────────────
def base(seed, glow_at=(0.5, 0.5), glow=1.0):
    """Black canvas with a faint grid and a soft red glow."""
    random.seed(seed)
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    step = px(64)
    for x in range(0, W, step):
        d.line([(x, 0), (x, H)], fill=(16, 9, 12))
    for y in range(0, H, step):
        d.line([(0, y), (W, y)], fill=(16, 9, 12))
    g = Image.new("RGB", (W, H), (0, 0, 0))
    gd = ImageDraw.Draw(g)
    cx, cy = int(W * glow_at[0]), int(H * glow_at[1])
    R = px(900)
    for r in range(R, 0, -px(14)):
        k = (1 - r / R) ** 2.3 * glow
        gd.ellipse([cx - r * 1.5, cy - r * 0.75, cx + r * 1.5, cy + r * 0.75],
                   fill=(int(95 * k), int(4 * k), int(18 * k)))
    g = g.filter(ImageFilter.GaussianBlur(px(70)))
    return ImageChops.add(img, g)


def finish(img):
    """Scanlines + vignette, the shared final pass."""
    scan = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scan)
    for y in range(0, H, 3):
        sd.line([(0, y), (W, y)], fill=(0, 0, 0, 40))
    img = img.convert("RGBA")
    img.alpha_composite(scan)
    vig = Image.new("L", (W, H), 0)
    vd = ImageDraw.Draw(vig)
    n = px(420)
    for i in range(0, n, 4):
        a = int(255 * (1 - i / n) ** 2)
        vd.rectangle([i, i * H / W, W - i, H - i * H / W], outline=a)
    vig = vig.filter(ImageFilter.GaussianBlur(px(90)))
    return Image.composite(Image.new("RGBA", (W, H), (0, 0, 0, 255)), img, vig).convert("RGB")


def glow_text(img, xy, text, fnt, fill, glow=170, blur=26, anchor="la", stroke=0, stroke_fill=None):
    """Draw text with a blurred neon halo behind it."""
    if glow:
        halo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(halo).text(xy, text, font=fnt, fill=(stroke_fill or fill) + (glow,), anchor=anchor,
                                  stroke_width=stroke, stroke_fill=(stroke_fill or fill) + (glow,))
        halo = halo.filter(ImageFilter.GaussianBlur(px(blur)))
        img.paste(halo, (0, 0), halo)
    ImageDraw.Draw(img).text(xy, text, font=fnt, fill=fill, anchor=anchor,
                             stroke_width=stroke, stroke_fill=stroke_fill)


def spaced(d, cx, y, text, fnt, fill, tracking):
    """Letter-spaced text centred on cx; returns its width."""
    widths = [d.textlength(c, font=fnt) for c in text]
    total = sum(widths) + tracking * (len(text) - 1)
    x = cx - total / 2
    for c, w in zip(text, widths):
        d.text((x, y), c, font=fnt, fill=fill)
        x += w + tracking
    return total


def glitch(layer, box, slices=6, max_dx=30, seed=7):
    """Shift a few thin horizontal strips sideways."""
    random.seed(seed)
    x0, y0, x1, y1 = box
    for _ in range(slices):
        y = random.randint(y0, max(y0, y1 - px(14)))
        h = random.randint(px(4), px(13))
        dx = random.choice([-1, 1]) * random.randint(px(6), px(max_dx))
        strip = layer.crop((0, y, W, y + h))
        layer.paste((0, 0, 0, 0), (0, y, W, y + h))
        layer.paste(strip, (dx, y), strip)


def hud(d, lines_left, lines_right):
    """Small terminal-style annotations in the two bottom corners
    (the top edge stays clear for waybar)."""
    f = font(MONO, 17)
    m = px(70)
    for i, t in enumerate(lines_left):
        y = H - m - (len(lines_left) - 1 - i) * px(28)
        d.text((m, y), t, font=f, fill=MUTED if i else RED_DIM, anchor="ls")
    for i, t in enumerate(lines_right):
        d.text((W - m, H - m - (len(lines_right) - 1 - i) * px(28)), t, font=f, fill=MUTED, anchor="rs")


def window(img, box, title, radius=18):
    """An editor/terminal window card with traffic-light dots; returns content top."""
    x0, y0, x1, y1 = box
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle([x0, y0 + px(20), x1, y1 + px(30)], px(radius), fill=(0, 0, 0, 200))
    shadow = shadow.filter(ImageFilter.GaussianBlur(px(40)))
    img.paste(shadow, (0, 0), shadow)
    ring = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(ring).rounded_rectangle(box, px(radius), outline=RED + (120,), width=px(3))
    ring = ring.filter(ImageFilter.GaussianBlur(px(18)))
    img.paste(ring, (0, 0), ring)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(box, px(radius), fill=(13, 13, 17), outline=BORDER, width=px(2))
    bar = y0 + px(58)
    d.rounded_rectangle([x0, y0, x1, bar], px(radius), fill=SURFACE)
    d.rectangle([x0, bar - px(radius), x1, bar], fill=SURFACE)
    d.line([(x0, bar), (x1, bar)], fill=BORDER, width=px(2))
    for i, c in enumerate([RED, AMBER, MUTED]):
        cx = x0 + px(34) + i * px(30)
        d.ellipse([cx - px(8), y0 + px(21), cx + px(8), y0 + px(37)], fill=c)
    d.text(((x0 + x1) / 2, y0 + px(29)), title, font=font(MONO, 20), fill=SUBTLE, anchor="mm")
    return bar


def caption(img, y, text, size=46, tracking=14, color=FG):
    """Big letter-spaced caption with a short red underline."""
    d = ImageDraw.Draw(img)
    total = spaced(d, W / 2, y, text, font(HEAVY, size), color, px(tracking))
    uy = y + px(size * 1.45)
    d.line([(W / 2 - total / 2, uy), (W / 2 - total / 2 + px(120), uy)], fill=RED, width=px(4))


# ══════════════════════════════════════════════════════════════════════════════
#  1 · DISCIPLINE
# ══════════════════════════════════════════════════════════════════════════════
def w_discipline():
    img = base(1, glow_at=(0.5, 0.48), glow=1.1)
    d = ImageDraw.Draw(img)
    hud(d, ["[01] mindset.conf", "status: locked in", "mode:   no excuses"],
        ["uptime: every single day", "// sway · crimson"])

    d.text((W / 2, H * 0.30), "// motivation is a feeling.", font=font(MONO, 34), fill=SUBTLE, anchor="mm")

    big = font(HEAVY, 250)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    word, tr = "DISCIPLINE", px(10)
    widths = [ld.textlength(c, font=big) for c in word]
    total = sum(widths) + tr * (len(word) - 1)
    x, y = W / 2 - total / 2, H * 0.355
    for c, w in zip(word, widths):
        ld.text((x - px(7), y), c, font=big, fill=DEEP + (255,))   # offset shadow
        ld.text((x, y), c, font=big, fill=RED + (255,))
        x += w + tr
    halo = layer.filter(ImageFilter.GaussianBlur(px(34)))
    img.paste(halo, (0, 0), halo)
    glitch(layer, (0, int(y + px(40)), W, int(y + px(250))), slices=5, max_dx=26, seed=3)
    img.paste(layer, (0, 0), layer)

    d = ImageDraw.Draw(img)
    d.text((W / 2, H * 0.62), "is a decision.", font=font(HEAVY, 64), fill=FG, anchor="mm")
    d.text((W / 2, H * 0.69), "show up when it's boring. that's the whole secret.",
           font=font(MONO, 28), fill=MUTED, anchor="mm")
    lw = px(420)
    d.line([(W / 2 - lw / 2, H * 0.74), (W / 2 + lw / 2, H * 0.74)], fill=RED, width=px(3))
    return finish(img)


# ══════════════════════════════════════════════════════════════════════════════
#  2 · THE LOOP (code editor)
# ══════════════════════════════════════════════════════════════════════════════
def w_loop():
    img = base(2, glow_at=(0.5, 0.45))
    d = ImageDraw.Draw(img)
    hud(d, ["[02] life.rs", "build: passing", "warnings: 0 regrets"],
        ["cargo run --release", "// keep compiling yourself"])

    bw, bh = px(1180), px(720)
    x0, y0 = (W - bw) // 2, int(H * 0.14)
    top = window(img, (x0, y0, x0 + bw, y0 + bh), "~/projects/life/src/main.rs")
    d = ImageDraw.Draw(img)

    K, F, P, C, N = RED, FG, SUBTLE, MUTED, AMBER   # keyword, name, punctuation, comment, type
    code = [
        [("// the only loop that matters", C)],
        [("fn ", K), ("main", F), ("() {", P)],
        [("    let ", K), ("mut ", K), ("me", F), (" = ", P), ("Human", N), ("::", P), ("new", F), ("();", P)],
        [],
        [("    while ", K), ("me", F), (".", P), ("alive", F), ("() {", P)],
        [("        me", F), (".", P), ("learn", F), ("();", P)],
        [("        me", F), (".", P), ("build", F), ("();", P)],
        [("        me", F), (".", P), ("break_things", F), ("();", P)],
        [("        me", F), (".", P), ("fix_them", F), ("();", P)],
        [("        me", F), (".", P), ("ship", F), ("();", P), ("   // daily", C)],
        [("    }", P)],
        [("    // no early returns.", C)],
        [("}", P)],
    ]
    f, fb = font(MONO, 34), font(MONO_B, 34)
    lh, cy, gutter = px(44), top + px(36), x0 + px(80)
    for i, line in enumerate(code, 1):
        d.text((x0 + px(56), cy), f"{i:>2}", font=f, fill=(58, 48, 54), anchor="ra")
        x = gutter
        for text, col in line:
            fnt = fb if col == K else f
            d.text((x, cy), text, font=fnt, fill=col)
            x += d.textlength(text, font=fnt)
        if i == 10:   # block cursor at the end of the ship() line
            d.rectangle([x + px(8), cy + px(4), x + px(26), cy + px(40)], fill=RED)
        cy += lh
    sb = y0 + bh - px(40)
    d.line([(x0, sb), (x0 + bw, sb)], fill=BORDER, width=px(2))
    d.text((x0 + px(24), sb + px(20)), "NORMAL", font=font(MONO_B, 18), fill=RED, anchor="lm")
    d.text((x0 + bw - px(24), sb + px(20)), "main  ·  rust  ·  Ln 10, Col 22", font=font(MONO, 18),
           fill=MUTED, anchor="rm")

    caption(img, int(H * 0.80), "KEEP THE LOOP RUNNING", size=54, tracking=16)
    return finish(img)


# ══════════════════════════════════════════════════════════════════════════════
#  3 · NO EXCUSES (terminal)
# ══════════════════════════════════════════════════════════════════════════════
def w_terminal():
    img = base(3, glow_at=(0.5, 0.42))
    d = ImageDraw.Draw(img)
    hud(d, ["[03] /home/you", "shell: zsh", "excuses: 0 bytes"],
        ["exit code 0", "// root of all progress"])

    bw, bh = px(1260), px(620)
    x0, y0 = (W - bw) // 2, int(H * 0.15)
    top = window(img, (x0, y0, x0 + bw, y0 + bh), "you@future: ~")
    d = ImageDraw.Draw(img)
    f, fb = font(MONO, 32), font(MONO_B, 32)
    lh = px(46)
    x = x0 + px(44)
    y = top + px(40)

    def prompt(cmd):
        nonlocal y
        d.text((x, y), "❯ ", font=fb, fill=RED)
        d.text((x + d.textlength("❯ ", font=fb), y), cmd, font=f, fill=FG)
        y += lh

    def out(text, col=SUBTLE):
        nonlocal y
        d.text((x, y), text, font=f, fill=col)
        y += lh

    prompt("sudo rm -rf ~/excuses/*")
    for e in ["not-today", "too-hard", "someday", "what-if", "no-time"]:
        out(f"removed '~/excuses/{e}'", MUTED)
    y += px(10)
    prompt("git commit -m \"become who you said you'd be\"")
    out("[main 1337c0d] become who you said you'd be", SUBTLE)
    out(" 1 life changed, 365 insertions(+), 0 deletions(-)", MINT)
    y += px(10)
    d.text((x, y), "❯ ", font=fb, fill=RED)
    cx = x + d.textlength("❯ ", font=fb)
    d.rectangle([cx, y + px(4), cx + px(18), y + px(40)], fill=RED)

    caption(img, int(H * 0.72), "NO EXCUSES. ONLY COMMITS.", size=54, tracking=14)
    return finish(img)


# ══════════════════════════════════════════════════════════════════════════════
#  4 · SHIP IT.
# ══════════════════════════════════════════════════════════════════════════════
def w_ship():
    img = base(4, glow_at=(0.5, 0.5), glow=0.9)
    d = ImageDraw.Draw(img)
    hud(d, ["[04] deploy.sh", "target: production", "fear:   ignored"],
        ["perfect is a myth", "// shipped is real"])

    big = font(HEAVY, 330)
    word = "SHIP IT"
    tw = d.textlength(word, font=big) + d.textlength(".", font=big)
    x, y = W / 2 - tw / 2, H * 0.43
    glow_text(img, (x, y), word, big, BG, glow=110, blur=22, anchor="ls", stroke=px(5), stroke_fill=RED)
    glow_text(img, (x + d.textlength(word, font=big), y), ".", big, RED, glow=230, blur=30, anchor="ls")

    d = ImageDraw.Draw(img)
    d.text((W / 2, H * 0.53), "done beats perfect. every. single. time.", font=font(MONO, 34),
           fill=SUBTLE, anchor="mm")

    # progress bar stuck at 99%
    bw, bh, cells, gap = px(1100), px(44), 40, px(6)
    bx, by = (W - bw) / 2, H * 0.62
    cw = (bw - gap * (cells - 1)) / cells
    for i in range(cells):
        cx = bx + i * (cw + gap)
        if i == cells - 1:
            d.rectangle([cx, by, cx + cw, by + bh], outline=RED, width=px(2), fill=SURFACE)
        else:
            d.rectangle([cx, by, cx + cw, by + bh], fill=RED)
    d.text((bx, by + bh + px(30)), "deploying you v2.0 ...", font=font(MONO, 26), fill=MUTED, anchor="la")
    d.text((bx + bw, by + bh + px(30)), "99%", font=font(MONO_B, 26), fill=RED, anchor="ra")
    d.text((W / 2, H * 0.78), "the last 1% is where everyone quits. don't.", font=font(HEAVY, 44),
           fill=FG, anchor="mm")
    return finish(img)


# ══════════════════════════════════════════════════════════════════════════════
#  5 · WAKE UP · BUILD · REPEAT (code rain)
# ══════════════════════════════════════════════════════════════════════════════
def w_rain():
    img = base(5, glow_at=(0.5, 0.5), glow=0.7)
    random.seed(55)
    rain = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rain)
    f = font(MONO, 22)
    chars = "01{}[]<>/=+*#$%&;:ABCDEFabcdef"
    for cx in range(px(10), W, px(30)):
        head = random.randint(-H // 2, H)
        length = random.randint(px(260), px(900))
        for y in range(head - length, head, px(28)):
            if 0 <= y <= H:
                t = (y - (head - length)) / length          # 0 at tail → 1 at head
                col = FG if y > head - px(30) else RED
                rd.text((cx, y), random.choice(chars), font=f, fill=col + (int(25 + 150 * t ** 2),))
    img.paste(rain, (0, 0), rain)

    # dark panel in the middle so the words read cleanly
    pw, ph = px(1880), px(560)
    x0, y0 = (W - pw) // 2, (H - ph) // 2
    panel = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(panel).rounded_rectangle([x0, y0, x0 + pw, y0 + ph], px(24), fill=(8, 8, 10, 235))
    panel = panel.filter(ImageFilter.GaussianBlur(px(6)))
    img.paste(panel, (0, 0), panel)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([x0, y0, x0 + pw, y0 + ph], px(24), outline=BORDER, width=px(2))

    words, dot = ["WAKE UP", "BUILD", "REPEAT"], "  ·  "
    big = font(HEAVY, 112)
    total = sum(d.textlength(w, font=big) for w in words) + 2 * d.textlength(dot, font=big)
    x, y = W / 2 - total / 2, y0 + ph * 0.36
    for i, w in enumerate(words):
        col = RED if i == 1 else FG
        glow_text(img, (x, y), w, big, col, glow=150 if i == 1 else 50, blur=24, anchor="lm")
        d = ImageDraw.Draw(img)
        x += d.textlength(w, font=big)
        if i < 2:
            d.text((x, y), dot, font=big, fill=DEEP, anchor="lm")
            x += d.textlength(dot, font=big)
    d.text((W / 2, y0 + ph * 0.62), "the world runs on code someone refused to quit on.",
           font=font(MONO, 32), fill=SUBTLE, anchor="mm")
    d.text((W / 2, y0 + ph * 0.76), "be that someone.", font=font(MONO_B, 32), fill=RED, anchor="mm")
    return finish(img)


WALLPAPERS = {
    "crimson.png":          w_discipline,   # default (also the lock screen & login background)
    "crimson-loop.png":     w_loop,
    "crimson-terminal.png": w_terminal,
    "crimson-ship.png":     w_ship,
    "crimson-rain.png":     w_rain,
}

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    only = os.environ.get("ONLY")
    for name, fn in WALLPAPERS.items():
        if only and only not in name:
            continue
        path = os.path.join(OUT, name)
        fn().save(path, optimize=True)
        print(f"  {W}x{H}  {os.path.relpath(path)}")
