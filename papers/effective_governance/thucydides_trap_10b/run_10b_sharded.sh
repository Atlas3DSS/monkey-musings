#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${1:-$(pwd)}"
THREADS="${OMP_NUM_THREADS:-64}"
mkdir -p "${WORKDIR}/shards"
cd "${WORKDIR}"

echo "=== Toolchain ==="
nproc
g++ --version | head -n 1

echo "=== Compiling sim_10b_thucydides.cpp (C++20 OpenMP, -ffp-contract=off) ==="
g++ -O3 -std=c++20 -fopenmp -march=native -ffp-contract=off -Wall -Wextra \
    -o "${WORKDIR}/sim_10b_thucydides" "${WORKDIR}/sim_10b_thucydides.cpp"

echo "=== Exact S_3 Permutation Invariance Check (A4 bit-exact, A0/A1 asymmetric) ==="
"${WORKDIR}/sim_10b_thucydides" --check-permutation

echo "=== 1-Thread vs ${THREADS}-Thread Bit-Invariance Gate (100K futures) ==="
OMP_NUM_THREADS=1 "${WORKDIR}/sim_10b_thucydides" "${WORKDIR}/inv_1t.json" 4000 60000 10 150 0 1
OMP_NUM_THREADS="${THREADS}" "${WORKDIR}/sim_10b_thucydides" "${WORKDIR}/inv_nt.json" 4000 60000 10 150 0 1
python3 -B "${WORKDIR}/merge_shards_10b.py" "${WORKDIR}/inv_1t_m.json" "${WORKDIR}/inv_1t.json"
python3 -B "${WORKDIR}/merge_shards_10b.py" "${WORKDIR}/inv_nt_m.json" "${WORKDIR}/inv_nt.json"
python3 -B -c "
import json
def clean(p):
    d = json.load(open(p))
    for k in ('shard_wall_seconds', 'total_wall_seconds_sum', 'shard_threads', 'num_shards'):
        d.pop(k, None)
    return d
assert clean('${WORKDIR}/inv_1t_m.json') == clean('${WORKDIR}/inv_nt_m.json'), '1t vs Nt MISMATCH'
print('BIT_INVARIANCE_1T_VS_NT_EXACT_PASS')
"
rm -f "${WORKDIR}/inv_1t.json" "${WORKDIR}/inv_nt.json" "${WORKDIR}/inv_1t_m.json" "${WORKDIR}/inv_nt_m.json"

echo "=== Launching 16 Deterministic Shards -> EXACT 10,000,000,000 FUTURES (400B traj-qtrs) ==="
export OMP_NUM_THREADS="${THREADS}"
export OMP_PROC_BIND=spread
export OMP_PLACES=cores

T_START=$(date +%s)
for S in $(seq 0 15); do
    TAG=$(printf "%02d" "${S}")
    OUT="${WORKDIR}/shards/shard_${TAG}.json"
    echo "--- Running shard ${TAG}/16 ---"
    "${WORKDIR}/sim_10b_thucydides" "${OUT}" 400000000 6000000000 1000000 15250000 "${S}" 16
done
T_END=$(date +%s)
echo "=== All 16 shards completed in $((T_END - T_START)) s ==="

python3 -B "${WORKDIR}/merge_shards_10b.py" \
    "${WORKDIR}/thucydides_10b_merged_report.json" \
    "${WORKDIR}"/shards/shard_*.json

python3 -B -c "
import json
d = json.load(open('${WORKDIR}/thucydides_10b_merged_report.json'))
assert d['grand_total_futures'] == 10_000_000_000, f'Expected 10B, got {d[\"grand_total_futures\"]}'
assert d['grand_total_trajectory_quarters'] == 400_000_000_000
print('EXACT_10B_RECONCILIATION_VERIFIED:', d['grand_total_futures'], 'futures /', d['grand_total_trajectory_quarters'], 'traj-qtrs')
"
