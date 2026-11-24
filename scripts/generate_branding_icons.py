"""Generate cohesive Handwrite Studio brand app icons for Windows (.ico) and Android (mipmap + adaptive + splash)."""

from __future__ import annotations

import math
from pathlib import Path
from typing import Sequence

from PIL import Image, ImageDraw, ImageFilter

APP_DIR = Path(__file__).resolve().parents[1]
DOCS_IMAGES_DIR = APP_DIR / "docs" / "images"


STUDIO_BRAND: dict = {
    "bg_top": (124, 58, 237),
    "bg_bottom": (55, 48, 163),
    "adaptive_bg_hex": "#4F46E5",
    "ink": (79, 70, 229),
    "nib_light": (91, 33, 182),
    "nib_dark": (46, 16, 101),
    "nib_gold": (251, 191, 36),
    "grid_color": (221, 214, 254),
    "accent_bar": (196, 181, 253),
}


def lerp_color(
    c1: tuple[int, int, int], c2: tuple[int, int, int], t: float
) -> tuple[int, int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        int(round(c1[0] + (c2[0] - c1[0]) * t)),
        int(round(c1[1] + (c2[1] - c1[1]) * t)),
        int(round(c1[2] + (c2[2] - c1[2]) * t)),
        255,
    )


def make_gradient_bg(
    size: int, top: tuple[int, int, int], bottom: tuple[int, int, int]
) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = img.load()
    denom = float(max(1, size * 2 - 2))
    for y in range(size):
        for x in range(size):
            # Diagonal rich gradient from top-left to bottom-right
            t = (0.35 * x + 0.65 * y) / (size - 1)
            px[x, y] = lerp_color(top, bottom, t)
    # Subtle top radial sheen
    sheen = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sheen)
    draw.ellipse(
        (-size * 0.15, -size * 0.35, size * 0.95, size * 0.65),
        fill=(255, 255, 255, 34),
    )
    sheen = sheen.filter(ImageFilter.GaussianBlur(radius=size * 0.12))
    return Image.alpha_composite(img, sheen)


def rounded_rect_mask(size: int, radius: float, inset: float = 0.0) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle(
        (inset, inset, size - 1 - inset, size - 1 - inset),
        radius=radius,
        fill=255,
    )
    return mask


def cubic_bezier(
    p0: tuple[float, float],
    p1: tuple[float, float],
    p2: tuple[float, float],
    p3: tuple[float, float],
    steps: int = 80,
) -> list[tuple[float, float]]:
    pts = []
    for i in range(steps + 1):
        t = i / steps
        u = 1.0 - t
        x = (
            (u**3) * p0[0]
            + 3 * (u**2) * t * p1[0]
            + 3 * u * (t**2) * p2[0]
            + (t**3) * p3[0]
        )
        y = (
            (u**3) * p0[1]
            + 3 * (u**2) * t * p1[1]
            + 3 * u * (t**2) * p2[1]
            + (t**3) * p3[1]
        )
        pts.append((x, y))
    return pts


def draw_variable_stroke(
    draw: ImageDraw.ImageDraw,
    pts: Sequence[tuple[float, float]],
    base_width: float,
    color: tuple[int, int, int, int],
) -> None:
    n = len(pts)
    for i in range(n - 1):
        t = i / max(1, n - 2)
        # Calligraphic taper: thin start, fuller mid-stroke, crisp end at nib tip
        taper = 0.55 + 0.52 * math.sin(math.pi * (t**0.82))
        r = max(1.0, base_width * taper * 0.5)
        x0, y0 = pts[i]
        x1, y1 = pts[i + 1]
        draw.line((x0, y0, x1, y1), fill=color, width=int(round(r * 2)))
        draw.ellipse((x0 - r, y0 - r, x0 + r, y0 + r), fill=color)
    if pts:
        x, y = pts[-1]
        r = max(1.0, base_width * 0.35)
        draw.ellipse((x - r, y - r, x + r, y + r), fill=color)


