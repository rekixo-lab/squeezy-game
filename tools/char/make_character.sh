#!/usr/bin/env bash
# Character .glb banata hai: har part ka mesh -> rig + vertex colours -> glTF.
#   tools/char/make_character.sh <module> <out.glb>
#   tools/char/make_character.sh character_strongman models/hero_strongman.glb
#   tools/char/make_character.sh character models/squeezy_man.glb      (Squeezy Man dobara)
#   CHAR_HI=1 tools/char/make_character.sh character_panda models/hero_panda.glb   (zyada smooth)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CH="${1:?module naam do, jaise character_strongman}"
OUT="$(realpath -m "${2:?output .glb path do}")"
PY="$ROOT/tools/char/.venv/bin/python"
WORK="$ROOT/tools/char/out/$CH${CHAR_HI:+_hi}"      # CHAR_HI=1 -> baareek (smooth) version
mkdir -p "$WORK/cache"
cd "$WORK"
export CHAR="$CH" PYTHONPATH="$ROOT/tools/char"
PARTS=$("$PY" -c "from charsel import C; import build; print(' '.join(getattr(C,'ORDER',None) or [a[0] for a in build.PART_ARGS]+['eyes']))")
for p in $PARTS; do
  "$PY" "$ROOT/tools/char/build.py" part "$p" &
done
wait
"$PY" "$ROOT/tools/char/assemble.py"
"$PY" "$ROOT/tools/char/gltf.py" "$OUT"
echo "ban gaya: $OUT"
