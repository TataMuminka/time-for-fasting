#!/usr/bin/env python3
"""Generate the app brand mark, launcher icons and notification artwork.

The icon is a clock inside an amber/orange fasting ring on a deep warm
background.  Keeping it procedural makes every density reproducible and
avoids shipping a low-resolution bitmap.
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
ASSETS = ROOT / "assets/branding"

S = 2048
CENTER = S // 2
RING_RADIUS = 640
RING_WIDTH = 64
INK = (255, 250, 245, 255)
MINT = (255, 193, 7)
CYAN = (255, 87, 34)
DEEP = (20, 12, 8)
TEAL = (48, 25, 13)


def lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background(size: int) -> Image.Image:
    image = Image.new("RGB", (size, size))
    draw = ImageDraw.Draw(image)
    for y in range(size):
        t = y / max(1, size - 1)
        color = lerp(DEEP, TEAL, t)
        draw.line((0, y, size, y), fill=color)

    # A soft glow behind the mark gives the flat gradient some depth.
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for radius in range(int(size * 0.46), 0, -20):
        alpha = max(0, round(30 * (1 - radius / (size * 0.46))))
        gd.ellipse(
            (
                size / 2 - radius,
                size / 2 - radius,
                size / 2 + radius,
                size / 2 + radius,
            ),
            fill=(255, 138, 30, alpha),
        )
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.045))
    image = Image.alpha_composite(image.convert("RGBA"), glow).convert("RGB")
    return image


def draw_mark(size: int, *, monochrome: bool = False) -> Image.Image:
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    scale = size / S
    cx = size / 2
    cy = size / 2
    radius = RING_RADIUS * scale
    width = RING_WIDTH * scale

    if monochrome:
        ring_color = (255, 255, 255, 255)
        sand_color = (255, 255, 255, 255)
    else:
        ring_color = None
        sand_color = MINT + (255,)

    # Gradient ring, drawn as short arcs with rounded end caps.
    if monochrome:
        draw.arc(
            (cx - radius, cy - radius, cx + radius, cy + radius),
            start=0,
            end=360,
            fill=ring_color,
            width=round(width),
        )
    else:
        steps = 360
        for i in range(steps):
            a0 = -90 + i
            a1 = a0 + 1.6
            t = i / (steps - 1)
            color = lerp(MINT, CYAN, t) + (255,)
            draw.arc(
                (cx - radius, cy - radius, cx + radius, cy + radius),
                start=a0,
                end=a1,
                fill=color,
                width=round(width),
            )

    # Warm progress dot at the top covers the gradient seam.
    if not monochrome:
        dot = 22 * scale
        draw.ellipse(
            (cx - dot, cy - radius - dot, cx + dot, cy - radius + dot),
            fill=(255, 248, 235, 255),
        )

    # White clock face, tick marks and hands.
    face = 300 * scale
    face_color = (255, 255, 255, 245)
    draw.ellipse(
        (cx - face, cy - face, cx + face, cy + face),
        outline=face_color,
        width=round(20 * scale),
    )

    tick_inner = 252 * scale
    tick_outer = 292 * scale
    for angle in (0, 90, 180, 270):
        radians = math.radians(angle - 90)
        draw.line(
            (
                cx + math.cos(radians) * tick_inner,
                cy + math.sin(radians) * tick_inner,
                cx + math.cos(radians) * tick_outer,
                cy + math.sin(radians) * tick_outer,
            ),
            fill=face_color,
            width=round(14 * scale),
        )

    # 10:10 hands.
    draw.line(
        (cx, cy, cx - 115 * scale, cy - 105 * scale),
        fill=(255, 255, 255, 255),
        width=round(28 * scale),
        joint="curve",
    )
    draw.line(
        (cx, cy, cx + 150 * scale, cy - 80 * scale),
        fill=(255, 255, 255, 255),
        width=round(22 * scale),
        joint="curve",
    )
    dot = 24 * scale
    draw.ellipse(
        (cx - dot, cy - dot, cx + dot, cy + dot),
        fill=(255, 255, 255, 255),
    )
    return layer



def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size, size),
        radius=radius,
        fill=255,
    )
    return mask


def full_icon(size: int) -> Image.Image:
    image = background(size)
    mark = draw_mark(size)
    image = Image.alpha_composite(image.convert("RGBA"), mark)
    # Keep the square canvas; launchers apply their own mask for adaptive
    # icons, while the legacy bitmap still has a pleasant full-bleed edge.
    return image.convert("RGB")


def write_png(path: Path, image: Image.Image) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, "PNG", optimize=True)


def main() -> None:
    master = full_icon(S)
    write_png(ASSETS / "logo.png", master.resize((512, 512), Image.LANCZOS))

    legacy_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in legacy_sizes.items():
        write_png(RES / folder / "ic_launcher.png", master.resize((size, size), Image.LANCZOS))

    foreground_sizes = {
        "mipmap-mdpi": 108,
        "mipmap-hdpi": 162,
        "mipmap-xhdpi": 216,
        "mipmap-xxhdpi": 324,
        "mipmap-xxxhdpi": 432,
    }
    mark = draw_mark(S)
    for folder, size in foreground_sizes.items():
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        mark_size = round(size * 0.88)
        resized = mark.resize((mark_size, mark_size), Image.LANCZOS)
        canvas.alpha_composite(
            resized,
            ((size - mark_size) // 2, (size - mark_size) // 2),
        )
        write_png(RES / folder / "ic_launcher_foreground.png", canvas)

        mono = draw_mark(S, monochrome=True).resize(
            (mark_size, mark_size), Image.LANCZOS
        )
        mono_canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        mono_canvas.alpha_composite(
            mono,
            ((size - mark_size) // 2, (size - mark_size) // 2),
        )
        write_png(RES / folder / "ic_launcher_monochrome.png", mono_canvas)

    # Round brand badge for the custom notification content.
    badge_size = 256
    badge = Image.new("RGBA", (badge_size, badge_size), (0, 0, 0, 0))
    badge_draw = ImageDraw.Draw(badge)
    badge_draw.ellipse((0, 0, badge_size, badge_size), fill=(48, 25, 13, 255))
    badge_glow = Image.new("RGBA", (badge_size, badge_size), (0, 0, 0, 0))
    badge_glow_draw = ImageDraw.Draw(badge_glow)
    badge_glow_draw.ellipse(
        (8, 8, badge_size - 8, badge_size - 8),
        fill=(255, 152, 0, 55),
    )
    badge = Image.alpha_composite(badge, badge_glow)
    badge_mark = draw_mark(badge_size, monochrome=False).resize(
        (badge_size, badge_size), Image.LANCZOS
    )
    badge = Image.alpha_composite(badge, badge_mark)
    write_png(RES / "drawable-nodpi" / "ic_notification_brand.png", badge)

    # Adaptive icon XML and background drawable.
    base_icon = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(base_icon)
    monochrome_icon = base_icon.replace(
        "    <foreground android:drawable=\"@mipmap/ic_launcher_foreground\"/>\n",
        "    <foreground android:drawable=\"@mipmap/ic_launcher_foreground\"/>\n"
        "    <monochrome android:drawable=\"@mipmap/ic_launcher_monochrome\"/>\n",
    )
    anydpi33 = RES / "mipmap-anydpi-v33"
    anydpi33.mkdir(parents=True, exist_ok=True)
    (anydpi33 / "ic_launcher.xml").write_text(monochrome_icon)
    drawable = RES / "drawable"
    drawable.mkdir(parents=True, exist_ok=True)
    (drawable / "ic_launcher_background.xml").write_text(
        """<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <gradient
        android:angle="135"
        android:startColor="#140C08"
        android:centerColor="#30190D"
        android:endColor="#140C08"
        android:type="linear"/>
</shape>
"""
    )
    print("icon assets generated")


if __name__ == "__main__":
    main()
