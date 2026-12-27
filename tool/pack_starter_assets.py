#!/usr/bin/env python3
"""Pack self-generated AMOLED starter art, icons, splash, audio, and catalogue."""

from __future__ import annotations

import json
import math
import struct
import wave
from pathlib import Path

from PIL import Image, ImageEnhance, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SRC = Path("/opt/cursor/artifacts/assets")
WALL = ROOT / "assets" / "wallpapers"
COVER = ROOT / "assets" / "covers"
AUDIO = ROOT / "assets" / "audio"
ICON = ROOT / "assets" / "branding"
CATALOGUE = ROOT / "assets" / "catalogue" / "catalogue.json"

W, H = 1440, 2560


def load_hero(name: str) -> Image.Image:
    path = SRC / f"{name}.jpg"
    if not path.exists():
        path = SRC / f"{name}.png"
    img = Image.open(path).convert("RGB")
    return ImageOps.fit(img, (W, H), method=Image.Resampling.LANCZOS, centering=(0.5, 0.45))


def grade(img: Image.Image, *, color=1.0, contrast=1.0, brightness=1.0, crop=0.0) -> Image.Image:
    out = img
    if crop:
        dx = int(W * crop)
        dy = int(H * crop)
        out = out.crop((dx, dy, W - dx // 2, H - dy // 2))
        out = ImageOps.fit(out, (W, H), method=Image.Resampling.LANCZOS)
    out = ImageEnhance.Color(out).enhance(color)
    out = ImageEnhance.Contrast(out).enhance(contrast)
    out = ImageEnhance.Brightness(out).enhance(brightness)
    return out


def save_png(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, format="PNG", optimize=True)


def write_wav(path: Path, samples: list[float], rate: int = 22050) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        frames = bytearray()
        for sample in samples:
            val = int(max(-1.0, min(1.0, sample)) * 32767)
            frames += struct.pack("<h", val)
        wav.writeframes(frames)


def fade(i: int, n: int, rate: int) -> float:
    t = i / rate
    seconds = n / rate
    return min(1.0, t * 2.4) * min(1.0, (seconds - t) * 2.4)


def tanpura(seconds: float = 10.0) -> list[float]:
    rate = 22050
    n = int(rate * seconds)
    out = []
    for i in range(n):
        t = i / rate
        # Sa-Pa drone with gentle jawari shimmer
        s = (
            0.42 * math.sin(2 * math.pi * 130.81 * t)
            + 0.28 * math.sin(2 * math.pi * 196.00 * t)
            + 0.16 * math.sin(2 * math.pi * 261.63 * t)
            + 0.08 * math.sin(2 * math.pi * 392.00 * t)
            + 0.04 * math.sin(2 * math.pi * 523.25 * t + 0.4 * math.sin(2 * math.pi * 5.5 * t))
        )
        pulse = 0.86 + 0.14 * math.sin(2 * math.pi * 0.11 * t)
        out.append(s * pulse * fade(i, n, rate) * 0.28)
    return out


def om_resonance(seconds: float = 10.0) -> list[float]:
    rate = 22050
    n = int(rate * seconds)
    out = []
    for i in range(n):
        t = i / rate
        # 136.1 Hz Om fundamental with vocal-like partials
        s = (
            0.50 * math.sin(2 * math.pi * 136.1 * t)
            + 0.22 * math.sin(2 * math.pi * 272.2 * t)
            + 0.12 * math.sin(2 * math.pi * 408.3 * t)
            + 0.06 * math.sin(2 * math.pi * 544.4 * t)
        )
        breath = 0.78 + 0.22 * math.sin(2 * math.pi * 0.08 * t)
        out.append(s * breath * fade(i, n, rate) * 0.30)
    return out


def mahamrityunjaya(seconds: float = 10.0) -> list[float]:
    rate = 22050
    n = int(rate * seconds)
    out = []
    for i in range(n):
        t = i / rate
        s = (
            0.46 * math.sin(2 * math.pi * 128.0 * t)
            + 0.24 * math.sin(2 * math.pi * 192.0 * t)
            + 0.14 * math.sin(2 * math.pi * 256.0 * t)
            + 0.07 * math.sin(2 * math.pi * 320.0 * t)
        )
        out.append(s * fade(i, n, rate) * 0.28)
    return out


def temple_bell(seconds: float = 8.0) -> list[float]:
    rate = 22050
    n = int(rate * seconds)
    out = []
    partials = [(528.0, 1.0), (792.0, 0.45), (1056.0, 0.28), (1320.0, 0.16), (176.0, 0.2)]
    for i in range(n):
        t = i / rate
        strike = 0.0 if t > 0.02 else 1.0
        s = 0.0
        for freq, amp in partials:
            decay = math.exp(-t * (1.1 + freq / 1800.0))
            s += amp * decay * math.sin(2 * math.pi * freq * t)
        # second softer strike mid-loop
        t2 = t - 3.6
        if t2 > 0:
            for freq, amp in partials:
                decay = math.exp(-t2 * (1.2 + freq / 1800.0))
                s += 0.55 * amp * decay * math.sin(2 * math.pi * freq * t2)
        out.append(s * fade(i, n, rate) * 0.22)
        _ = strike
    return out


def square_icon(src: Image.Image, size: int) -> Image.Image:
    img = ImageOps.fit(src.convert("RGB"), (size, size), method=Image.Resampling.LANCZOS)
    return img


def write_android_icons(src: Image.Image, res_dir: Path) -> None:
    sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in sizes.items():
        dest = res_dir / folder / "ic_launcher.png"
        dest.parent.mkdir(parents=True, exist_ok=True)
        square_icon(src, size).save(dest, format="PNG")
    # adaptive foreground
    fg = res_dir / "mipmap-xxxhdpi" / "ic_launcher_foreground.png"
    square_icon(src, 432).save(fg, format="PNG")


def write_ios_icons(src: Image.Image, dest_dir: Path) -> None:
    mapping = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    dest_dir.mkdir(parents=True, exist_ok=True)
    for name, size in mapping.items():
        square_icon(src, size).save(dest_dir / name, format="PNG")


def write_splash(src: Image.Image, dest: Path, size=(1242, 2688)) -> None:
    canvas = Image.new("RGB", size, (5, 5, 8))
    emblem = ImageOps.contain(src.convert("RGB"), (int(size[0] * 0.42), int(size[0] * 0.42)))
    x = (size[0] - emblem.width) // 2
    y = (size[1] - emblem.height) // 2
    canvas.paste(emblem, (x, y))
    dest.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dest, format="PNG")


WALLPAPERS = [
    ("shiva-001", "hero_adiyogi", None, "Adiyogi Stillness", "आदियोगी स्थिरता", "adiyogi-minimal", "static_4k", True, True, False, ["adiyogi", "amoled", "dhyana"]),
    ("shiva-002", "hero_kailash", {"brightness": 0.82, "contrast": 1.12}, "Pure Black Crescent", "शुद्ध काला चंद्र", "amoled-pure-black", "static_4k", True, True, False, ["amoled", "crescent"]),
    ("shiva-003", "hero_kailash", None, "Kailash Crescent Night", "कैलाश चंद्र रात्रि", "kailash-cosmic", "static_4k", True, True, False, ["kailash", "somwar", "amoled"]),
    ("shiva-004", "hero_somnath", None, "Somnath Jyotirlinga", "सोमनाथ ज्योतिर्लिंग", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "somnath"]),
    ("shiva-005", "hero_lingam", None, "Mallikarjuna Radiance", "मल्लिकार्जुन तेज", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "mallikarjuna"]),
    ("shiva-006", "hero_mahakal", None, "Mahakaleshwar Night", "महाकालेश्वर रात्रि", "jyotirlinga-twelve", "static_4k", True, True, True, ["jyotirlinga", "mahakal"]),
    ("shiva-007", "hero_omkar", None, "Omkareshwar Still Waters", "ॐकारेश्वर शांत जल", "jyotirlinga-twelve", "static_hd", False, True, False, ["jyotirlinga", "omkar"]),
    ("shiva-008", "hero_kedarnath", None, "Kedarnath Snow Silence", "केदारनाथ हिम मौन", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "kedarnath"]),
    ("shiva-009", "hero_forest", None, "Bhimashankar Forest Dark", "भीमाशंकर वन अंधकार", "jyotirlinga-twelve", "static_hd", False, True, False, ["jyotirlinga", "bhimashankar"]),
    ("shiva-010", "hero_kashi", None, "Kashi Vishwanath Glow", "काशी विश्वनाथ आभा", "jyotirlinga-twelve", "static_4k", True, True, True, ["jyotirlinga", "kashi"]),
    ("shiva-011", "hero_omkar", {"crop": 0.04, "color": 0.9, "contrast": 1.08}, "Trimbakeshwar Source", "त्र्यंबकेश्वर स्रोत", "jyotirlinga-twelve", "static_hd", True, True, False, ["jyotirlinga", "trimbak"]),
    ("shiva-012", "hero_mahakal", {"color": 1.12, "brightness": 1.05}, "Vaidyanath Healing Light", "वैद्यनाथ आरोग्य ज्योति", "jyotirlinga-twelve", "static_hd", False, True, False, ["jyotirlinga", "vaidyanath"]),
    ("shiva-013", "hero_somnath", {"crop": 0.05, "brightness": 0.92}, "Nageshwar Dawn", "नागेश्वर उषा", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "nageshwar"]),
    ("shiva-014", "hero_rameshwaram", None, "Rameshwaram Shore", "रामेश्वरम तट", "jyotirlinga-twelve", "static_hd", True, True, False, ["jyotirlinga", "rameshwaram"]),
    ("shiva-015", "hero_forest", {"crop": 0.03, "contrast": 1.1}, "Grishneshwar Quiet Flame", "घृष्णेश्वर शांत ज्योति", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "grishneshwar"]),
    ("shiva-016", "hero_dhyana", None, "Dhyana Rudraksha", "ध्यान रुद्राक्ष", "adiyogi-minimal", "static_4k", True, True, False, ["dhyana", "rudraksha"]),
    ("shiva-017", "hero_somwar", None, "Somwar Abhishek Gold", "सोमवार अभिषेक स्वर्ण", "amoled-pure-black", "static_4k", True, True, False, ["somwar", "abhishek", "amoled"]),
    ("shiva-018", "hero_live", None, "Live Darshan Parallax", "लाइव दर्शन पैरालैक्स", "live-darshan", "live_parallax", True, True, True, ["live", "parallax", "kailash"]),
    ("shiva-019", "hero_cosmic", None, "Himalayan Drift", "हिमालयी प्रवाह", "live-darshan", "live_parallax", True, True, False, ["live", "himalaya"]),
    ("shiva-020", "hero_cosmic", {"contrast": 1.08, "color": 1.05}, "Cosmic Kailash Field", "ब्रह्मांडीय कैलाश", "kailash-cosmic", "static_4k", True, True, True, ["kailash", "cosmic"]),
    ("shiva-021", "hero_adiyogi", {"crop": 0.03, "contrast": 1.06}, "Adiyogi Crescent Seat", "आदियोगी चंद्र आसन", "adiyogi-minimal", "static_4k", True, True, False, ["adiyogi", "crescent"]),
    ("shiva-022", "hero_dhyana", {"brightness": 0.88, "contrast": 1.1}, "Vibhuti Night Field", "विभूति रात्रि क्षेत्र", "amoled-pure-black", "static_hd", True, True, False, ["amoled", "vibhuti"]),
    ("shiva-023", "hero_trishul", None, "Sacred Trishul Gold", "पवित्र त्रिशूल स्वर्ण", "trishul-damaru", "static_4k", True, True, True, ["trishul", "gold"]),
    ("shiva-024", "hero_damaru", None, "Damaru Crescent Night", "डमरू चंद्र रात्रि", "trishul-damaru", "static_4k", True, True, False, ["damaru", "crescent"]),
]

