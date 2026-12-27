#!/usr/bin/env python3
"""Generate AMOLED-first starter wallpapers, cover art, and ambient WAV loops."""

from __future__ import annotations

import json
import math
import os
import struct
import wave
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
WALL_DIR = ROOT / "assets" / "wallpapers"
COVER_DIR = ROOT / "assets" / "covers"
AUDIO_DIR = ROOT / "assets" / "audio"
CATALOGUE_PATH = ROOT / "assets" / "catalogue" / "catalogue.json"

W, H = 1440, 2560
GOLD = (212, 175, 55, 255)
ASH = (168, 170, 184, 255)
RUDRA = (224, 122, 95, 255)
BLACK = (5, 5, 8, 255)

FONT_SERIF = "/System/Library/Fonts/NewYork.ttf"
FONT_HI = "/System/Library/Fonts/Supplemental/Devanagari Sangam MN.ttc"
FONT_SANS = "/System/Library/Fonts/Supplemental/Arial Unicode.ttf"


def font(path: str, size: int) -> ImageFont.FreeTypeFont:
    try:
        return ImageFont.truetype(path, size=size)
    except OSError:
        return ImageFont.load_default()


def new_canvas() -> Image.Image:
    img = Image.new("RGBA", (W, H), BLACK)
    return img


def add_stars(draw: ImageDraw.ImageDraw, count: int, seed: int) -> None:
    x = seed * 1103515245 + 12345
    for _ in range(count):
        x = (1103515245 * x + 12345) & 0x7FFFFFFF
        px = x % W
        x = (1103515245 * x + 12345) & 0x7FFFFFFF
        py = x % int(H * 0.62)
        x = (1103515245 * x + 12345) & 0x7FFFFFFF
        r = 1 + (x % 2)
        alpha = 90 + (x % 120)
        draw.ellipse((px, py, px + r, py + r), fill=(232, 226, 208, alpha))


def crescent(draw: ImageDraw.ImageDraw, cx: int, cy: int, r: int, fill=GOLD) -> None:
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=fill)
    offset = int(r * 0.38)
    draw.ellipse(
        (cx - r + offset, cy - r - int(r * 0.08), cx + r + offset, cy + r - int(r * 0.08)),
        fill=BLACK,
    )


