#!/usr/bin/env bash
set -euo pipefail

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARDS_DIR="${WORKDIR}/shards"
THREADS="${THREADS:-64}"
SCALE_DIV="${SCALE_DIV:-1}"
mkdir -p "${SHARDS_DIR}"

echo "[1/4] Compiling sim_10b_deep_time.cpp with -O3 -std=c++20 -fopenmp -march=native -ffp-contract=off..."
g++ -O3 -std=c++20 -fopenmp -march=native -ffp-contract=off -Wall -Wextra -Werror -Wunused \
    "${WORKDIR}/sim_10b_deep_time.cpp" -o "${WORKDIR}/sim_10b_deep_time"

echo "[2/4] Bit-invariance check (1t vs ${THREADS}t on --scale-div 3125)..."
"${WORKDIR}/sim_10b_deep_time" --shard 0 --scale-div 3125 --threads 1 --out "${WORKDIR}/bit_check_1t.json"
"${WORKDIR}/sim_10b_deep_time" --shard 0 --scale-div 3125 --threads "${THREADS}" --out "${WORKDIR}/bit_check_mt.json"
WORKDIR="${WORKDIR}" THREADS="${THREADS}" python3 - <<'PY'
import json, os
wd = os.environ["WORKDIR"]
mt = int(os.environ["THREADS"])
with open(os.path.join(wd, "bit_check_1t.json"), encoding="utf-8") as f1, \
     open(os.path.join(wd, "bit_check_mt.json"), encoding="utf-8") as fmt:
    d1 = json.load(f1)
    dmt = json.load(fmt)
assert d1["threads_used"] == 1
assert dmt["threads_used"] == mt
assert d1["shard_total_futures"] == 200_000
d1.pop("threads_used")
dmt.pop("threads_used")
assert d1 == dmt, "1t vs multi-thread bit-invariance mismatch!"
print(f"PASS: 1t vs {mt}t bit-identical across all counters and scaled sums.")
PY
rm -f "${WORKDIR}/bit_check_1t.json" "${WORKDIR}/bit_check_mt.json"

echo "[3/4] Running 16 deterministic shards on ${THREADS} threads..."
for s in $(seq 0 15); do
    padded=$(printf "%02d" "${s}")
    "${WORKDIR}/sim_10b_deep_time" \
        --shard "${s}" \
        --num-shards 16 \
        --scale-div "${SCALE_DIV}" \
        --threads "${THREADS}" \
        --out "${SHARDS_DIR}/shard_${padded}.json"
done

EXPECTED_TOTAL=$((10000000000 / SCALE_DIV))
echo "[4/4] Merging & verifying exact grand_total_futures == ${EXPECTED_TOTAL}..."
python3 "${WORKDIR}/merge_and_verify_10b.py" \
    --shards-glob "${SHARDS_DIR}/shard_*.json" \
    --expected-shards 16 \
    --expected-total "${EXPECTED_TOTAL}" \
    --out "${WORKDIR}/deep_time_10b_merged_report.json"

echo "ALL DONE."
