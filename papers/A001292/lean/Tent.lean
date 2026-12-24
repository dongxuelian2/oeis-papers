import Widths
import Profile
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic.LinearCombination

noncomputable section
namespace Kashihara.Widths

open Set MeasureTheory intervalIntegral

/-!
# The cross-section calculation in the lattice argument

For k = m+1 the differential of the (k+1) w^k law for the span
has density k (k+1) w^m. The count of the three kinds of exterior
simplex in the other coordinates gives the factor 'sectionPoly'.
-/

def sectionPoly (a e₁ e₂ w : ℝ) : ℝ :=
  2 * (a-w) * w^2 * e₂ + 2 * (a-w)^2 * w * e₁ + (4/3) * (a-w)^3

def primitive (m : ℕ) (x : ℝ) : ℝ := x^(m+1)/((m:ℝ)+1)

lemma primitive_deriv (m : ℕ) (x : ℝ) :
    HasDerivAt (primitive m) (x^m) x := by
  unfold primitive
  apply ((hasDerivAt_pow (m+1) x).div_const ((m:ℝ)+1)).congr_deriv
  rw [Nat.add_sub_cancel, Nat.cast_succ]
  field_simp

def integralPoly (m : ℕ) (a e₁ e₂ w : ℝ) : ℝ :=
  (-2*e₂ + 2*e₁ - 4/3) * primitive (m+3) w +
  (2*a*e₂ - 4*a*e₁ + 4*a) * primitive (m+2) w +
  (2*a^2*e₁ - 4*a^2) * primitive (m+1) w +
  (4/3 * a^3) * primitive m w

lemma cross_deriv (m : ℕ) (a e₁ e₂ w : ℝ) :
    HasDerivAt (integralPoly m a e₁ e₂) (w^m * sectionPoly a e₁ e₂ w) w := by
  have h₃ := (primitive_deriv (m+3) w).const_mul (-2*e₂ + 2*e₁ - 4/3)
  have h₂ := (primitive_deriv (m+2) w).const_mul (2*a*e₂ - 4*a*e₁ + 4*a)
  have h₁ := (primitive_deriv (m+1) w).const_mul (2*a^2*e₁ - 4*a^2)
  have h₀ := (primitive_deriv m w).const_mul (4/3 * a^3)
  apply (((h₃.add h₂).add h₁).add h₀).congr_deriv
  simp only [sectionPoly, pow_add]
  ring

set_option maxHeartbeats 1000000 in
theorem cross_section (m : ℕ) (a e₁ e₂ : ℝ) :
    (∫ w in (0:ℝ)..a, (((m : ℝ)+1)*(m+2)) * (w^m * sectionPoly a e₁ e₂ w)) =
      a^(m+4) / (((m:ℝ)+4)*(m+3)) *
        (2*(m+1)*(m+2)*e₂ + 4*(m+1)*e₁ + 8) := by
  have hc : Continuous (fun w => w^m * sectionPoly a e₁ e₂ w) := by
    unfold sectionPoly
    fun_prop
  rw [intervalIntegral.integral_const_mul, integral_eq_sub_of_hasDerivAt
    (fun w _ => cross_deriv m a e₁ e₂ w) (hc.intervalIntegrable 0 a)]
  have hz : integralPoly m a e₁ e₂ 0 = 0 := by
    simp [integralPoly, primitive]
  rw [hz, sub_zero]
  unfold integralPoly primitive
  push_cast
  simp only [pow_add]
  field_simp
  ring

/-- Value of the tent at the fractional part of x-u, when the peak
plateau is [x-v,x], v = q₃ < u. -/
def tent (x v u : ℝ) : ℝ :=
  if x < u then (u-x)/(1-x) else (x-u)/(x-v)

