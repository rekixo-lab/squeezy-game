#!/usr/bin/env bash
# DEV: phone par character ka jeet wala pose (munh khula, saamne se) screenshot karta hai, har character
# aur har variant ke liye (sirf DEBUG build). Phone par koi tap nahi; screen ON aur unlocked rehni chahiye.
#   bash tools/probe_pose.sh [chars...]     default: squeezy panda orangutan polarbear
# Variants: normal, no_lod (LOD band), no_mouth (munh shape band), no_face (chehre ke shapes band)
#   VARIANTS="normal no_face" EXTRA=fat=1 bash tools/probe_pose.sh squeezy
# Screenshots: build/test/pose_<char>_<variant>.png
set -uo pipefail
cd "$(dirname "$0")/.."
ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"
PKG="com.rekixo.squeezygame"
PROBE="/data/user/0/$PKG/files/probe.txt"
CHARS=("$@")
[ ${#CHARS[@]} -gt 0 ] || CHARS=(squeezy panda orangutan polarbear)
VARIANTS=(${VARIANTS:-normal no_lod no_mouth})
EXTRA="${EXTRA:-}"            # jaise EXTRA=fat=1 (har variant mein jodta hai)
mkdir -p build/test
for c in "${CHARS[@]}"; do
  for v in "${VARIANTS[@]}"; do
    flags="pose,char=$c"
    [ -n "$EXTRA" ] && flags="$flags,$EXTRA"
    [ "$v" = normal ] || flags="$flags,$v"
    "$ADB" shell am force-stop "$PKG"
    "$ADB" shell "echo $flags | run-as $PKG tee $PROBE" > /dev/null
    if ! "$ADB" shell dumpsys power | grep -q "mWakefulness=Awake"; then
      echo "Screen band hai. Phone unlock karo, phir dobara chalao."; exit 1
    fi
    "$ADB" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
    sleep 9
    "$ADB" exec-out screencap -p > "build/test/pose_${c}_${v}${EXTRA:+_$EXTRA}.png"
    echo "pose_${c}_${v}${EXTRA:+_$EXTRA}.png"
  done
done
"$ADB" shell run-as "$PKG" rm -f "$PROBE"
"$ADB" shell am force-stop "$PKG"
