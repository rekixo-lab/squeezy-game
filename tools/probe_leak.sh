#!/usr/bin/env bash
# DEV: phone par memory leak dhoondhta hai (sirf DEBUG build, tools/install_debug.sh se).
# Har "mode" mein game ko ek feature band karke kholta hai, home screen par chhodta hai,
# aur 30 second mein Native Heap kitna badha wo naapta hai. Phone par koi tap nahi karta.
# Phone ki screen ON aur unlocked rehni chahiye.
#   bash tools/probe_leak.sh [modes...]      default: normal blank no_ads no_audio no_msaa
set -uo pipefail
cd "$(dirname "$0")/.."
ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"
PKG="com.rekixo.squeezygame"
PROBE="/data/user/0/$PKG/files/probe.txt"   # Godot ka user://probe.txt
MODES=("$@")
[ ${#MODES[@]} -gt 0 ] || MODES=(normal blank no_ads no_audio no_msaa)
WARM=15
SPAN=30

native_mb() {
  local p; p=$("$ADB" shell pidof "$PKG" | tr -d '\r')
  [ -n "$p" ] || { echo "-"; return; }
  "$ADB" shell dumpsys meminfo "$p" | awk '/Native Heap:/{printf "%.0f", $3/1024; exit}'
}

printf "%-10s %10s %10s %10s\n" mode start_MB end_MB MB_per_min
for m in "${MODES[@]}"; do
  "$ADB" shell am force-stop "$PKG"
  if [ "$m" = normal ]; then
    "$ADB" shell run-as "$PKG" rm -f "$PROBE"
  else
    "$ADB" shell "echo $m | run-as $PKG tee $PROBE" > /dev/null
  fi
  if ! "$ADB" shell dumpsys power | grep -q "mWakefulness=Awake"; then
    echo "Screen band hai. Phone unlock karo, phir dobara chalao."; exit 1
  fi
  "$ADB" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
  sleep "$WARM"
  "$ADB" logcat -d -s godot:I | grep "\[PROBE\]" | tail -1
  a=$(native_mb)
  sleep "$SPAN"
  b=$(native_mb)
  if [ "$a" = "-" ] || [ "$b" = "-" ]; then
    printf "%-10s %10s %10s %10s\n" "$m" "$a" "$b" "game band"
  else
    printf "%-10s %10s %10s %10s\n" "$m" "$a" "$b" "$(( (b - a) * 60 / SPAN ))"
  fi
done
"$ADB" shell run-as "$PKG" rm -f "$PROBE"
"$ADB" shell am force-stop "$PKG"
