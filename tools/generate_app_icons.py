import os
import json
from PIL import Image

SRC_LOGO = r"C:\Users\tobyf\.gemini\antigravity-ide\brain\f77c3c3d-08be-44d8-a80b-f12a233f011d\moondyne_app_logo_1793181193190.jpg"
WORKSPACE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def generate_icons():
    print(f"Loading source logo from {SRC_LOGO}")
    img = Image.open(SRC_LOGO).convert("RGBA")

    # 1. Save in assets/images/moondyne_logo.png
    assets_dir = os.path.join(WORKSPACE_DIR, "assets", "images")
    os.makedirs(assets_dir, exist_ok=True)
    logo_path = os.path.join(assets_dir, "moondyne_logo.png")
    img.save(logo_path, "PNG")
    print(f"Saved app logo to {logo_path}")

    # 2. Android Mipmaps
    android_res = os.path.join(WORKSPACE_DIR, "android", "app", "src", "main", "res")
    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in android_sizes.items():
        dir_path = os.path.join(android_res, folder)
        os.makedirs(dir_path, exist_ok=True)
        target_path = os.path.join(dir_path, "ic_launcher.png")
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(target_path, "PNG")
        print(f"Generated Android {folder} ({size}x{size}) -> {target_path}")

    # 3. iOS AppIcon.appiconset
    ios_iconset = os.path.join(WORKSPACE_DIR, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
    contents_path = os.path.join(ios_iconset, "Contents.json")
    if os.path.exists(contents_path):
        with open(contents_path, "r", encoding="utf-8") as f:
            contents = json.load(f)
        for item in contents.get("images", []):
            filename = item.get("filename")
            size_str = item.get("size", "0x0")
            scale_str = item.get("scale", "1x")
            if not filename:
                continue
            base_size = float(size_str.split("x")[0])
            scale = float(scale_str.replace("x", ""))
            px = int(round(base_size * scale))
            target_path = os.path.join(ios_iconset, filename)
            resized = img.resize((px, px), Image.Resampling.LANCZOS)
            resized.save(target_path, "PNG")
            print(f"Generated iOS {filename} ({px}x{px})")

    # 4. Web icons
    web_dir = os.path.join(WORKSPACE_DIR, "web")
    if os.path.exists(web_dir):
        icons_dir = os.path.join(web_dir, "icons")
        os.makedirs(icons_dir, exist_ok=True)
        web_sizes = {
            os.path.join(icons_dir, "Icon-192.png"): 192,
            os.path.join(icons_dir, "Icon-512.png"): 512,
            os.path.join(icons_dir, "Icon-maskable-192.png"): 192,
            os.path.join(icons_dir, "Icon-maskable-512.png"): 512,
            os.path.join(web_dir, "favicon.png"): 32,
        }
        for path, sz in web_sizes.items():
            resized = img.resize((sz, sz), Image.Resampling.LANCZOS)
            resized.save(path, "PNG")
            print(f"Generated Web {path} ({sz}x{sz})")

    print("App icon generation complete!")

if __name__ == "__main__":
    generate_icons()
