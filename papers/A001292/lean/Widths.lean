import Energy
import Mathlib.Tactic.IntervalCases

/-!
# Constants in the lattice argument and the infinite-width tail

These are the volume estimates after integration, the nine rational
comparisons, and the final contradiction at all widths from 29 onward.
Lattice defines the body and applies Minkowski's theorem. Tent
checks the coefficients from the three exceptional coordinates
and the integral of the cross-section polynomial.
-/
noncomputable section
namespace Kashihara.Widths

lemma volume {k q e₁ e₂ : ℝ} (hk : 0 < k) (hq : 0 < q)
    (h₁ : 0.987 * q ≤ e₁) (h₂ : 0.0783 * q^2 ≤ e₂) :
    6.16 * k * q < 2*k*(k+1)*e₂ + 4*k*e₁ + 8 := by
  have hleft := mul_le_mul_of_nonneg_left h₁ hk.le
  have hright := mul_le_mul_of_nonneg_left h₂ (by positivity : 0 ≤ k*(k+1))
  linarith [sq_nonneg (1 - 0.13825 * k * q),
    (show 0 < k^2*q^2 by positivity),(show 0 < k*q^2 by positivity)]

set_option maxRecDepth 4096 in
set_option maxHeartbeats 600000 in
theorem dimensions (r : ℕ) (hr : 20 ≤ r) (hr' : r ≤ 28) :
    (if r < 28 then (0.283:ℚ) else 1) <
      (6.16:ℚ)*(r-1)/((r+2)*(r+1)) * (0.248/2)^(r+2) * 10^r := by
  interval_cases r <;> norm_num

def Z (i : ℕ) : ℝ := ((9*(i:ℝ)-1)*10^i + 1)/9

theorem Z_step (i : ℕ) : 10*Z i ≤ Z (i+1) := by
  have h : 1 ≤ (10:ℝ)^i := one_le_pow₀ (by norm_num)
  unfold Z
  rw [pow_succ]
  push_cast
  linarith

lemma growth (d : ℕ) (hd : 37 ≤ d) :
    2700000 + 30*(d : ℝ)^2 < 0.004*Z (d-29) := by
  induction d,hd using Nat.le_induction with
  | base => norm_num [Z]
  | succ d hd ih =>
    rw [show d+1-29 = d-29+1 by omega]
    push_cast
    linarith [Z_step (d-29),sq_nonneg ((d:ℝ)-1), sq_nonneg (d:ℝ)]

theorem margin (d : ℕ) :
    2700000 + 30*(d : ℝ)^2 < 0.004*Z (max 8 (d-29)) := by
  by_cases h : 37 ≤ d
  · rw [max_eq_right (by omega : 8 ≤ d-29)]
    exact growth d h
  · rw [max_eq_left (by omega : d-29 ≤ 8)]
    have hu : (d:ℝ)^2 ≤ 37^2 := by
      have h₀ : (d:ℝ) ≤ 37 := by exact_mod_cast (by omega : d ≤ 37)
      exact pow_le_pow_left₀ (by positivity) h₀ _
    unfold Z
    linarith

theorem contradiction {d : ℕ} {b A Y R : ℝ}
    (hb : 0.2488 ≤ b) (ha : A ≤ 0.2483)
    (hy : 8 * Z (max 8 (d-29)) ≤ Y)
    (hc : R ≤ 2700000 + 30*(d:ℝ)^2) :
    ¬ b*Y ≤ A*Y + R := by
  have hz := margin d
  have h₀ : 0 ≤ Y := by linarith [sq_nonneg (d:ℝ)]
  linarith [mul_le_mul_of_nonneg_right (show 0.0005 ≤ b-A by linarith) h₀]

end Kashihara.Widths
#print axioms Kashihara.Widths.volume
#print axioms Kashihara.Widths.dimensions
#print axioms Kashihara.Widths.contradiction