COLLECTIONS = [
    ("adiyogi-minimal", "Adiyogi Minimal", "आदियोगी मिनिमल", "Pure AMOLED Black", "शुद्ध एमोलेड ब्लैक", "shiva-001", 1),
    ("amoled-pure-black", "AMOLED Pure Black", "एमोलेड प्योर ब्लैक", "True black darshan", "सच्चा काला दर्शन", "shiva-002", 2),
    ("jyotirlinga-twelve", "12 Jyotirlingas", "१२ ज्योतिर्लिंग", "Sacred abodes of Shiva", "शिव के पावन धाम", "shiva-004", 3),
    ("kailash-cosmic", "Kailash Cosmic", "कैलाश कॉस्मिक", "Himalayan night silence", "हिमालयी रात्रि मौन", "shiva-003", 4),
    ("live-darshan", "Live Darshan", "लाइव दर्शन", "Subtle parallax motion", "सूक्ष्म पैरालैक्स गति", "shiva-018", 5),
    ("trishul-damaru", "Sacred Trishul & Damaru", "पवित्र त्रिशूल और डमरू", "Gold emblems on true black", "सच्चे काले पर स्वर्ण प्रतीक", "shiva-023", 6),
]

MANTRAS = [
    ("2026-12-27", "ॐ नमः शिवाय", "Om Namah Shivaya", "I bow in stillness to the auspicious inner Self.", "मैं मंगलमय परम शिव को नमन करता हूँ।", "shiva-001"),
    ("2026-12-28", "ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्", "Om Tryambakam Yajamahe", "We worship the three-eyed Lord who nourishes all life.", "हम त्रिनेत्र भगवान की आराधना करते हैं जो जीवन का पोषण करते हैं।", "shiva-003"),
    ("2026-12-29", "कर्पूरगौरं करुणावतारं संसारसारं भुजगेन्द्रहारम्", "Karpura Gauram Karunavataram", "Salutations to the camphor-white embodiment of compassion.", "कपूर जैसे गौर, करुणा के अवतार को नमन।", "shiva-016"),
    ("2026-12-30", "ॐ नमः शिवाय शान्ताय कारणत्रयहेतवे", "Om Namah Shivaya Shantaya", "Salutations to the peaceful Shiva, source of the three causes.", "शांत शिव को नमन, जो तीन कारणों के हेतु हैं।", "shiva-017"),
    ("2026-12-31", "महादेवं महात्मानं महायोगिनमव्ययम्", "Mahadevam Mahatmanam", "I remember Mahadeva, the great yogi beyond decay.", "मैं महादेव, अविनाशी महायोगी का स्मरण करता हूँ।", "shiva-018"),
    ("2027-01-01", "शिवाय विष्णुरूपाय शिवरूपाय विष्णवे", "Shivaya Vishnurupaya", "Shiva and Vishnu are one auspicious truth.", "शिव और विष्णु एक ही मंगलमय सत्य हैं।", "shiva-021"),
    ("2027-01-02", "नमामि शम्भुं पुरुषं पुराणं नमामि सर्वज्ञमपारभावम्", "Namami Shambhum Purusham", "I bow to the ancient all-knowing Shambhu.", "मैं पुराण पुरुष सर्वज्ञ शम्भु को नमन करता हूँ।", "shiva-008"),
]


