"""Піктограми-варіанти застосунку (екран «Піктограма застосунку» в профілі).

Нових зображень не малюємо: беремо шари з assets/icon (глиф із прозорим тлом) і
збираємо з ними три однотонні тла. Запуск з теки ToolSnap.Flutter:

    python tool/generate_icon_variants.py

Потрібен лише Pillow (pip install pillow); у збірку застосунку скрипт не входить.
Результат (android/app/src/main/res/*, assets/icon/variants/*) лежить у git.
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ICON = ROOT / "assets" / "icon"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
PREVIEWS = ICON / "variants"

# (ключ, колір тла, чи кольоровий глиф)
VARIANTS = {
    "dark": ((28, 26, 36), "gradient"),
    "light": ((255, 255, 255), "gradient"),
    "mono": ((232, 87, 63), "white"),
}

# Розмір шару adaptive-піктограми (108 dp) і звичайної піктограми (48 dp) за щільностями.
LAYER = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}


def glyph(kind: str) -> Image.Image:
    """Глиф на прозорому тлі 1024×1024: градієнтний (з iOS-варіанта) або білий."""
    if kind == "gradient":
        return Image.open(ICON / "icon_ios_dark.png").convert("RGBA")
    return Image.open(ICON / "icon_foreground.png").convert("RGBA")


def safe_layer(kind: str) -> Image.Image:
    """Шар adaptive-піктограми: глиф вписаний у ту саму зону, що й у основної піктограми."""
    source = glyph(kind)
    target = Image.open(ICON / "icon_foreground.png").convert("RGBA").split()[3].getbbox()
    box = source.split()[3].getbbox()
    cropped = source.crop(box)
    scale = (target[2] - target[0]) / cropped.width
    resized = cropped.resize((round(cropped.width * scale), round(cropped.height * scale)), Image.LANCZOS)
    layer = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    cx, cy = (target[0] + target[2]) // 2, (target[1] + target[3]) // 2
    layer.paste(resized, (cx - resized.width // 2, cy - resized.height // 2), resized)
    return layer


def full_icon(color, kind: str) -> Image.Image:
    """Звичайна квадратна піктограма: однотонне тло й глиф на всю висоту."""
    base = Image.new("RGBA", (1024, 1024), (*color, 255))
    base.alpha_composite(glyph(kind))
    return base.convert("RGB")


def main() -> None:
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    full_icon_main = Image.open(ICON / "icon.png").convert("RGB")
    full_icon_main.resize((256, 256), Image.LANCZOS).save(PREVIEWS / "main.png", optimize=True)

    for name, (color, kind) in VARIANTS.items():
        layer = safe_layer(kind)
        full = full_icon(color, kind)
        full.resize((256, 256), Image.LANCZOS).save(PREVIEWS / f"{name}.png", optimize=True)

        for density, size in LAYER.items():
            folder = RES / f"drawable-{density}"
            layer.resize((size, size), Image.LANCZOS).save(folder / f"ic_launcher_{name}_foreground.png", optimize=True)
        for density, size in LEGACY.items():
            folder = RES / f"mipmap-{density}"
            full.resize((size, size), Image.LANCZOS).save(folder / f"ic_launcher_{name}.png", optimize=True)

    print("Готово:", ", ".join(VARIANTS))


if __name__ == "__main__":
    main()
