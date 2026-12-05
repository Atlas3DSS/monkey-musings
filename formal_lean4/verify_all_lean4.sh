#!/usr/bin/env bash
# Author: Atlas 3D | License: Apache-2.0
# Standalone clean-room verifier for all 16 Lean 4.36.0 formal suites in formal_lean4/.
#
# For every suite:
#   1. Copies source files (excluding any .lake cache) into a fresh temp directory.
#   2. Runs `lake build` and fails on any build error OR compiler warning.
#   3. Runs `leanchecker` over every imported library module.
#   4. Runs `lake env lean CheckAxioms.lean` and audits every reported theorem:
#      - Rejects `sorryAx` and any non-core axiom.
#      - Allows ONLY pure Lean 4 core axioms: propext, Classical.choice, Quot.sound (or none).
#   4. Reports exact per-suite and total verified theorem counts (leaves 0 .lake/ caches behind).
#
# Usage:
#   ./verify_all_lean4.sh                   # read-only verification (leaves repo untouched)
#   ./verify_all_lean4.sh --write-summary   # also refreshes VERIFICATION_SUMMARY.txt only
#   ./verify_all_lean4.sh --write-logs      # also refreshes <suite>/VERIFICATION.txt and VERIFICATION_SUMMARY.txt

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WRITE_LOGS=0
WRITE_SUMMARY=0
if [[ "${1:-}" == "--write-logs" ]]; then
  WRITE_LOGS=1
  WRITE_SUMMARY=1
elif [[ "${1:-}" == "--write-summary" ]]; then
  WRITE_SUMMARY=1
fi

if [[ -d "${HOME:-}/.elan/bin" ]]; then
  export PATH="${HOME}/.elan/bin:${PATH}"
fi

if ! command -v lake >/dev/null 2>&1 || ! command -v lean >/dev/null 2>&1; then
  echo "ERROR: 'lean' and 'lake' (via elan) must be on PATH." >&2
  exit 2
fi

SUITES=(
  verified_ledger_zk
  ledger_constitution
  sovereign_dc_econ_proof
  off_manifold_compact
  fractal_transition
  monkeysnarks_rollup
  verified_ledger_security
  omni_wallet_formal
  thucydides_trap
  human_ecology_floor
  deep_time_singleton_vs_fractal
  kinetic_proofreading_two_pole
  human_ai_three_zone
  negcut_crossover_tw1
  falsie_truthie_gradient_duality
  warlord_containment_mvg_mvd
)

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

SUMMARY_FILE="$TMP_ROOT/VERIFICATION_SUMMARY.txt"
TOTAL_THEOREMS=0
TOTAL_SUITES=0

{
  echo "# Lean 4.36.0 Formal Verification Summary"
  echo "Author: Atlas 3D | License: Apache-2.0"
  echo "Toolchain: leanprover/lean4:v4.36.0"
  echo ""
} > "$SUMMARY_FILE"

for suite in "${SUITES[@]}"; do
  src="$SCRIPT_DIR/$suite"
  if [[ ! -d "$src" ]]; then
    echo "ERROR: Missing suite directory: $suite" >&2
    exit 1
  fi
  work="$TMP_ROOT/$suite"
  mkdir -p "$work"
  # Copy clean sources only (zero .lake cache)
  (cd "$src" && tar --exclude='.lake' -cf - .) | (cd "$work" && tar -xf -)

  echo "=== Verifying suite: $suite ==="
  pushd "$work" >/dev/null
  LEAN_VER="$(lean --version)"
  if [[ "$LEAN_VER" != *"4.36.0"* ]]; then
    echo "ERROR: Expected Lean 4.36.0 in $suite, got: $LEAN_VER" >&2
    exit 1
  fi

  BUILD_LOG="$TMP_ROOT/${suite}_build.log"
  if ! lake build >"$BUILD_LOG" 2>&1; then
    cat "$BUILD_LOG" >&2
    echo "ERROR: lake build failed in $suite" >&2
    exit 1
  fi
  if grep -E '(^| )warning:' "$BUILD_LOG" >/dev/null; then
    cat "$BUILD_LOG" >&2
    echo "ERROR: compiler warnings detected in $suite" >&2
    exit 1
  fi

  CHECKER_LOG="$TMP_ROOT/${suite}_checker.log"
  : > "$CHECKER_LOG"
  while IFS= read -r mod; do
    [[ -z "$mod" ]] && continue
    if ! LEAN_PATH=".lake/build/lib/lean" leanchecker "$mod" >>"$CHECKER_LOG" 2>&1; then
      cat "$CHECKER_LOG" >&2
      echo "ERROR: leanchecker failed for $mod in $suite" >&2
      exit 1
    fi
    echo "leanchecker PASS: $mod" >>"$CHECKER_LOG"
  done < <(grep -E '^import[[:space:]]+' CheckAxioms.lean | awk '{print $2}')

  AXIOM_LOG="$TMP_ROOT/${suite}_axioms.log"
  if ! lake env lean CheckAxioms.lean >"$AXIOM_LOG" 2>&1; then
    cat "$AXIOM_LOG" >&2
    echo "ERROR: CheckAxioms.lean failed in $suite" >&2
    exit 1
  fi
  if grep -E '(^| )warning:|(^| )error:' "$AXIOM_LOG" >/dev/null; then
    cat "$AXIOM_LOG" >&2
    echo "ERROR: warnings/errors in CheckAxioms.lean for $suite" >&2
    exit 1
  fi

  # Strict axiom parser (handles single-line and multi-line #print axioms output)
  SUITE_COUNT="$(python3 - "$AXIOM_LOG" "$suite" <<'PY'