def main() -> None:
    WALL.mkdir(parents=True, exist_ok=True)
    COVER.mkdir(parents=True, exist_ok=True)
    AUDIO.mkdir(parents=True, exist_ok=True)
    ICON.mkdir(parents=True, exist_ok=True)
    CATALOGUE.parent.mkdir(parents=True, exist_ok=True)

    wallpapers = []
    for item in WALLPAPERS:
        wid, src, grade_opts, en, hi, collection, wtype, depth, amoled, premium, tags = item
        image = load_hero(src)
        if grade_opts:
            image = grade(image, **grade_opts)
        rel = f"assets/wallpapers/{wid}.png"
        save_png(image, ROOT / rel)
        wallpapers.append(
            {
                "id": wid,
                "title": {"en": en, "hi": hi},
                "collectionId": collection,
                "imageUrl": f"asset://{rel}",
                "ultraHdUrl": f"asset://{rel}",
                "liveMotionUrl": f"asset://{rel}" if wtype == "live_parallax" else None,
                "type": wtype,
                "depthReady": depth,
                "amoledPureBlack": amoled,
                "isPremium": premium,
                "tags": tags,
                "createdAt": "2026-12-27T00:00:00Z",
            }
        )

    collections = []
    for cid, en, hi, sen, shi, cover_id, order in COLLECTIONS:
        cover = Image.open(WALL / f"{cover_id}.png").resize((720, 1280), Image.Resampling.LANCZOS)
        cover_rel = f"assets/covers/{cid}.png"
        save_png(cover, ROOT / cover_rel)
        collections.append(
            {
                "id": cid,
                "title": {"en": en, "hi": hi},
                "subtitle": {"en": sen, "hi": shi},
                "coverUrl": f"asset://{cover_rel}",
                "order": order,
            }
        )

    mantras = [
        {
            "id": f"mantra-{date}",
            "date": date,
            "sanskrit": sanskrit,
            "transliteration": translit,
            "meaning": {"en": men, "hi": mhi},
            "wallpaperId": wallpaper_id,
        }
        for date, sanskrit, translit, men, mhi, wallpaper_id in MANTRAS
    ]

    catalogue = {
        "schemaVersion": 2,
        "updatedAt": "2026-12-27T00:00:00Z",
        "activeFestival": {
            "id": "somwar-special",
            "badge": {"en": "Somwar Darshan", "hi": "सोमवार दर्शन"},
            "title": {"en": "Sacred Monday Blessings", "hi": "पावन सोमवार आशीर्वाद"},
            "accentHex": "#D4AF37",
            "featuredCollectionId": "adiyogi-minimal",
            "startsAt": "2026-12-28T00:00:00+05:30",
            "endsAt": "2026-12-28T23:59:59+05:30",
        },
        "collections": collections,
        "wallpapers": wallpapers,
        "dailyMantras": mantras,
    }
    CATALOGUE.write_text(json.dumps(catalogue, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ROOT / "content_pipeline" / "seed").mkdir(parents=True, exist_ok=True)
    (ROOT / "content_pipeline" / "seed" / "catalogue.json").write_text(
        CATALOGUE.read_text(encoding="utf-8"), encoding="utf-8"
    )

    write_wav(AUDIO / "om_namah_shivaya.wav", om_resonance())
    write_wav(AUDIO / "mahamrityunjaya.wav", mahamrityunjaya())
    write_wav(AUDIO / "himalayan_tanpura.wav", tanpura())
    write_wav(AUDIO / "temple_bell.wav", temple_bell())

    consumer_icon = Image.open(SRC / "icon_consumer.jpg")
    admin_icon = Image.open(SRC / "icon_admin.jpg")
    save_png(square_icon(consumer_icon, 1024), ICON / "consumer_icon.png")
    save_png(square_icon(admin_icon, 1024), ICON / "admin_icon.png")
    write_android_icons(consumer_icon, ROOT / "android" / "app" / "src" / "main" / "res")
    write_ios_icons(consumer_icon, ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset")
    write_android_icons(admin_icon, ROOT / "admin_app" / "android" / "app" / "src" / "main" / "res")

    splash_consumer = ROOT / "assets" / "branding" / "splash_consumer.png"
    splash_admin = ROOT / "assets" / "branding" / "splash_admin.png"
    write_splash(consumer_icon, splash_consumer)
    write_splash(admin_icon, splash_admin)
    # Android splash drawables
    for res in (
        ROOT / "android" / "app" / "src" / "main" / "res",
        ROOT / "admin_app" / "android" / "app" / "src" / "main" / "res",
    ):
        drawable = res / "drawable"
        drawable.mkdir(parents=True, exist_ok=True)
        icon = consumer_icon if "admin_app" not in str(res) else admin_icon
        square_icon(icon, 288).save(drawable / "splash_logo.png", format="PNG")

    # iOS launch images
    launch = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    write_splash(consumer_icon, launch / "LaunchImage.png", (168, 185))
    write_splash(consumer_icon, launch / "LaunchImage@2x.png", (336, 370))
    write_splash(consumer_icon, launch / "LaunchImage@3x.png", (504, 555))

    print("Packed starter wallpapers, covers, icons, splash, audio, and catalogue.")


if __name__ == "__main__":
    main()
