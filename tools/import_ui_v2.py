#!/usr/bin/env python3
# Rahul ke bheje naye UI assets (ii.zip) ko ui/v2/ mein daalta hai:
# khaali transparent kinaare kaat-ta hai (trim) aur game ke liye sahi size mein chhota karta hai.
# Chalana:  python3 tools/import_ui_v2.py <unzipped ii folder>
import os
import sys

from PIL import Image

SRC = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "ui", "v2")

# naya naam: (zip wali file, max chaudai px)
PNG = {
    "btn_play.png": ("a_clean_png_graphic_with_transparent_background_a (1).png", 980),
    "btn_settings.png": ("file_0000000073a08211838cc56818701901.png", 256),
    "btn_character.png": ("file_0000000041388211ac0093130cf58424.png", 256),
    "btn_trophy.png": ("file_00000000082082118f4e31cecc48055d.png", 256),
    "btn_back.png": ("IMG_20261125_153030.png", 256),
    "btn_next.png": ("IMG_20261125_153049.png", 256),
    "btn_restart.png": ("file_000000009f7482118596846c931102d0.png", 256),
    "btn_close.png": ("file_00000000a6f08211806dd4ca54c299bd.png", 256),
    "btn_plus.png": ("file_00000000b7ac8211aca58a73ee0ce257.png", 200),
    "btn_help.png": ("green_help_button_transparent (1).png", 1100),
    "btn_quit.png": ("file_00000000341c8211b115f3b8048553c4.png", 1100),
    "btn_green.png": ("file_00000000327c82119d09ed110b9363e9.png", 1100),
    "btn_red.png": ("file_00000000db988211b2db4016d9d3deff.png", 1100),
    "btn_purple.png": ("file_00000000855882119111257127b2cafd.png", 1100),
    "btn_yellow.png": ("file_000000006d8c8211b5e7b292a911da58.png", 1100),
    "lvl_btn.png": ("file_00000000c42882119a5f07be6ce1ec7b.png", 300),
    "lvl_btn_cur.png": ("file_000000008bb08211a993f6252c0f1ec3.png", 300),
    "lvl_btn_lock.png": ("file_00000000180082119ade326a84e93bf5.png", 300),
    "map_header.png": ("level_button_transparent-1.png", 760),
    "coinbar.png": ("file_00000000719c82118a7c16461e410bc8.png", 620),
    "logo.png": ("file_000000004bd082118245f4851065915f.png", 1000),
    "hero.png": ("Joyful Boy in Red Swim Trunks.png", 800),
    "barrel.png": ("Glossy Blue Barrel with White Cap.png", 640),
    "icon_music.png": ("music_icon_transparent.png", 200),
    "icon_sound.png": ("sound_icon_transparent.png", 200),
    "icon_effect.png": ("effect_icon_transparent.png", 200),
    "rock_gray.png": ("file_00000000f0bc8211a6d5269ab115fce6.png", 340),
    "rock_gray2.png": ("file_000000001c708211959412b4ac9e2f88.png", 340),
    "rock_small.png": ("file_00000000b2208211ac7f3d06ba9f344c.png", 220),
    "rock_pink.png": ("pink_rock_true_transparent (1).png", 400),
    "tuft.png": ("file_00000000ec948211aca626d025108409.png", 240),
}
# poori screen wale background (transparent nahi)
JPG = {
    "home_bg.jpg": "file_00000000489482119bc7fb00018da55d.png",
    "map_bg.jpg": "file_00000000becc82118cb3d716501d4e6f.png",
}


def trim(im: Image.Image) -> Image.Image:
    # halke dhundhle (alpha < 16) pixel ginti mein nahi, warna kinaare kat-te hi nahi
    a = im.getchannel("A").point(lambda v: 255 if v >= 16 else 0)
    box = a.getbbox()
    if not box:
        return im
    pad = 4
    box = (max(0, box[0] - pad), max(0, box[1] - pad), min(im.width, box[2] + pad), min(im.height, box[3] + pad))
    return im.crop(box)


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for name, (src, max_w) in PNG.items():
        im = trim(Image.open(os.path.join(SRC, src)).convert("RGBA"))
        if im.width > max_w:
            im = im.resize((max_w, round(im.height * max_w / im.width)), Image.LANCZOS)
        im.save(os.path.join(OUT, name), optimize=True)
        print(f"{name:22s} {im.size}")
    for name, src in JPG.items():
        im = Image.open(os.path.join(SRC, src)).convert("RGB")
        im.save(os.path.join(OUT, name), quality=90)
        print(f"{name:22s} {im.size}")


main()
