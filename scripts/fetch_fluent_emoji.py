#!/usr/bin/env python3
"""
Downloads official Microsoft Fluent Emoji 3D assets (MIT License) from
github.com/microsoft/fluentui-emoji and converts them into compact
WebP assets inside assets/images/<category>/<id>.webp.
"""

import io
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from PIL import Image

RAW_BASE = "https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets"
API_BASE = "https://api.github.com/repos/microsoft/fluentui-emoji/contents/assets"

ASSETS = {
    "animals": {
        "cat": "Cat face",
        "dog": "Dog face",
        "cow": "Cow face",
        "sheep": "Ewe",
        "horse": "Horse face",
        "duck": "Duck",
        "lion": "Lion",
        "tiger": "Tiger face",
        "rooster": "Rooster",
        "elephant": "Elephant",
        "frog": "Frog",
        "monkey": "Monkey face",
        "rabbit": "Rabbit face",
        "bee": "Honeybee",
        "owl": "Owl",
        "dolphin": "Dolphin",
    },
    "vehicles": {
        "car": "Automobile",
        "motorcycle": "Motorcycle",
        "fire": "Fire engine",
        "ambulance": "Ambulance",
        "bus": "Bus",
        "train": "Locomotive",
        "plane": "Airplane",
        "rocket": "Rocket",
        "heli": "Helicopter",
        "ship": "Ship",
        "bicycle": "Bicycle",
        "truck": "Delivery truck",
        "tractor": "Tractor",
    },
    "fruits": {
        "apel": "Red apple",
        "pisang": "Banana",
        "jeruk": "Tangerine",
        "semangka": "Watermelon",
        "anggur": "Grapes",
        "stroberi": "Strawberry",
        "mangga": "Mango",
        "nanas": "Pineapple",
        "alpukat": "Avocado",
        "ceri": "Cherries",
        "melon": "Melon",
    },
    "routines": {
        "makan": "Pot of food",
        "minum": "Glass of milk",
        "pipis": "Toilet",
        "pup": "Roll of paper",
        "mandi": "Bathtub",
        "sikat_gigi": "Toothbrush",
        "cuci_tangan": "Soap",
        "bobo": "Person in bed",
    },
    "emotions": {
        "senang": "Grinning face with smiling eyes",
        "sedih": "Pleading face",
        "marah": "Face with steam from nose",
        "kaget": "Astonished face",
        "takut": "Face with peeking eye",
        "sayang": "Smiling face with hearts",
        "mengantuk": "Yawning face",
        "hebat": "Partying face",
    },
    "reading": {
        "apel": "Red apple",
        "ikan": "Fish",
        "udang": "Shrimp",
        "elang": "Eagle",
        "obat": "Pill",
        "bola": "Soccer ball",
        "buku": "Books",
        "ibu": "Woman",
        "baba": "Man",
        "susu": "Glass of milk",
        "roti": "Bread",
        "topi": "Billed cap",
        "meja": "Chair",
    },
}


def fetch_bytes(url: str) -> bytes:
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "dunia-anak-ceria-asset-fetcher/1.0"},
    )
    with urllib.request.urlopen(req, timeout=20) as resp:
        return resp.read()


def resolve_png_url(folder_name: str) -> str:
    slug = folder_name.lower().replace(" ", "_")
    encoded_folder = urllib.parse.quote(folder_name)
    candidates = [
        f"{RAW_BASE}/{encoded_folder}/3D/{slug}_3d.png",
        f"{RAW_BASE}/{encoded_folder}/Default/3D/{slug}_3d_default.png",
    ]
    for url in candidates:
        try:
            req = urllib.request.Request(
                url,
                method="HEAD",
                headers={"User-Agent": "dunia-anak-ceria-asset-fetcher/1.0"},
            )
            with urllib.request.urlopen(req, timeout=15) as resp:
                if resp.status == 200:
                    return url
        except urllib.error.HTTPError:
            continue

    # Fallback: query GitHub directory listing for exact filename
    for sub in ("3D", "Default/3D"):
        api_url = f"{API_BASE}/{encoded_folder}/{sub}"
        try:
            data = json.loads(fetch_bytes(api_url).decode("utf-8"))
            for entry in data:
                if entry.get("name", "").endswith(".png"):
                    return entry["download_url"]
        except Exception:
            continue

    raise RuntimeError(f"Could not find 3D PNG for '{folder_name}'")


def download_one(category: str, item_id: str, folder_name: str) -> tuple[str, int]:
    out_dir = os.path.join("assets", "images", category)
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, f"{item_id}.webp")

    url = resolve_png_url(folder_name)
    png_bytes = fetch_bytes(url)

    img = Image.open(io.BytesIO(png_bytes)).convert("RGBA")
    if img.width > 256 or img.height > 256:
        img.thumbnail((256, 256), Image.Resampling.LANCZOS)
    img.save(out_path, format="WEBP", quality=92, method=6)
    return out_path, os.path.getsize(out_path)


def main() -> int:
    jobs = [
        (category, item_id, folder_name)
        for category, items in ASSETS.items()
        for item_id, folder_name in items.items()
    ]

    ok = 0
    failed = []
    total_bytes = 0

    with ThreadPoolExecutor(max_workers=8) as pool:
        future_map = {
            pool.submit(download_one, cat, item_id, folder): (cat, item_id, folder)
            for cat, item_id, folder in jobs
        }
        for fut in as_completed(future_map):
            cat, item_id, folder = future_map[fut]
            try:
                path, size = fut.result()
                ok += 1
                total_bytes += size
                print(f"[OK] {path} ({size / 1024:.1f} KB) <- {folder}")
            except Exception as exc:
                failed.append((cat, item_id, folder, str(exc)))
                print(f"[FAIL] {cat}/{item_id} ({folder}): {exc}", file=sys.stderr)

    print(
        f"\nDone: {ok}/{len(jobs)} assets downloaded "
        f"(total {total_bytes / 1024:.1f} KB)."
    )
    if failed:
        print("Failed items:", failed, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
