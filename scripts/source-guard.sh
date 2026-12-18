#!/usr/bin/env bash
# Source guard: checks for forbidden constructs, axioms, metaprogramming imports, and file size.
# Usage: bash scripts/source-guard.sh [target directory ...] (default: AppliedAnalysis)
set -euo pipefail

if [ "$#" -eq 0 ]; then
  set -- AppliedAnalysis
fi

FAIL=0
BAD='\b(sorry|admit|native_decide|decide\s*!|unsafe|extern)\b|set_option'

for TARGET_DIR in "$@"; do
  if [ ! -d "$TARGET_DIR" ]; then
    echo "❌ directory $TARGET_DIR does not exist (typo, or the module tree was moved/renamed)"
    FAIL=1
    continue
  fi

  echo "== $TARGET_DIR: forbidden constructs =="
  if grep -RInE "$BAD" "$TARGET_DIR" --include='*.lean'; then
    echo "❌ detected forbidden constructs (sorry/admit/native_decide/unsafe/extern/set_option)"
    FAIL=1
  else
    echo "✅ no forbidden constructs"
  fi

  echo "== $TARGET_DIR: axioms and new constants =="
  if grep -RInE '^[[:space:]]*(axiom|constant|opaque)[[:space:]]' "$TARGET_DIR" --include='*.lean'; then
    echo "❌ new axiom/constant/opaque is not allowed"
    FAIL=1
  else
    echo "✅ no new axioms or undefined constants"
  fi

  echo "== $TARGET_DIR: metaprogramming import boundary =="
  if grep -RInE '^[[:space:]]*(meta[[:space:]]+)?import[[:space:]]+(Lean|Lake)\b' \
       "$TARGET_DIR" --include='*.lean'; then
    echo "❌ importing Lean/Lake implementation modules is forbidden (math and metaprogramming must stay separate)"
    FAIL=1
  else
    echo "✅ import boundary is clean"
  fi

  echo "== $TARGET_DIR: file size =="
  SIZE_OK=1
  while IFS= read -r f; do
    n=$(wc -l < "$f")
    if [ "$n" -gt 1000 ]; then
      echo "❌ $f has $n lines (limit 1000)"
      SIZE_OK=0
      FAIL=1
    fi
  done < <(find "$TARGET_DIR" -name '*.lean' -type f)
  if [ "$SIZE_OK" -eq 1 ]; then
    echo "✅ per-file line counts OK"
  fi
done

if [ "$FAIL" -ne 0 ]; then
  echo "❌ source guard failed"
  exit 1
fi
echo "✅ source guard passed"
