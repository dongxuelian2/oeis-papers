import ArithCharge
import Kernel

/-!
# The combined charge for one embedding from each conjugate pair

The correction for the different and the prime-power contact are
written with their actual coefficients. The bound only needs an
upper endpoint H, the number of pieces and the maximum order.
-/
noncomputable section
namespace Kashihara.Kernel.Bands
open Finset Real Charge

variable {H : ℝ} (b : Bands H)

def R (p : ℕ) := ∑ i ∈ b.I, b.A i ^ p * b.len i

def Q := disc/2 * b.R 2 + b.R 1/2 * (psi 4200000000 + psi 421)

def charge := (b.C + b.D)/2 + b.Q

lemma order_mass (h : 0 ≤ H) (p : ℕ) : 0 ≤ b.R p ∧ b.R p ≤ 2^p * H := by
  constructor
  · exact sum_nonneg fun i hi =>
      mul_nonneg (pow_nonneg (b.orders i hi).1 p) (b.len_pos hi).le
  · apply le_trans _ (mul_le_mul_of_nonneg_left (b.total h) (pow_nonneg (by norm_num) p))
    rw [mul_sum]
    exact sum_le_sum fun i hi => mul_le_mul_of_nonneg_right
      (pow_le_pow_left₀ (b.orders i hi).1 (b.orders i hi).2 p) (b.len_pos hi).le

lemma finite (h : 0 ≤ H) : b.Q ≤ 102*H := by
  have h₁ := b.order_mass h 1
  have h₂ := b.order_mass h 2
  have t := mul_le_mul_of_nonneg_right disc_le h₂.1
  have t' := mul_le_mul_of_nonneg_left psi_row h₁.1
  unfold Q
  linarith [h₁.2,h₂.2]

theorem bound (h : 0 ≤ H) : b.charge ≤ 167*H := by
  unfold charge
  linarith [b.arch h,b.finite h]

end Kashihara.Kernel.Bands
#print axioms Kashihara.Kernel.Bands.bound