def trishul(draw: ImageDraw.ImageDraw, cx: int, top: int, height: int, color=GOLD) -> None:
    shaft_w = max(8, height // 42)
    draw.rectangle((cx - shaft_w // 2, top + height // 5, cx + shaft_w // 2, top + height), fill=color)
    prong_h = height // 4
    spread = height // 7
    for dx in (-spread, 0, spread):
        x = cx + dx
        draw.polygon(
            [
                (x, top),
                (x - shaft_w, top + prong_h),
                (x + shaft_w, top + prong_h),
            ],
            fill=color,
        )
        draw.rectangle((x - shaft_w // 2, top + prong_h - 4, x + shaft_w // 2, top + height // 3), fill=color)
    draw.arc((cx - spread - 18, top + height // 5, cx + spread + 18, top + height // 5 + 70), 200, 340, fill=color, width=6)


def mountains(draw: ImageDraw.ImageDraw, base_y: int, color=(18, 18, 26, 255), peak=GOLD) -> None:
    peaks = [
        (0, base_y + 80),
        (220, base_y - 40),
        (420, base_y + 30),
        (720, base_y - 220),
        (980, base_y - 20),
        (1180, base_y - 90),
        (1440, base_y + 60),
        (1440, H),
        (0, H),
    ]
    draw.polygon(peaks, fill=color)
    draw.line([(420, base_y + 30), (720, base_y - 220), (980, base_y - 20)], fill=peak, width=3)


def lingam(draw: ImageDraw.ImageDraw, cx: int, cy: int, scale: float = 1.0) -> None:
    w = int(150 * scale)
    h = int(260 * scale)
    draw.ellipse((cx - int(210 * scale), cy + int(70 * scale), cx + int(210 * scale), cy + int(150 * scale)), fill=(28, 26, 22, 255), outline=GOLD, width=4)
    draw.rounded_rectangle((cx - w // 2, cy - h // 2, cx + w // 2, cy + h // 3), radius=w // 2, fill=(22, 20, 18, 255), outline=GOLD, width=5)
    draw.arc((cx - 28, cy - 40, cx + 28, cy + 30), 200, 340, fill=ASH, width=4)
    crescent(draw, cx, cy - int(h * 0.72), int(34 * scale))


def rudraksha_ring(draw: ImageDraw.ImageDraw, cx: int, cy: int, radius: int, beads: int = 27) -> None:
    for i in range(beads):
        ang = (2 * math.pi * i) / beads - math.pi / 2
        x = int(cx + math.cos(ang) * radius)
        y = int(cy + math.sin(ang) * radius)
        draw.ellipse((x - 11, y - 11, x + 11, y + 11), fill=(62, 38, 24, 255), outline=GOLD, width=2)


def glow(img: Image.Image, cx: int, cy: int, radius: int, color=(212, 175, 55, 70)) -> Image.Image:
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    d.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=color)
    overlay = overlay.filter(ImageFilter.GaussianBlur(radius=radius // 3))
    return Image.alpha_composite(img, overlay)


def caption(img: Image.Image, en: str, hi: str) -> Image.Image:
    draw = ImageDraw.Draw(img)
    draw.text((W // 2, H - 280), en, font=font(FONT_SERIF, 54), fill=GOLD, anchor="mm")
    draw.text((W // 2, H - 200), hi, font=font(FONT_HI, 44), fill=ASH, anchor="mm")
    draw.text((W // 2, H - 130), "ॐ नमः शिवाय", font=font(FONT_HI, 36), fill=(212, 175, 55, 180), anchor="mm")
    return img


def render_scene(kind: str, title_en: str, title_hi: str, seed: int) -> Image.Image:
    img = new_canvas()
    draw = ImageDraw.Draw(img, "RGBA")
    add_stars(draw, 90, seed)
    if kind == "adiyogi":
        img = glow(img, W // 2, 860, 280, (212, 175, 55, 55))
        draw = ImageDraw.Draw(img, "RGBA")
        crescent(draw, W // 2, 520, 70)
        # Adiyogi silhouette: seated yogi with crescent
        draw.ellipse((W // 2 - 70, 700, W // 2 + 70, 840), fill=(16, 16, 22, 255), outline=GOLD, width=3)
        draw.polygon([(W // 2 - 160, 1180), (W // 2, 860), (W // 2 + 160, 1180)], fill=(14, 14, 20, 255))
        draw.polygon([(W // 2 - 260, 1320), (W // 2 - 40, 1120), (W // 2 + 40, 1120), (W // 2 + 260, 1320), (W // 2 + 180, 1380), (W // 2 - 180, 1380)], fill=(12, 12, 18, 255))
        trishul(draw, W // 2 + 210, 760, 420)
        mountains(draw, 1680, peak=(80, 70, 40, 255))
    elif kind == "kailash":
        img = glow(img, W // 2, 980, 340, (168, 170, 184, 40))
        draw = ImageDraw.Draw(img, "RGBA")
        crescent(draw, 1080, 420, 86)
        mountains(draw, 1500)
        draw.polygon([(560, 1500), (720, 980), (900, 1500)], fill=(10, 10, 16, 255))
        draw.line([(720, 980), (720, 1500)], fill=GOLD, width=2)
    elif kind == "jyotirlinga":
        img = glow(img, W // 2, 1180, 300, (224, 122, 95, 40))
        draw = ImageDraw.Draw(img, "RGBA")
        lingam(draw, W // 2, 1180, 1.35)
        rudraksha_ring(draw, W // 2, 1180, 340, 36)
        mountains(draw, 1860, color=(12, 12, 18, 255), peak=(90, 78, 42, 255))
    elif kind == "dhyana":
        img = glow(img, W // 2, 1100, 260, (212, 175, 55, 48))
        draw = ImageDraw.Draw(img, "RGBA")
        rudraksha_ring(draw, W // 2, 1120, 280, 27)
        draw.ellipse((W // 2 - 90, 980, W // 2 + 90, 1160), outline=GOLD, width=4)
        draw.arc((W // 2 - 50, 1040, W // 2 + 50, 1140), 20, 160, fill=ASH, width=4)
        crescent(draw, W // 2, 760, 54)
        mountains(draw, 1780, peak=(70, 64, 40, 255))
    elif kind == "somwar":
        img = glow(img, W // 2, 900, 320, (212, 175, 55, 60))
        draw = ImageDraw.Draw(img, "RGBA")
        crescent(draw, W // 2, 620, 120)
        trishul(draw, W // 2, 820, 620)
        rudraksha_ring(draw, W // 2, 1280, 220, 18)
        mountains(draw, 1800)
    elif kind == "live":
        img = glow(img, 420, 700, 240, (212, 175, 55, 50))
        img = glow(img, 1040, 980, 220, (168, 170, 184, 40))
        draw = ImageDraw.Draw(img, "RGBA")
        crescent(draw, 420, 560, 78)
        trishul(draw, 1040, 720, 540)
        mountains(draw, 1620)
        rudraksha_ring(draw, 720, 1280, 180, 18)
    elif kind == "amoled":
        draw = ImageDraw.Draw(img, "RGBA")
        crescent(draw, W // 2, 780, 96)
        draw.ellipse((W // 2 - 8, 1180, W // 2 + 8, 1196), fill=GOLD)
        mountains(draw, 1900, color=(8, 8, 12, 255), peak=(60, 54, 32, 255))
    else:
        draw = ImageDraw.Draw(img, "RGBA")
        crescent(draw, W // 2, 700, 80)
        trishul(draw, W // 2, 900, 500)
        mountains(draw, 1700)
    return caption(img.convert("RGBA"), title_en, title_hi).convert("RGB")


WALLPAPERS = [
    ("shiva-001", "adiyogi", "Adiyogi Stillness", "आदियोगी स्थिरता", "adiyogi-minimal", "static_4k", True, True, False, ["adiyogi", "amoled", "dhyana"]),
    ("shiva-002", "amoled", "Pure Black Crescent", "शुद्ध काला चंद्र", "amoled-pure-black", "static_4k", True, True, False, ["amoled", "crescent"]),
    ("shiva-003", "kailash", "Kailash Crescent Night", "कैलाश चंद्र रात्रि", "kailash-cosmic", "static_4k", True, True, False, ["kailash", "somwar", "amoled"]),
    ("shiva-004", "jyotirlinga", "Somnath Jyotirlinga", "सोमनाथ ज्योतिर्लिंग", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "somnath"]),
    ("shiva-005", "jyotirlinga", "Mallikarjuna Radiance", "मल्लिकार्जुन तेज", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "mallikarjuna"]),
    ("shiva-006", "jyotirlinga", "Mahakaleshwar Night", "महाकालेश्वर रात्रि", "jyotirlinga-twelve", "static_4k", True, True, True, ["jyotirlinga", "mahakal"]),
    ("shiva-007", "jyotirlinga", "Omkareshwar Still Waters", "ॐकारेश्वर शांत जल", "jyotirlinga-twelve", "static_hd", False, True, False, ["jyotirlinga", "omkar"]),
    ("shiva-008", "jyotirlinga", "Kedarnath Snow Silence", "केदारनाथ हिम मौन", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "kedarnath"]),
    ("shiva-009", "jyotirlinga", "Bhimashankar Forest Dark", "भीमाशंकर वन अंधकार", "jyotirlinga-twelve", "static_hd", False, True, False, ["jyotirlinga", "bhimashankar"]),
    ("shiva-010", "jyotirlinga", "Kashi Vishwanath Glow", "काशी विश्वनाथ आभा", "jyotirlinga-twelve", "static_4k", True, True, True, ["jyotirlinga", "kashi"]),
    ("shiva-011", "jyotirlinga", "Trimbakeshwar Source", "त्र्यंबकेश्वर स्रोत", "jyotirlinga-twelve", "static_hd", True, True, False, ["jyotirlinga", "trimbak"]),
    ("shiva-012", "jyotirlinga", "Vaidyanath Healing Light", "वैद्यनाथ आरोग्य ज्योति", "jyotirlinga-twelve", "static_hd", False, True, False, ["jyotirlinga", "vaidyanath"]),
    ("shiva-013", "jyotirlinga", "Nageshwar Dawn", "नागेश्वर उषा", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "nageshwar"]),
    ("shiva-014", "jyotirlinga", "Rameshwaram Shore", "रामेश्वरम तट", "jyotirlinga-twelve", "static_hd", True, True, False, ["jyotirlinga", "rameshwaram"]),
    ("shiva-015", "jyotirlinga", "Grishneshwar Quiet Flame", "घृष्णेश्वर शांत ज्योति", "jyotirlinga-twelve", "static_4k", True, True, False, ["jyotirlinga", "grishneshwar"]),
    ("shiva-016", "dhyana", "Dhyana Rudraksha", "ध्यान रुद्राक्ष", "adiyogi-minimal", "static_4k", True, True, False, ["dhyana", "rudraksha"]),
    ("shiva-017", "somwar", "Somwar Trishul Gold", "सोमवार त्रिशूल स्वर्ण", "amoled-pure-black", "static_4k", True, True, False, ["somwar", "trishul", "amoled"]),
    ("shiva-018", "live", "Live Darshan Parallax", "लाइव दर्शन पैरालैक्स", "live-darshan", "live_parallax", True, True, True, ["live", "parallax", "kailash"]),
    ("shiva-019", "live", "Himalayan Drift", "हिमालयी प्रवाह", "live-darshan", "live_parallax", True, True, False, ["live", "himalaya"]),
    ("shiva-020", "kailash", "Cosmic Kailash Field", "ब्रह्मांडीय कैलाश", "kailash-cosmic", "static_4k", True, True, True, ["kailash", "cosmic"]),
    ("shiva-021", "adiyogi", "Adiyogi Crescent Seat", "आदियोगी चंद्र आसन", "adiyogi-minimal", "static_4k", True, True, False, ["adiyogi", "crescent"]),
    ("shiva-022", "amoled", "Vibhuti Night Field", "विभूति रात्रि क्षेत्र", "amoled-pure-black", "static_hd", True, True, False, ["amoled", "vibhuti"]),
    ("shiva-023", "dhyana", "Third Eye Stillness", "तृतीय नेत्र स्थिरता", "adiyogi-minimal", "static_4k", True, True, True, ["dhyana", "trinetra"]),
    ("shiva-024", "somwar", "Monday Abhishek Dark", "सोमवार अभिषेक अंधकार", "kailash-cosmic", "static_4k", True, True, False, ["somwar", "abhishek"]),
]


COLLECTIONS = [
    ("adiyogi-minimal", "Adiyogi Minimal", "आदियोगी मिनिमल", "Pure AMOLED Black", "शुद्ध एमोलेड ब्लैक", "shiva-001", 1),
    ("amoled-pure-black", "AMOLED Pure Black", "एमोलेड प्योर ब्लैक", "True black darshan", "सच्चा काला दर्शन", "shiva-002", 2),
    ("jyotirlinga-twelve", "12 Jyotirlingas", "१२ ज्योतिर्लिंग", "Sacred abodes of Shiva", "शिव के पावन धाम", "shiva-004", 3),
    ("kailash-cosmic", "Kailash Cosmic", "कैलाश कॉस्मिक", "Himalayan night silence", "हिमालयी रात्रि मौन", "shiva-003", 4),
    ("live-darshan", "Live Darshan", "लाइव दर्शन", "Subtle parallax motion", "सूक्ष्म पैरालैक्स गति", "shiva-018", 5),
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


def write_wav(path: Path, freqs: list[float], seconds: float = 8.0, volume: float = 0.18) -> None:
    rate = 22050
    n = int(rate * seconds)
    with wave.open(str(path), "w") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        frames = bytearray()
        for i in range(n):
            t = i / rate
            env = min(1.0, t * 3) * min(1.0, (seconds - t) * 3)
            sample = 0.0
            for idx, freq in enumerate(freqs):
                sample += math.sin(2 * math.pi * freq * t) * (0.55 if idx == 0 else 0.22)
                sample += 0.08 * math.sin(2 * math.pi * freq * 2 * t)
            # gentle amplitude pulse like a slow mala breath
            sample *= env * (0.82 + 0.18 * math.sin(2 * math.pi * 0.12 * t))
            val = int(max(-1.0, min(1.0, sample * volume * 4)) * 32767)
            frames += struct.pack("<h", val)
        wav.writeframes(frames)


def main() -> None:
    WALL_DIR.mkdir(parents=True, exist_ok=True)
    COVER_DIR.mkdir(parents=True, exist_ok=True)
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    CATALOGUE_PATH.parent.mkdir(parents=True, exist_ok=True)

    wallpapers = []
    for idx, item in enumerate(WALLPAPERS, start=1):
        wid, kind, en, hi, collection, wtype, depth, amoled, premium, tags = item
        image = render_scene(kind, en, hi, seed=idx * 17)
        rel = f"assets/wallpapers/{wid}.png"
        image.save(ROOT / rel, format="PNG", optimize=True)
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
        src = WALL_DIR / f"{cover_id}.png"
        cover = Image.open(src).resize((720, 1280), Image.Resampling.LANCZOS)
        cover_rel = f"assets/covers/{cid}.png"
        cover.save(ROOT / cover_rel, format="PNG", optimize=True)
        collections.append(
            {
                "id": cid,
                "title": {"en": en, "hi": hi},
                "subtitle": {"en": sen, "hi": shi},
                "coverUrl": f"asset://{cover_rel}",
                "order": order,
            }
        )

    mantras = []
    for date, sanskrit, translit, men, mhi, wallpaper_id in MANTRAS:
        mantras.append(
            {
                "id": f"mantra-{date}",
                "date": date,
                "sanskrit": sanskrit,
                "transliteration": translit,
                "meaning": {"en": men, "hi": mhi},
                "wallpaperId": wallpaper_id,
            }
        )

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
    CATALOGUE_PATH.write_text(json.dumps(catalogue, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    write_wav(AUDIO_DIR / "om_namah_shivaya.wav", [136.1, 204.15, 272.2], seconds=8.0)
    write_wav(AUDIO_DIR / "mahamrityunjaya.wav", [128.0, 192.0, 256.0], seconds=8.0, volume=0.16)
    write_wav(AUDIO_DIR / "himalayan_tanpura.wav", [110.0, 164.8, 220.0, 329.6], seconds=8.0, volume=0.14)
    print(f"Wrote {len(wallpapers)} wallpapers, {len(collections)} covers, catalogue, and audio loops.")


if __name__ == "__main__":
    main()
