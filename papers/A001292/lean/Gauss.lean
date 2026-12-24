import Radius
import Mathlib.RingTheory.Polynomial.GaussNorm

noncomputable section
namespace Kashihara.Polygon
open Polynomial Finset Real Newton

/-!
# Supporting-line estimates for the finite places

All calculations are made in the splitting field of the polynomial.
At radius one the same identity determines the sum of the absolute
values of the logarithms, with the maximum coefficient norm retained
to record the content.
-/

variable {F : Type*} [Field F] (v : AbsoluteValue F ℝ)
variable (na : IsNonarchimedean v) {R : ℝ}

include na

lemma gauss_linear (z : F) (hR : 0 < R) :
    (X - C z).gaussNorm v R = max R (v z) := by
  have n := isNonarchimedean_gaussNorm v na hR.le
  have hx : (X:F[X]).gaussNorm v R = R := by
    simpa only [← C_mul_X_pow_eq_monomial,map_one,pow_one, one_mul] using
      gaussNorm_monomial v R 1 (1:F)
  apply le_antisymm
  · rw [sub_eq_add_neg,← map_neg]
    simpa only [hx,gaussNorm_C,v.map_neg] using n X (C (-z))
  · apply max_le
    · have h := le_gaussNorm v (X - C z) hR.le 1
      rw [coeff_sub,coeff_X,coeff_C] at h
      simpa using h
    · have h := le_gaussNorm v (X - C z) hR.le 0
      rw [coeff_sub,coeff_X,coeff_C] at h
      simpa using h

theorem gauss_radius (a : F) (r : ℕ → F) (n : ℕ) (hR : 0 < R) :
    (C a * ∏ i ∈ range n, (X - C (r i))).gaussNorm v R =
      v a * ∏ i ∈ range n, max R (v (r i)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [prod_range_succ,← mul_assoc,gaussNorm_mul na hR,ih,
      prod_range_succ,mul_assoc,gauss_linear v na _ hR]

variable {ι : Type*} [Fintype ι] [Nonempty ι] {n : ℕ}

theorem finite_bound {j : ι → ℕ} {y : ι → ℝ} {x : ℕ → ℝ} {w : ℝ}
    (a : F) (r : ℕ → F) (z : ι → F)
    (fac : (∑ i, monomial (j i) (z i)) =
      C a * ∏ i ∈ range n, (X - C (r i)))
    (ha : v a = exp w) (hr : ∀ i < n, v (r i) = exp (x i))
    (hz : ∀ i, v (z i) ≤ exp (y i)) :
    Below j y n (profile x w n) := by
  apply below_of_radius
  intro u
  obtain ⟨i,_,h⟩ :=
    (isNonarchimedean_gaussNorm v na (exp_pos u).le).finset_image_add_of_nonempty
      (fun i => monomial (j i) (z i)) univ_nonempty
  rw [fac,gauss_radius v na a r n (exp_pos u),ha,gaussNorm_monomial] at h
  have prod_eq : (∏ i ∈ range n, max (exp u) (v (r i))) =
      ∏ i ∈ range n, max (exp u) (exp (x i)) :=
    prod_congr rfl (fun i hi => by rw [hr i (mem_range.mp hi)])
  rw [prod_eq] at h
  exact ⟨i,h.trans (mul_le_mul_of_nonneg_right (hz i) (by positivity))⟩

theorem gauss_total (a : F) (r : ℕ → F)
    (ha : a ≠ 0) (hr : ∀ i < n, r i ≠ 0) :
    let p := C a * ∏ i ∈ range n, (X - C (r i))
    (∑ i ∈ range n, |log (v (r i))|) =
      2 * log (p.gaussNorm v 1) - log (v a) - log (v (p.coeff 0)) := by
  dsimp only
  have ha₀ : 0 < v a := v.pos ha
  have hv (i) (hi : i ∈ range n) : 0 < v (r i) :=
    v.pos (hr i (mem_range.mp hi))
  have hp (i) (_ : i ∈ range n) : 0 < max 1 (v (r i)) :=
    lt_of_lt_of_le zero_lt_one (le_max_left _ _)
  have h₀ : (C a * ∏ i ∈ range n, (X - C (r i))).coeff 0 =
      a * ∏ i ∈ range n, -r i := by
    simp [coeff_zero_eq_eval_zero,eval_prod]
  rw [h₀,gauss_radius v na _ _ _ one_pos,map_mul,map_prod]
  simp only [v.map_neg]
  rw [log_mul ha₀.ne' (prod_pos hp).ne', log_mul ha₀.ne' (prod_pos hv).ne',
      log_prod (fun i hi => (hp i hi).ne'),log_prod (fun i hi => (hv i hi).ne')]
  have e (i) (hi : i ∈ range n) : |log (v (r i))| =
      2 * log (max 1 (v (r i))) - log (v (r i)) := by
    rcases le_total 1 (v (r i)) with h|h
    · rw [abs_of_nonneg (log_nonneg h),max_eq_right h]
      ring
    · rw [abs_of_nonpos (log_nonpos (hv i hi).le h), max_eq_left h, log_one]
      ring
  rw [sum_congr rfl e, sum_sub_distrib,← mul_sum]
  ring

end Kashihara.Polygon
#print axioms Kashihara.Polygon.finite_bound
#print axioms Kashihara.Polygon.gauss_total
