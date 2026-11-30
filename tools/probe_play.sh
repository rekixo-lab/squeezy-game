#!/usr/bin/env bash
# DEV: phone par game KHUD khelta hai (debug build, AutoplayProbe) aur har ~1 sec screenshot leta hai,
# har character ke liye. Phone par koi tap nahi. Screen ON aur unlocked rehni chahiye.
#   bash tools/probe_play.sh [chars...]          default: squeezy panda orangutan polarbear
#   EXTRA=no_fat bash tools/probe_play.sh squeezy  (flag jodo: no_fat / no_face / no_mouth)
#   SHOTS=25 (kitne screenshots)
# Screenshots: build/test/play/<char>[_EXTRA]_NN.png  +  <char>[_EXTRA]_sheet.png (sab ek saath)
set -uo pipefail
cd "$(dirname "$0")/.."
ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"
PKG="com.rekixo.squeezygame"
PROBE="/data/user/0/$PKG/files/probe.txt"
CHARS=("$@")
[ ${#CHARS[@]} -gt 0 ] || CHARS=(squeezy panda orangutan polarbear)
EXTRA="${EXTRA:-}"
SHOTS="${SHOTS:-25}"
OUT=build/test/play
mkdir -p "$OUT"
for c in "${CHARS[@]}"; do
  tag="$c${EXTRA:+_$EXTRA}"
  flags="autoplay,char=$c${EXTRA:+,$EXTRA}"
  "$ADB" shell am force-stop "$PKG"
  "$ADB" shell "echo $flags | run-as $PKG tee $PROBE" > /dev/null
  "$ADB" shell dumpsys power | grep -q "mWakefulness=Awake" || { echo "Screen band hai. Phone unlock karo."; exit 1; }
  "$ADB" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
  sleep 6
  for i in $(seq -w 1 "$SHOTS"); do
    # USB atak jaaye to screenshot hamesha ke liye latak jaata tha: 15 sec ki seema, phone gaya to ruko
    if ! timeout 15 "$ADB" exec-out screencap -p > "$OUT/${tag}_$i.png"; then
      rm -f "$OUT/${tag}_$i.png"
      "$ADB" get-state > /dev/null 2>&1 || { echo "Phone USB se hat gaya. Cable theek karke dobara chalao."; exit 1; }
    fi
  done
  python3 - "$OUT" "$tag" <<'PY'
import sys, glob
from PIL import Image
out, tag = sys.argv[1], sys.argv[2]
fs = sorted(glob.glob(f"{out}/{tag}_[0-9]*.png"))
w, h = 300, 400          # character ke aas-paas ka hissa (beech), bada karke
cols = 8
rows = (len(fs) + cols - 1) // cols
sheet = Image.new("RGB", (w * cols, h * rows), "white")
for i, f in enumerate(fs):
    im = Image.open(f).convert("RGB")
    W, H = im.size
    im = im.crop((int(W * 0.15), int(H * 0.25), int(W * 0.9), int(H * 0.8))).resize((w, h))
    sheet.paste(im, ((i % cols) * w, (i // cols) * h))
sheet.save(f"{out}/{tag}_sheet.png")
print(f"{out}/{tag}_sheet.png", len(fs))
PY
done
"$ADB" shell run-as "$PKG" rm -f "$PROBE"
"$ADB" shell am force-stop "$PKG"
