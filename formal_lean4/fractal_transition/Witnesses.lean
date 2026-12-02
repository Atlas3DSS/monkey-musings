import FractalTransition

/-!
# Machine-Checked Concrete Witnesses Linking the 840M-Future C++20 Run to Lean 4.36.0

Every concrete parameter tuple below comes directly from
`results/fractal_100m_falsification_20261130/fractal_100m_falsification_report.json`
(840,000,000 futures, seed 20261130, 1-vs-48 thread bit-invariant).
-/

namespace FractalWitnesses

open FractalTransition

/-- Witness 1 (Claim 1 Falsification, C++20 Pass-2 `traj_id = 10`):
    `coordFail = 7247` (`0.7247`), `L = 1500` (`0.15`), `conc = 4800`, `tailPass = 0`.
    Proves `effPoly <= 4500` and strict single-step autonomy decay via `falsify_polycentric_under_coord_failure`. -/
theorem witness_traj10_coord_fail_decays :
    polyAutStep 6200 (effPoly 1500 7247) 4800 7247 0 < 6200 := by
  exact falsify_polycentric_under_coord_failure 6200 1500 4800 7247 0
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

/-- Witness 2 (Claim 1 Compute-Only Falsification, C++20 Pass-1 `S2a`):
    `eqDiv = 0`, `eff = 8725`, `disp = 2000`, `gridStrain = 4000`, `rate = 1800`, `tailPass = 0`.
    Drag = `360 + 560 + 144 = 1064 > 400`, proving strict household solvency decay via
    `falsify_compute_only_solvency_decay`. -/
theorem witness_s2a_compute_only_decays :
    polyHhStep 4500 8725 0 2000 4000 1800 0 < 4500 := by
  exact falsify_compute_only_solvency_decay 4500 8725 2000 4000 1800 0
    (by decide) (by decide) (by decide) (by decide)

/-- Witness 3 (Claim 1 Clean-Poly Correlated Shock Falsification, C++20 Pass-2 `traj_id = 347` mechanism):
    Even with ideal `eff = 10000`, `conc = 2283`, `coordFail = 500`, a globally correlated shock
    transmitting `tailPass = 7000` strictly degrades polycentric autonomy. -/
theorem witness_correlated_mega_shock_decays :
    polyAutStep 6631 10000 2283 500 7000 < 6631 := by
  exact falsify_clean_poly_under_correlated_shock 6631 10000 2283 500 7000
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

/-- Witness 4 (Claim 2 Falsification, C++20 Pass-2 `traj_id = 44756734`):
    `lockinRate = 100` (`0.0100/qtr`), `coordFail = 21` (`0.0021`), Month-21 adoption (`k = 7` quarters).
    Even after 7 pre-adoption quarters at peak grid load `gwFrac = 10000`, lock-in stays `<= 2480`
    (`0.248`) and effective polycentric capacity stays `>= 7870` (`0.787`) — pure kernel reduction! -/
theorem witness_traj44756734_slow_lockin_m21 :
    lockinAfterK 1500 100 10000 0 7 ≤ 2480 ∧
    7870 ≤ effPoly (lockinAfterK 1500 100 10000 0 7) 21 := by
  decide

/-- Witness 5 (Positive Safe Basin, C++20 Pass-1 `S2b` Full Fractal Equity):
    Starting from `(aut=6200, hh=4500)` with `eff=8000`, `conc=2300`, `coordFail=500`,
    `eqDiv=1800`, `disp=2500`, `gridStrain=3500`, `rate=1800`, `tailPass=500`,
    BOTH `aut >= 5000` and `hh >= 4000` hold inductively for ALL `n : Nat` (including `n = 1000` quarters). -/
theorem witness_s2b_safe_basin_all_n :
    ∀ n : Nat,
      5000 ≤ (stepFullFractalN n ⟨6200, 4500⟩ 8000 2300 500 1800 2500 3500 1800 500).aut ∧
      4000 ≤ (stepFullFractalN n ⟨6200, 4500⟩ 8000 2300 500 1800 2500 3500 1800 500).hh := by
  exact full_fractal_safe_invariant_basin ⟨6200, 4500⟩ 8000 2300 500 1800 2500 3500 1800 500
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

end FractalWitnesses