lemma tent_bounds {x v u : ℝ} (hv : v ≤ x) (hx : x < 1) (hu : v < u) :
    0 ≤ tent x v u ∧ u-x ≤ (1-x)*tent x v u ∧ x-u ≤ (x-v)*tent x v u := by
  have h : 0 < 1-x := by linarith
  have h' : 0 ≤ x-v := by linarith
  unfold tent
  split_ifs with e
  · have hf : 0 ≤ (u-x)/(1-x) := div_nonneg (by linarith) h.le
    rw [mul_div_cancel₀ _ h.ne']
    exact ⟨hf,le_rfl,le_trans (by linarith) (mul_nonneg h' hf)⟩
  · have he : 0 < x-v := by linarith
    have hf : 0 ≤ (x-u)/(x-v) := div_nonneg (by linarith) he.le
    rw [mul_div_cancel₀ _ he.ne']
    exact ⟨hf,le_trans (by linarith) (mul_nonneg h.le hf),le_rfl⟩

lemma two_tents {x v u z : ℝ} (h₀ : 0 ≤ v) (hv : v ≤ x)
    (hx : x < 1) (hu : v < u) (hz : v < z) :
    u-z ≤ max (tent x v u) (tent x v z) := by
  obtain ⟨hu₀,hu₁,_⟩ := tent_bounds hv hx hu
  obtain ⟨_,_,hz₂⟩ := tent_bounds hv hx hz
  have a := le_max_left (tent x v u) (tent x v z)
  have b := le_max_right (tent x v u) (tent x v z)
  linarith [mul_le_mul_of_nonneg_left a (show 0 ≤ 1-x by linarith),
    mul_le_mul_of_nonneg_left b (sub_nonneg.mpr hv), mul_nonneg h₀ (hu₀.trans a)]

lemma sym_bounds {q a b c : ℝ}
    (hq : 0 < q) (ha : 0.9*q ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (h : 0.087*q ≤ max b c) :
    0.987*q ≤ a+b+c ∧ 0.0783*q^2 ≤ a*b + a*c + b*c := by
  have e : 0.087*q ≤ b+c :=
    h.trans (max_le (le_add_of_nonneg_right hc) (le_add_of_nonneg_left hb))
  exact ⟨by linarith, by
    linarith [mul_nonneg hb hc,
      mul_le_mul ha e (by positivity) (by linarith : 0 ≤ a)]⟩

theorem tent_estimate {q t u v x : ℝ}
    (hq : 0 < q) (hq' : q ≤ 1) (ht : t ≤ q/10) (hu : u ≤ t/10)
    (hgap : 0.087*q ≤ t-u) (hv : v < u) (h₀ : 0 ≤ v)
    (hvx : v ≤ x) (hx : x < 1) :
    0.987*q ≤ tent x v q + tent x v t + tent x v u ∧
    0.0783*q^2 ≤ tent x v q * tent x v t + tent x v q * tent x v u +
        tent x v t * tent x v u := by
  have hvq : v < q := by linarith
  have hvt : v < t := by linarith
  obtain ⟨hq₀,hq₁,_⟩ := tent_bounds hvx hx hvq
  obtain ⟨ht₀,_,_⟩ := tent_bounds hvx hx hvt
  obtain ⟨hu₀,_,hu₂⟩ := tent_bounds hvx hx hv
  rcases le_total x t with h|h
  · exact sym_bounds hq (by linarith [mul_nonneg (h₀.trans hvx) hq₀])
      ht₀ hu₀ (hgap.trans (two_tents h₀ hvx hx hvt hv))
  · have low : 0.9*q ≤ tent x v u := by
      have e : 0 < x := by linarith
      apply le_of_mul_le_mul_left _ e
      linarith [mul_nonneg h₀ hu₀, mul_le_mul_of_nonneg_left hq' e.le]
    have ht' : 0.087*q ≤ max (tent x v q) (tent x v t) :=
      le_trans (by linarith : 0.087*q ≤ q-t) (two_tents h₀ hvx hx hvq hvt)
    obtain ⟨a,b⟩ := sym_bounds hq low hq₀ ht₀ ht'
    exact ⟨by linarith,by linarith⟩

end Kashihara.Widths
#print axioms Kashihara.Widths.tent_estimate
#print axioms Kashihara.Widths.cross_section