def draw_emblem_foreground(
    canvas: Image.Image,
    cfg: dict,
    scale: float = 1.0,
) -> None:
    """Draw the crisp Handwrite notebook sheet + ink flourish + calligraphic pen nib."""
    size = canvas.width
    cx, cy = size * 0.5, size * 0.5
    s = size * scale

    def pt(nx: float, ny: float) -> tuple[float, float]:
        # Map normalized [-0.5..0.5] coords around center into canvas pixels
        return (cx + nx * s, cy + ny * s)

    # 1. Soft drop shadow beneath paper sheet
    shadow_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow_layer)
    sheet_l, sheet_t = pt(-0.33, -0.35)
    sheet_r, sheet_b = pt(0.27, 0.36)
    sheet_radius = s * 0.08
    sdraw.rounded_rectangle(
        (sheet_l, sheet_t + s * 0.025, sheet_r, sheet_b + s * 0.025),
        radius=sheet_radius,
        fill=(5, 10, 30, 88),
    )
    shadow_layer = shadow_layer.filter(ImageFilter.GaussianBlur(radius=s * 0.032))
    canvas.alpha_composite(shadow_layer)

    # 2. Notebook paper card
    paper_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pdraw = ImageDraw.Draw(paper_layer)
    pdraw.rounded_rectangle(
        (sheet_l, sheet_t, sheet_r, sheet_b),
        radius=sheet_radius,
        fill=(252, 253, 255, 255),
    )

    # Mask paper interior so grid/ruled motifs clip cleanly inside rounded card
    paper_mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(paper_mask).rounded_rectangle(
        (sheet_l, sheet_t, sheet_r, sheet_b),
        radius=sheet_radius,
        fill=255,
    )

    motif_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    mdraw = ImageDraw.Draw(motif_layer)
    gcol = (*cfg["grid_color"], 255)

    # Studio subtle dotted grid + soft header highlight
    step = s * 0.095
    dot_r = max(2.0, s * 0.011)
    y = sheet_t + step * 0.9
    while y < sheet_b - step * 0.4:
        x = sheet_l + step * 0.85
        while x < sheet_r - step * 0.4:
            mdraw.ellipse(
                (x - dot_r, y - dot_r, x + dot_r, y + dot_r),
                fill=gcol,
            )
            x += step
        y += step
    hl_x0, hl_y0 = pt(-0.25, -0.22)
    hl_x1, hl_y1 = pt(0.06, -0.155)
    mdraw.rounded_rectangle(
        (hl_x0, hl_y0, hl_x1, hl_y1),
        radius=s * 0.025,
        fill=(*cfg["accent_bar"], 185),
    )

    # Mask motif layer cleanly to the rounded paper interior, then alpha-composite OVER white paper
    motif_alpha = motif_layer.getchannel("A")
    clipped_alpha = Image.new("L", (size, size), 0)
    clipped_alpha.paste(motif_alpha, (0, 0), paper_mask)
    motif_layer.putalpha(clipped_alpha)
    paper_layer = Image.alpha_composite(paper_layer, motif_layer)

    # Subtle crisp paper border
    pdraw = ImageDraw.Draw(paper_layer)
    pdraw.rounded_rectangle(
        (sheet_l, sheet_t, sheet_r, sheet_b),
        radius=sheet_radius,
        outline=(255, 255, 255, 240),
        width=max(2, int(round(s * 0.008))),
    )
    canvas.alpha_composite(paper_layer)

    # 3. Handwritten cursive ink strokes on paper
    stroke_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    st_draw = ImageDraw.Draw(stroke_layer)
    ink = (*cfg["ink"], 255)
    ink_soft = (*cfg["ink"], 185)

    # Short top handwritten title wave
    top_wave = cubic_bezier(
        pt(-0.23, -0.185),
        pt(-0.15, -0.225),
        pt(-0.07, -0.155),
        pt(0.03, -0.19),
        steps=45,
    )
    draw_variable_stroke(st_draw, top_wave, s * 0.032, ink)

    # Graceful flowing cursive calligraphy wave leading smoothly right into the pen nib tip (0.085, 0.145)
    seg1 = cubic_bezier(
        pt(-0.235, 0.095),
        pt(-0.175, -0.075),
        pt(-0.105, 0.135),
        pt(-0.045, 0.015),
        steps=60,
    )
    seg2 = cubic_bezier(
        pt(-0.045, 0.015),
        pt(-0.005, -0.065),
        pt(0.02, 0.175),
        pt(0.085, 0.145),
        steps=55,
    )
    # Delicate handwritten underline flourish beneath the signature
    seg3 = cubic_bezier(
        pt(-0.225, 0.245),
        pt(-0.09, 0.215),
        pt(0.02, 0.265),
        pt(0.135, 0.22),
        steps=45,
    )
    draw_variable_stroke(st_draw, seg1, s * 0.042, ink)
    draw_variable_stroke(st_draw, seg2, s * 0.040, ink)
    draw_variable_stroke(st_draw, seg3, s * 0.022, ink_soft)
    canvas.alpha_composite(stroke_layer)

    # 4. Calligraphic fountain pen nib angled at ~42 deg, tip meeting seg2 end (0.09, 0.15)
    nib_shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    nib_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    tip = pt(0.085, 0.145)
    # Unit vector pointing from tip up-right along pen barrel
    angle = math.radians(-48.0)
    ux, uy = math.cos(angle), math.sin(angle)
    px_v, py_v = -uy, ux  # perpendicular

    def nib_pt(along: float, across: float) -> tuple[float, float]:
        return (
            tip[0] + (ux * along + px_v * across) * s,
            tip[1] + (uy * along + py_v * across) * s,
        )

    # Full nib diamond + barrel collar polygons
    left_half = [
        nib_pt(0.0, 0.0),
        nib_pt(0.14, -0.085),
        nib_pt(0.28, -0.072),
        nib_pt(0.28, 0.0),
    ]
    right_half = [
        nib_pt(0.0, 0.0),
        nib_pt(0.14, 0.085),
        nib_pt(0.28, 0.072),
        nib_pt(0.28, 0.0),
    ]
    collar = [
        nib_pt(0.275, -0.076),
        nib_pt(0.325, -0.074),
        nib_pt(0.325, 0.074),
        nib_pt(0.275, 0.076),
    ]
    barrel_left = [
        nib_pt(0.32, -0.072),
        nib_pt(0.50, -0.058),
        nib_pt(0.50, 0.0),
        nib_pt(0.32, 0.0),
    ]
    barrel_right = [
        nib_pt(0.32, 0.0),
        nib_pt(0.50, 0.0),
        nib_pt(0.50, 0.058),
        nib_pt(0.32, 0.072),
    ]

    # Shadow for pen nib
    ns_draw = ImageDraw.Draw(nib_shadow)
    off = s * 0.022
    for poly in (left_half, right_half, collar, barrel_left, barrel_right):
        shifted = [(x + off * 0.5, y + off) for x, y in poly]
        ns_draw.polygon(shifted, fill=(5, 10, 28, 95))
    nib_shadow = nib_shadow.filter(ImageFilter.GaussianBlur(radius=s * 0.022))
    canvas.alpha_composite(nib_shadow)

    ndraw = ImageDraw.Draw(nib_layer)
    # Metallic-tinted two-tone nib halves
    nib_l = (*cfg["nib_light"], 255)
    nib_d = (*cfg["nib_dark"], 255)
    gold = (*cfg["nib_gold"], 255)

    ndraw.polygon(left_half, fill=(241, 245, 249, 255))
    ndraw.polygon(right_half, fill=(203, 213, 225, 255))
    # Crisp nib outline
    nib_outline = [
        nib_pt(0.0, 0.0),
        nib_pt(0.14, -0.085),
        nib_pt(0.28, -0.072),
        nib_pt(0.28, 0.072),
        nib_pt(0.14, 0.085),
    ]
    ndraw.polygon(nib_outline, outline=nib_d, width=max(2, int(round(s * 0.011))))

    # Center ink slit + breather hole
    hole_c = nib_pt(0.155, 0.0)
    ndraw.line(
        (nib_pt(0.012, 0.0), hole_c),
        fill=nib_d,
        width=max(2, int(round(s * 0.010))),
    )
    hr = s * 0.022
    ndraw.ellipse(
        (hole_c[0] - hr, hole_c[1] - hr, hole_c[0] + hr, hole_c[1] + hr),
        fill=nib_d,
    )

    # Accent gold/mint collar ring + barrel
    ndraw.polygon(barrel_left, fill=nib_l)
    ndraw.polygon(barrel_right, fill=nib_d)
    ndraw.polygon(collar, fill=gold)

    canvas.alpha_composite(nib_layer)


