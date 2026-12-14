#!/usr/bin/env python3
"""Regenerate every app icon, launch logo and in-app logo from the SVG sources.

    python3 tool/branding/generate_icons.py

Needs `rsvg-convert` (macOS: `brew install librsvg`) and Pillow
(`pip3 install pillow`). Sources live in assets/branding/source/ — edit those,
then re-run this script. See docs/branding.md.
"""
import io
import json
import pathlib
import shutil
import subprocess
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:
    sys.exit("Pillow is required: pip3 install pillow")

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/branding/source"
IOS_ASSETS = ROOT / "ios/Runner/Assets.xcassets"
RES_MAIN = ROOT / "android/app/src/main/res"
RES_DEV = ROOT / "android/app/src/dev/res"

ANDROID_DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def render(svg_name, width, height=None):
    """Rasterise one source SVG with rsvg-convert; returns a Pillow RGBA image."""
    if shutil.which("rsvg-convert") is None:
        sys.exit("rsvg-convert not found. macOS: brew install librsvg")
    cmd = ["rsvg-convert", "-w", str(width)]
    if height:
        cmd += ["-h", str(height)]
    png = subprocess.run(cmd + [str(SRC / svg_name)], check=True, capture_output=True).stdout
    return Image.open(io.BytesIO(png)).convert("RGBA")


def save(img, path, opaque=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    (img.convert("RGB") if opaque else img).save(path, optimize=True)
    print("  ", path.relative_to(ROOT))


def ios_icon_set(set_name, svg_name):
    """Single 1024 px universal icon (Xcode 14+ derives every other size)."""
    folder = IOS_ASSETS / f"{set_name}.appiconset"
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("*.png"):  # drop the old per-size files
        old.unlink()
    # App Store rejects icons with an alpha channel, so save it opaque.
    save(render(svg_name, 1024, 1024), folder / "Icon-1024.png", opaque=True)
    contents = {
        "images": [{"filename": "Icon-1024.png", "idiom": "universal",
                    "platform": "ios", "size": "1024x1024"}],
        "info": {"author": "xcode", "version": 1},
    }
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def legacy_launcher(svg_name, px):
    """Pre-Android 8 launcher icon: rounded square with a little padding."""
    pad = round(px * 0.06)
    inner = render(svg_name, px - 2 * pad, px - 2 * pad)
    mask = Image.new("L", inner.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, inner.width - 1, inner.height - 1], radius=round(inner.width * 0.2), fill=255)
    out = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    out.paste(inner, (pad, pad), mask)
    return out


def android_icons(res, legacy_svg, foreground_svg, with_background):
    for name, f in ANDROID_DENSITIES.items():
        folder = res / f"mipmap-{name}"
        save(legacy_launcher(legacy_svg, round(48 * f)), folder / "ic_launcher.png")
        size = round(108 * f)  # adaptive layers are 108 dp
        save(render(foreground_svg, size, size), folder / "ic_launcher_foreground.png")
        if with_background:
            save(render("android_background.svg", size, size),
                 folder / "ic_launcher_background.png", opaque=True)


def web_icons():
    """Icons for the web reader (web/): favicon, PWA icons, maskable icons
    with the art inside the safe circle on a brand-orange background."""
    web = ROOT / "web"
    save(render("app_icon_notext.svg", 32, 32), web / "favicon.png")
    for px in (192, 512):
        save(render("app_icon_notext.svg", px, px), web / "icons" / f"Icon-{px}.png", opaque=True)
        art = render("android_foreground.svg", px, px)
        bg = Image.new("RGBA", (px, px), (238, 106, 26, 255))
        bg.alpha_composite(art)
        save(bg, web / "icons" / f"Icon-maskable-{px}.png", opaque=True)


def main():
    print("iOS app icons")
    ios_icon_set("AppIcon", "app_icon.svg")
    ios_icon_set("AppIcon-prod", "app_icon.svg")
    ios_icon_set("AppIcon-dev", "app_icon_dev.svg")

    print("iOS launch logo (200 pt wide)")
    launch = IOS_ASSETS / "LaunchImage.imageset"
    for scale, suffix in ((1, ""), (2, "@2x"), (3, "@3x")):
        save(render("launch_logo.svg", 200 * scale), launch / f"LaunchImage{suffix}.png")

    print("Android launcher icons (prod in main/, dev overrides in dev/)")
    android_icons(RES_MAIN, "app_icon_notext.svg", "android_foreground.svg", True)
    android_icons(RES_DEV, "app_icon_notext_dev.svg", "android_foreground_dev.svg", False)

    print("Android launch logo (160 dp wide, pre-Android 12)")
    for name, f in ANDROID_DENSITIES.items():
        save(render("launch_logo.svg", round(160 * f)), RES_MAIN / f"drawable-{name}" / "launch_logo.png")

    print("Android 12+ splash icon (288 dp, art inside the 192 dp circle)")
    for name, f in ANDROID_DENSITIES.items():
        size = round(288 * f)
        save(render("android_foreground.svg", size, size), RES_MAIN / f"drawable-{name}" / "splash_icon.png")

    print("In-app logo (120 dp wide)")
    for scale, folder in ((1, ""), (2, "2.0x/"), (3, "3.0x/")):
        save(render("logo_mark.svg", 120 * scale), ROOT / f"assets/branding/{folder}logo_mark.png")

    print("Store icons")
    save(render("app_icon.svg", 1024, 1024), ROOT / "assets/branding/store/app_store_1024.png", opaque=True)
    save(render("app_icon_notext.svg", 512, 512), ROOT / "assets/branding/store/play_store_512.png", opaque=True)
    print("Web reader icons")
    web_icons()
    print("Done.")


if __name__ == "__main__":
    main()
