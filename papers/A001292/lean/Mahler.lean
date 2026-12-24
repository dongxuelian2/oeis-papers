import Radius
import Mathlib.Analysis.Polynomial.MahlerMeasure

noncomputable section
namespace Kashihara.Polygon
open Polynomial Finset Real Newton

/-!
# The archimedean supporting line bound

Use Mathlib's Mahler measure on the polynomial obtained by replacing
X with exp(u) X. One inequality is imposed for each original summand
of the sparse polynomial. Several may have the same degree.
-/

variable {ι : Type*} [Fintype ι] {n : ℕ}

theorem mahler_sum (j : ι → ℕ) (z : ι → ℂ) :
    (∑ i, monomial (j i) (z i)).mahlerMeasure ≤ ∑ i, ‖z i‖ := by
  let p := ∑ i, monomial (j i) (z i)
  apply (mahlerMeasure_le_sum_norm_coeff p).trans
  rw [Polynomial.sum_def]
  have h (k) (_ : k ∈ p.support) : ‖p.coeff k‖ ≤
      ∑ i, ‖(monomial (j i) (z i)).coeff k‖ := by
    unfold p
    rw [Polynomial.finsetSum_coeff]
    exact norm_sum_le _ _
  apply (sum_le_sum h).trans
  rw [sum_comm]
  refine sum_le_sum fun i _ => ?_
  simp only [coeff_monomial, apply_ite norm, norm_zero, sum_ite_eq]
  split <;> simp

theorem mahler_radius (r : ℕ → ℂ) (a b : ℂ) (hb : b ≠ 0) (n : ℕ) :
    ((C a) * ∏ i ∈ range n, (C b * X - C (r i))).mahlerMeasure =
      ‖a‖ * ∏ i ∈ range n, max ‖b‖ ‖r i‖ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [prod_range_succ,← mul_assoc,mahlerMeasure_mul,ih,
      prod_range_succ,mul_assoc]
    rw [sub_eq_add_neg,← map_neg,mahlerMeasure_C_mul_X_add_C hb,norm_neg]

variable [Nonempty ι]

theorem arch_bound {j : ι → ℕ} {y : ι → ℝ} {x : ℕ → ℝ} {w : ℝ}
    (a : ℂ) (r : ℕ → ℂ) (z : ι → ℂ)
    (fac : (∑ i, monomial (j i) (z i)) =
      C a * ∏ i ∈ range n, (X - C (r i)))
    (ha : ‖a‖ = exp w) (hr : ∀ i < n, ‖r i‖ = exp (x i))
    (hz : ∀ i, (Fintype.card ι : ℝ) * ‖z i‖ ≤ exp (y i)) :
    Below j y n (profile x w n) := by
  apply below_of_radius
  intro u
  let b := (exp u : ℂ)
  have hb : ‖b‖ = exp u := by simp [b]
  have bn : b ≠ 0 := norm_ne_zero_iff.mp (hb.trans_ne (exp_pos _).ne')
  have left := congrArg (compRingHom (C b * X)) fac
  rw [map_sum,map_mul,map_prod] at left
  simp only [map_sub,coe_compRingHom_apply,monomial_comp,C_comp,X_comp,mul_pow,
    ← map_pow,← mul_assoc,← map_mul] at left
  simp only [C_mul_X_pow_eq_monomial] at left
  have e := mahler_sum j (fun i => z i * b^(j i))
  rw [left,mahler_radius r a b bn n,ha,hb] at e
  have prod_eq : (∏ i ∈ range n, max (exp u) ‖r i‖) =
      ∏ i ∈ range n, max (exp u) (exp (x i)) :=
    prod_congr rfl (fun i hi => by rw [hr i (mem_range.mp hi)])
  rw [prod_eq] at e
  obtain ⟨i,_,hmax⟩ := univ.exists_max_image
    (fun i => ‖z i * b^(j i)‖) univ_nonempty
  refine ⟨i,e.trans ((sum_le_sum hmax).trans ?_)⟩
  rw [sum_const,card_univ,nsmul_eq_mul,norm_mul,norm_pow,hb,← mul_assoc]
  exact mul_le_mul_of_nonneg_right (hz i) (by positivity)

end Kashihara.Polygon
#print axioms Kashihara.Polygon.arch_bound