def render_full_icon(cfg: dict, size: int = 1024, rounded: bool = True) -> Image.Image:
    bg = make_gradient_bg(size, cfg["bg_top"], cfg["bg_bottom"])
    draw_emblem_foreground(bg, cfg, scale=0.92)
    if rounded:
        mask = rounded_rect_mask(size, radius=size * 0.225, inset=size * 0.02)
        out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        out.paste(bg, (0, 0), mask)
        return out
    return bg


def render_adaptive_foreground(cfg: dict, size: int = 1024) -> Image.Image:
    # Android adaptive icons keep main artwork within the 66% central safe zone
    fg = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw_emblem_foreground(fg, cfg, scale=0.64)
    return fg


def write_android_resources(cfg: dict) -> None:
    res_dir = APP_DIR / "android" / "app" / "src" / "main" / "res"

    full_1024 = render_full_icon(cfg, size=1024, rounded=True)
    adaptive_fg_1024 = render_adaptive_foreground(cfg, size=1024)

    mipmap_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, px in mipmap_sizes.items():
        out_dir = res_dir / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        resized = full_1024.resize((px, px), Image.Resampling.LANCZOS)
        resized.save(out_dir / "ic_launcher.png", format="PNG", optimize=True)

    fg_sizes = {
        "drawable-mdpi": 108,
        "drawable-hdpi": 162,
        "drawable-xhdpi": 216,
        "drawable-xxhdpi": 324,
        "drawable-xxxhdpi": 432,
    }
    for folder, px in fg_sizes.items():
        out_dir = res_dir / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        resized_fg = adaptive_fg_1024.resize((px, px), Image.Resampling.LANCZOS)
        resized_fg.save(
            out_dir / "ic_launcher_foreground.png", format="PNG", optimize=True
        )
        # Centered launch splash logo (clean squircle icon scaled nicely)
        splash_px = max(96, int(round(px * 0.72)))
        resized_splash = full_1024.resize(
            (splash_px, splash_px), Image.Resampling.LANCZOS
        )
        resized_splash.save(
            out_dir / "launch_logo.png", format="PNG", optimize=True
        )

    anydpi = res_dir / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )

    values_dir = res_dir / "values"
    values_dir.mkdir(parents=True, exist_ok=True)
    (values_dir / "ic_launcher_colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        f'    <color name="ic_launcher_background">{cfg["adaptive_bg_hex"]}</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )


def write_android_launch_backgrounds() -> None:
    res_dir = APP_DIR / "android" / "app" / "src" / "main" / "res"
    light_xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <item android:drawable="@color/launch_background_light" />\n'
        "    <item>\n"
        "        <bitmap\n"
        '            android:gravity="center"\n'
        '            android:src="@drawable/launch_logo" />\n'
        "    </item>\n"
        "</layer-list>\n"
    )
    dark_xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <item android:drawable="@color/launch_background_dark" />\n'
        "    <item>\n"
        "        <bitmap\n"
        '            android:gravity="center"\n'
        '            android:src="@drawable/launch_logo" />\n'
        "    </item>\n"
        "</layer-list>\n"
    )

    for folder in ("drawable", "drawable-v21"):
        d = res_dir / folder
        d.mkdir(parents=True, exist_ok=True)
        (d / "launch_background.xml").write_text(light_xml, encoding="utf-8")

    for folder in ("drawable-night", "drawable-night-v21"):
        d = res_dir / folder
        d.mkdir(parents=True, exist_ok=True)
        (d / "launch_background.xml").write_text(dark_xml, encoding="utf-8")

    values_dir = res_dir / "values"
    values_dir.mkdir(parents=True, exist_ok=True)
    (values_dir / "launch_colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <color name="launch_background_light">#F8FAFF</color>\n'
        '    <color name="launch_background_dark">#0F172A</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )


def write_windows_icons() -> None:
    ico_sizes = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
    full_1024 = render_full_icon(STUDIO_BRAND, size=1024, rounded=True)

    default_ico = APP_DIR / "windows" / "runner" / "resources" / "app_icon.ico"
    default_ico.parent.mkdir(parents=True, exist_ok=True)
    full_1024.save(default_ico, format="ICO", sizes=ico_sizes)
    print(f"[Windows ICO] {default_ico} ({default_ico.stat().st_size:,} bytes)")

    DOCS_IMAGES_DIR.mkdir(parents=True, exist_ok=True)
    logo_256 = full_1024.resize((256, 256), Image.Resampling.LANCZOS)
    logo_256.save(DOCS_IMAGES_DIR / "logo.png", format="PNG", optimize=True)
    print(f"[Docs Logo] {DOCS_IMAGES_DIR / 'logo.png'}")


def main() -> None:
    write_windows_icons()
    write_android_resources(STUDIO_BRAND)
    write_android_launch_backgrounds()
    print("All Handwrite Studio brand icons and splash resources generated!")


if __name__ == "__main__":
    main()