import re, sys

text = open(sys.argv[1], encoding="utf-8").read()
suite = sys.argv[2]
allowed = {"propext", "Classical.choice", "Quot.sound"}

entries = []
cur = ""
for raw in text.splitlines():
    line = raw.strip()
    if not line:
        continue
    if line.startswith("'"):
        if cur:
            entries.append(cur)
        cur = line
    else:
        cur = (cur + " " + line).strip()
if cur:
    entries.append(cur)

if not entries:
    raise SystemExit(f"ERROR: zero axiom entries printed for {suite}")

bad = []
for e in entries:
    m_none = re.match(r"^'([^']+)' does not depend on any axioms$", e)
    if m_none:
        continue
    m_ax = re.match(r"^'([^']+)' depends on axioms: \[([^\]]*)\]$", e)
    if not m_ax:
        bad.append(f"unparsed line: {e}")
        continue
    thm = m_ax.group(1)
    axs = [a.strip() for a in m_ax.group(2).split(",") if a.strip()]
    extra = [a for a in axs if a not in allowed]
    if extra:
        bad.append(f"{thm}: disallowed axioms {extra}")

if bad:
    for b in bad:
        print("AXIOM FAILURE:", b, file=sys.stderr)
    raise SystemExit(1)

print(len(entries))
PY
)"
  popd >/dev/null

  echo "  PASS: $suite ($SUITE_COUNT theorems, 0 warnings, 0 errors, 0 sorryAx, 0 custom axioms)"
  TOTAL_THEOREMS=$((TOTAL_THEOREMS + SUITE_COUNT))
  TOTAL_SUITES=$((TOTAL_SUITES + 1))

  {
    echo "- **$suite**: $SUITE_COUNT theorems — PASS (0 warnings, 0 errors, 0 sorryAx, 0 custom axioms)"
  } >> "$SUMMARY_FILE"

  if [[ "$WRITE_LOGS" -eq 1 ]]; then
    {
      echo "$LEAN_VER"
      grep -v '^info:' "$BUILD_LOG" || true
      cat "$CHECKER_LOG"
      echo "--- AXIOM AUDIT ($SUITE_COUNT theorems) ---"
      cat "$AXIOM_LOG"
    } > "$src/VERIFICATION.txt"
  fi
done

{
  echo ""
  echo "Total suites verified: $TOTAL_SUITES / ${#SUITES[@]}"
  echo "Total theorems audited: $TOTAL_THEOREMS (0 warnings, 0 errors, 0 sorryAx, 0 custom axioms)"
} >> "$SUMMARY_FILE"

echo ""
echo "ALL $TOTAL_SUITES LEAN 4.36.0 SUITES PASSED ($TOTAL_THEOREMS theorems, 0 warnings, 0 errors, 0 sorryAx, 0 custom axioms)."

if [[ "$WRITE_SUMMARY" -eq 1 ]]; then
  cp "$SUMMARY_FILE" "$SCRIPT_DIR/VERIFICATION_SUMMARY.txt"
  echo "Updated VERIFICATION_SUMMARY.txt."
fi
