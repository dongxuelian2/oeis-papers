import Mathlib.Analysis.Matrix.PosDef
import Mathlib.Analysis.MeanInequalities
import Mathlib.LinearAlgebra.Vandermonde
import Energy

/-!
# The archimedean discriminant estimate

We use a diagonal scaling on both sides of the Vandermonde matrix.
The determinant bound is proved using the trace of the Gram matrix
and AM-GM on its nonnegative eigenvalues.
-/
noncomputable section
namespace Kashihara.Vandermonde
open Finset Matrix
open scoped ComplexOrder Matrix ComplexConjugate

variable {n : ℕ}

private theorem amgm (hn : 0 < (n : ℝ)) (z : Fin n → ℝ)
    (hz : ∀ i, 0 ≤ z i) (hs : (∑ i, z i) ≤ (n : ℝ) * n) :
    ∏ i, z i ≤ (n : ℝ)^n := by
  have he : (∑ _i : Fin n, (n : ℝ)⁻¹) = 1 := by simp [hn.ne']
  have h := Real.geom_mean_le_arith_mean_weighted univ (fun _ => (n : ℝ)⁻¹) z
    (fun _ _ => by positivity) he (fun i _ => hz i)
  have hb : ∏ i, z i ^ (n : ℝ)⁻¹ ≤ n := by
    refine h.trans ?_
    rw [← mul_sum, inv_mul_le_iff₀ hn]
    exact hs
  have hp : 0 ≤ ∏ i, z i ^ (n : ℝ)⁻¹ :=
    prod_nonneg fun i _ => Real.rpow_nonneg (hz i) _
  have hf := pow_le_pow_left₀ hp hb n
  rw [← prod_pow] at hf
  exact le_trans (le_of_eq (prod_congr rfl (fun i _ => by
    rw [← Real.rpow_mul_natCast (hz i), inv_mul_cancel₀ hn.ne', Real.rpow_one]))) hf

/-- Hadamard bound for matrices whose entries are in the closed unit disk. -/
theorem unit_disk (hn : 0 < (n : ℝ)) (A : Matrix (Fin n) (Fin n) ℂ)
    (ha : ∀ i j, ‖A i j‖ ≤ 1) : ‖A.det‖^2 ≤ (n : ℝ)^n := by
  have h := posSemidef_conjTranspose_mul_self A
  let z := h.isHermitian.eigenvalues
  have hd : ‖A.det‖^2 = ∏ i, z i := by
    apply Complex.ofReal_injective
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_eq_conj_mul_self, Complex.ofReal_prod]
    simpa only [det_mul, det_conjTranspose, Complex.star_def, RCLike.ofReal_eq_complex_ofReal] using!
      h.isHermitian.det_eq_prod_eigenvalues
  have ht : (∑ i, z i) = ∑ i, ∑ j, ‖A j i‖^2 := by
    apply Complex.ofReal_injective
    rw [Complex.ofReal_sum]
    change (∑ i, (h.isHermitian.eigenvalues i : ℂ)) = _
    have he := h.isHermitian.trace_eq_sum_eigenvalues
    simp only [RCLike.ofReal_eq_complex_ofReal] at he
    rw [← he]
    simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, conjTranspose_apply,
      Complex.ofReal_sum, ← Complex.normSq_eq_norm_sq, Complex.normSq_eq_conj_mul_self,
      Complex.star_def]
  rw [hd]
  apply amgm hn z h.eigenvalues_nonneg
  rw [ht]
  calc
    _ ≤ ∑ _i : Fin n, ∑ _j : Fin n, (1:ℝ) := by
      refine sum_le_sum fun i _ => sum_le_sum fun j _ => ?_
      simpa using pow_le_pow_left₀ (norm_nonneg _) (ha j i) 2
    _ = (n : ℝ)*n := by simp

def pref (x : Fin n → ℝ) (i : Fin n) := ∑ k ∈ Iio i, x k

theorem scale_bound (x : Fin n → ℝ) (hx : Monotone x) (i j : Fin n) :
    (j.val : ℝ) * x i - pref x j ≤ (i.val : ℝ) * x i - pref x i := by
  have e (r : Fin n) :
      (r.val : ℝ) * x i - pref x r =
        ∑ k : Fin n, if k < r then x i - x k else 0 := by
    rw [← sum_filter]
    have hr : univ.filter (fun k => k < r) = Iio r := by ext; simp
    rw [hr, sum_sub_distrib, sum_const, nsmul_eq_mul, Fin.card_Iio]
    rfl
  rw [e, e]
  refine sum_le_sum fun k _ => ?_
  split_ifs with h h' h'
  · exact le_rfl
  · exact sub_nonpos.mpr (hx (le_of_not_gt h'))
  · exact sub_nonneg.mpr (hx h'.le)
  · exact le_rfl

theorem pair_sum (x : Fin n → ℝ) (hx : Monotone x) :
    (∑ i : Fin n, ∑ j ∈ Iio i, |x i - x j|) =
    2 * (∑ i : Fin n, (i.val : ℝ) * x i) - ((n : ℝ)-1) * ∑ i, x i := by
  have h₁ (i : Fin n) :
      (∑ j ∈ Iio i, |x i - x j|) = (i.val : ℝ) * x i - pref x i := by
    have e : (∑ j ∈ Iio i, |x i - x j|) = ∑ j ∈ Iio i, (x i - x j) :=
      sum_congr rfl fun j hj => abs_of_nonneg (sub_nonneg.mpr (hx (mem_Iio.mp hj).le))
    rw [e, sum_sub_distrib, sum_const, nsmul_eq_mul, Fin.card_Iio]
    rfl
  have h₂ : (∑ i, pref x i) = ∑ i, ((n : ℝ)-1-i.val) * x i := by
    have he (i : Fin n) : pref x i = ∑ j, if j < i then x j else 0 := by
      rw [← sum_filter]
      have hi : univ.filter (fun j => j < i) = Iio i := by ext; simp
      rw [hi]; rfl
    simp_rw [he]
    rw [sum_comm]
    refine sum_congr rfl fun j _ => ?_
    rw [← sum_filter]
    have hj : univ.filter (fun i => j < i) = Ioi j := by ext; simp
    have hle : j.val ≤ n - 1 := by omega
    have hn : 1 ≤ n := by omega
    rw [hj, sum_const, nsmul_eq_mul, Fin.card_Ioi, Nat.cast_sub hle, Nat.cast_sub hn,
      Nat.cast_one]
  simp_rw [h₁]
  rw [sum_sub_distrib, h₂, mul_sum, mul_sum, ← sum_sub_distrib,
    ← sum_sub_distrib]
  refine sum_congr rfl fun i _ => ?_
  ring

def scaling (f : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℂ :=
  diagonal fun i => (Real.exp (f i) : ℂ)

theorem scale_det (f : Fin n → ℝ) :
    ‖(scaling f).det‖ = Real.exp (∑ i, f i) := by
  rw [scaling, det_diagonal, norm_prod, Real.exp_sum]
  exact prod_congr rfl fun i _ => by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]

/-- For roots ordered by increasing absolute value, rescale the rows
and columns to lie in the unit disk and use the preceding estimate. -/
theorem archimedean (hn : 0 < (n : ℝ)) (v : Fin n → ℂ)
    (hv : Function.Injective v) (hnz : ∀ i, v i ≠ 0)
    (x : Fin n → ℝ) (hx : Monotone x) (hxv : ∀ i, Real.log ‖v i‖ = x i) :
    2 * Real.log ‖(vandermonde v).det‖ - ((n : ℝ)-1) * (∑ i, x i) ≤
      (∑ i : Fin n, ∑ j ∈ Iio i, |x i - x j|) + n * Real.log n := by
  let r (i : Fin n) := pref x i - i.val * x i
  let s (j : Fin n) := -pref x j
  let A := scaling r * vandermonde v * scaling s
  have ha (i j : Fin n) : ‖A i j‖ ≤ 1 := by
    dsimp only [A,scaling]
    rw [mul_diagonal, diagonal_mul, vandermonde_apply, norm_mul, norm_mul, norm_pow]
    simp only [Complex.norm_real, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
    have h := norm_pos_iff.mpr (hnz i)
    rw [← Real.exp_log h, ← Real.exp_nat_mul, ← Real.exp_add, ← Real.exp_add,
        Real.exp_le_one_iff, hxv]
    dsimp only [r,s]
    linarith [scale_bound x hx i j]
  have hdet : 0 < ‖(vandermonde v).det‖ :=
    norm_pos_iff.mpr (det_vandermonde_ne_zero_iff.mpr hv)
  have e : ‖A.det‖ =
      Real.exp (∑ i, r i) * ‖(vandermonde v).det‖ * Real.exp (∑ j, s j) := by
    dsimp only [A]
    rw [det_mul, det_mul, norm_mul, norm_mul, scale_det, scale_det]
  have h := unit_disk hn A ha
  rw [e] at h
  have w := Real.log_le_log (by positivity) h
  rw [Real.log_pow, Real.log_pow, Real.log_mul (by positivity) (by positivity),
      Real.log_mul (by positivity) (by positivity), Real.log_exp, Real.log_exp] at w
  rw [pair_sum x hx]
  dsimp only [r,s] at w
  rw [sum_sub_distrib, sum_neg_distrib, Nat.cast_ofNat] at w
  linarith

end Kashihara.Vandermonde
#print axioms Kashihara.Vandermonde.archimedean

namespace Kashihara.Vandermonde
noncomputable section
open Finset Matrix
variable {n : ℕ}

def pairs (f : Fin n → Fin n → ℝ) : ℝ :=
  ∑ i : Fin n, ∑ j ∈ Iio i, f i j

def variation (x : Fin n → ℝ) : ℝ := pairs fun i j => |x i - x j|

def cost (x : Fin n → ℝ) : ℝ := ∑ i, |x i|

/-- The two arguments are log moduli and log moduli of differences. -/
def contact (x : Fin n → ℝ) (y : Fin n → Fin n → ℝ) : ℝ :=
  2 * pairs (fun i j => max 0 (x i) + max 0 (x j) - y i j)

def value (x : Fin n → ℝ) (y : Fin n → Fin n → ℝ) : ℝ :=
  2 * pairs y - ((n : ℝ) - 1) * (∑ i, x i)

theorem incidence (x : Fin n → ℝ) :
    pairs (fun i j => x i + x j) = ((n : ℝ) - 1) * (∑ i, x i) := by
  have e : (∑ i : Fin n, ∑ j ∈ Iio i, x j) = ∑ i, ∑ _j ∈ Ioi i, x i := by
    have h (i : Fin n) : (∑ j ∈ Iio i, x j) = ∑ j, if j < i then x j else 0 := by
      rw [← sum_filter]
      have hi : univ.filter (fun j => j < i) = Iio i := by ext; simp
      rw [hi]
    simp_rw [h]
    rw [sum_comm]
    refine sum_congr rfl fun j _ => ?_
    rw [← sum_filter]
    have hj : univ.filter (fun i => j < i) = Ioi j := by ext; simp
    rw [hj]
  unfold pairs
  simp_rw [sum_add_distrib]
  rw [e, ← sum_add_distrib, mul_sum]
  refine sum_congr rfl fun i _ => ?_
  have hle : i.val ≤ n-1 := by omega
  have hn : 1 ≤ n := by omega
  rw [sum_const, sum_const, nsmul_eq_mul, nsmul_eq_mul, Fin.card_Iio, Fin.card_Ioi,
      Nat.cast_sub hle, Nat.cast_sub hn, Nat.cast_one]
  ring

theorem finite_value (x : Fin n → ℝ) (y : Fin n → Fin n → ℝ) :
    value x y = ((n : ℝ) - 1) * cost x - contact x y := by
  have h : pairs (fun i j => max 0 (x i) + max 0 (x j) - y i j) =
      ((n : ℝ)-1) * (∑ i, max 0 (x i)) - pairs y := by
    rw [← incidence (fun i => max 0 (x i))]
    simp only [pairs, sum_sub_distrib]
  have e : (∑ i, |x i|) = 2 * (∑ i, max 0 (x i)) - ∑ i, x i := by
    rw [mul_sum, ← sum_sub_distrib]
    refine sum_congr rfl fun i _ => ?_
    rcases le_total 0 (x i) with hi|hi
    · rw [max_eq_right hi, abs_of_nonneg hi]; ring
    · rw [max_eq_left hi, abs_of_nonpos hi]; ring
  unfold value cost contact
  rw [h, e]
  ring

theorem nonarchimedean (x : Fin n → ℝ) (y : Fin n → Fin n → ℝ)
    (hy : ∀ i j, j < i → y i j ≤ max (x i) (x j)) :
    value x y ≤ variation x := by
  unfold value variation
  rw [← incidence]
  unfold pairs
  rw [mul_sum, ← sum_sub_distrib]
  refine sum_le_sum fun i _ => ?_
  rw [mul_sum, ← sum_sub_distrib]
  refine sum_le_sum fun j hj => ?_
  have h := hy i j (mem_Iio.mp hj)
  rcases le_total (x i) (x j) with hi|hi
  · rw [max_eq_right hi] at h
    linarith [neg_le_abs (x i - x j)]
  · rw [max_eq_left hi] at h
    linarith [le_abs_self (x i - x j)]

/-- The normalized squared Vandermonde is assumed to satisfy the
product formula. Nonarchimedean triangle inequalities are used at 2
and 5. At each other finite place the contact term is kept exactly. -/
theorem ramification {V : Type*} (special off : Finset V)
    (hn : 0 < (n : ℝ)) (v : Fin n → ℂ) (hv : Function.Injective v)
    (hnz : ∀ i, v i ≠ 0) (x : Fin n → ℝ) (hx : Monotone x)
    (hxv : ∀ i, Real.log ‖v i‖ = x i)
    (u : V → Fin n → ℝ) (t : V → Fin n → Fin n → ℝ)
    (hu : ∀ a ∈ special, ∀ i j, j < i → t a i j ≤ max (u a i) (u a j))
    (product_formula :
       2 * Real.log ‖(vandermonde v).det‖ - ((n : ℝ)-1) * (∑ i, x i) +
       (∑ a ∈ special, value (u a) (t a)) + (∑ a ∈ off, value (u a) (t a)) = 0) :
    ((∑ a ∈ off, cost (u a)) + (∑ a ∈ off, contact (u a) (t a))) / n ≤
      (∑ a ∈ off, cost (u a)) + (variation x + ∑ a ∈ special, variation (u a)) / n
        + Real.log n := by
  have hi := archimedean hn v hv hnz x hx hxv
  change _ ≤ variation x + _ at hi
  have hs : (∑ a ∈ special, value (u a) (t a)) ≤ ∑ a ∈ special, variation (u a) :=
    sum_le_sum fun a ha => nonarchimedean _ _ (hu a ha)
  have ho : (∑ a ∈ off, value (u a) (t a)) =
      ((n : ℝ)-1)*(∑ a ∈ off, cost (u a)) - ∑ a ∈ off, contact (u a) (t a) := by
    simp only [finite_value, sum_sub_distrib, mul_sum]
  rw [ho] at product_formula
  apply (div_le_iff₀ hn).mpr
  rw [add_mul, add_mul, div_mul_cancel₀ _ hn.ne']
  linarith

end
end Kashihara.Vandermonde
#print axioms Kashihara.Vandermonde.ramification
