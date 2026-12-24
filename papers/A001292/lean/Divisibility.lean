import Pade
import Mathlib.Algebra.Polynomial.Div
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Tactic.FieldSimp

/-!
# Padé contact as divisibility in the rational polynomial ring

The binomial basis implements the change of variables in the polynomial ring.
-/
namespace Kashihara
open Finset Polynomial
noncomputable section

lemma binom_next (r : ℚ) (j : ℕ) :
    (j+1 : ℚ) * binom r (j+1) = binom r j * (r-j) := by
  have h := Ring.choose_smul_choose r (Nat.le_succ j)
  rw [Nat.choose_succ_self_right, nsmul_eq_mul, Nat.cast_succ,
    show j.succ - j = 1 by omega, Ring.choose_one_right] at h
  exact h

private def trial (n : ℚ) (j h : ℕ) (z : ℚ) :=
  binom (n*z) j * binom z h

private lemma trial_succ (n : ℚ) (j h : ℕ) (z : ℚ) :
    (j+1 : ℚ) * trial n (j+1) h z =
      n * (h+1) * trial n j (h+1) z + (n*h-j) * trial n j h z := by
  unfold trial
  rw [← mul_assoc, binom_next]
  have h₁ := binom_next z h
  linarith only [congrArg (fun u ↦ n * binom (n*z) j * u) h₁]

/-- Transfer equality of binomial moments through dilation by n. -/
private theorem dilate (x n : ℚ) (l j h : ℕ) (hj : j+h ≤ 2*l) :
    ∑ i ∈ range (l+1), markCoeff x l i * trial n j h (x+i) =
    ∑ i ∈ range (l+1), markCoeff x l i * trial n j h (l-(i:ℚ)) := by
  induction j generalizing h with
  | zero =>
    have he := pade_contact x l h (by omega)
    simp only [trial,binom,Ring.choose_zero_right,one_mul]
    refine he.trans ?_
    apply sum_congr rfl
    intro i hi
    have hle : i ≤ l := by simpa using hi
    rw [← Nat.cast_sub hle,Ring.choose_natCast]
  | succ j ih =>
    have step (f : ℕ → ℚ) :
        (j+1 : ℚ) * (∑ i ∈ range (l+1), markCoeff x l i * trial n (j+1) h (f i)) =
        n * (h+1) * (∑ i ∈ range (l+1), markCoeff x l i * trial n j (h+1) (f i)) +
        (n*h-j) * (∑ i ∈ range (l+1), markCoeff x l i * trial n j h (f i)) := by
      rw [mul_sum, mul_sum, mul_sum, ← sum_add_distrib]
      apply sum_congr rfl
      intro i _
      rw [mul_left_comm,trial_succ]
      ring
    apply mul_left_cancel₀ (by positivity : (j+1 : ℚ) ≠ 0)
    rw [step (fun i ↦ x+i),step (fun i ↦ (l:ℚ)-i)]
    rw [ih (h+1) (by omega),ih h (by omega)]

/-- The two polynomials are X^k P_l(X^n) and Q_l(X^n), respectively. -/
def numerator (n k l : ℕ) : ℚ[X] :=
  ∑ i ∈ range (l+1), C (markCoeff (k/n) l i) * X^(k+n*i)

def denominator (n k l : ℕ) : ℚ[X] :=
  ∑ i ∈ range (l+1), C (markCoeff (k/n) l i) * X^(n*(l-i))

theorem pade_divisibility (n k l : ℕ) (hn : 0 < n) :
    (X-1)^(2*l+1) ∣ numerator n k l - denominator n k l := by
  rw [← C_1, X_sub_C_pow_dvd_iff, X_pow_dvd_iff]
  intro j hj
  simp only [numerator,denominator,sub_comp,Polynomial.sum_comp,mul_comp,C_comp,X_pow_comp,
    coeff_sub,finsetSum_coeff,coeff_C_mul,coeff_X_add_C_pow,one_pow,one_mul]
  apply sub_eq_zero.mpr
  have h := dilate (k/n) n l j 0 (by omega)
  simp only [trial,binom,Ring.choose_zero_right,mul_one] at h
  refine Eq.trans ?_ (h.trans ?_)
  · apply sum_congr rfl
    intro i _
    rw [show (n:ℚ)*(k/n+i) = ↑(k+n*i) by
      push_cast
      have hne : (n:ℚ) ≠ 0 := by positivity
      field_simp]
    rw [Ring.choose_natCast]
  · apply sum_congr rfl
    intro i hi
    have hle : i ≤ l := by simpa using hi
    rw [← Nat.cast_sub hle, ← Nat.cast_mul, Ring.choose_natCast]

end
end Kashihara
#print axioms Kashihara.pade_divisibility
