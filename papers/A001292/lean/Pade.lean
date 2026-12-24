import Mathlib.RingTheory.Binomial
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Exact Taylor identities for the Padé marks

Each term of P is indexed by i and has degree i. The same coefficient in Q
has degree l-i. At 1 the normalized j-th derivative of Z^u is choose u j.
The equality below is for every rational exponent x and every l.
-/
namespace Kashihara
open Finset
noncomputable section

def binom (x : ℚ) (r : ℕ) : ℚ := Ring.choose x r

lemma vandermonde (a b : ℚ) (l : ℕ) :
    ∑ i ∈ range (l+1), binom a i * binom b (l-i) = binom (a+b) l := by
  unfold binom
  rw [Ring.add_choose_eq l (Commute.all a b)]
  exact (Finset.Nat.sum_antidiagonal_eq_sum_range_succ
    (fun i j ↦ Ring.choose a i * Ring.choose b j) l).symm

lemma swap (r : ℚ) (m j : ℕ) :
    binom r m * binom (r-m) j = binom r j * binom (r-j) m := by
  have h₁ := Ring.choose_smul_choose r (Nat.le_add_right m j)
  have h₂ := Ring.choose_smul_choose r (Nat.le_add_left j m)
  rw [Nat.choose_symm_add, Nat.add_sub_cancel_left] at h₁
  rw [Nat.add_sub_cancel] at h₂
  exact h₁.symm.trans h₂

def markCoeff (x : ℚ) (l i : ℕ) :=
  binom (l-x) i * binom (l+x) (l-i)

theorem mark_sum (x : ℚ) (l : ℕ) :
    ∑ i ∈ range (l+1), markCoeff x l i = ((2*l).choose l : ℚ) := by
  unfold markCoeff
  rw [vandermonde, show (l:ℚ)-x+(l+x) = ↑(2*l) by push_cast; ring]
  exact Ring.choose_natCast _ _

/-- Taylor coefficient of (1+h)^x P(1+h). -/
theorem left_taylor (x : ℚ) (l j : ℕ) (hj : j ≤ 2*l) :
    ∑ i ∈ range (l+1), markCoeff x l i * binom (x+i) j =
      binom (l+x) j * ((2*l-j).choose l : ℚ) := by
  calc
    _ = binom (l+x) j *
        ∑ i ∈ range (l+1), binom (l-x) i * binom (l+x-j) (l-i) := by
      rw [mul_sum]
      apply sum_congr rfl
      intro i hi
      have hil : i ≤ l := by simpa using hi
      have eq : x+i = (l:ℚ)+x-↑(l-i) := by rw [Nat.cast_sub hil];ring
      rw [markCoeff, eq, mul_assoc, swap (l+x) (l-i) j]
      ring
    _ = _ := by
      rw [vandermonde, show (l:ℚ)-x+(l+x-j) = ↑(2*l-j) by
            rw [Nat.cast_sub hj]; push_cast; ring]
      unfold binom
      rw [Ring.choose_natCast]

/-- Taylor coefficient of Q(1+h), for j at most its degree. -/
theorem right_taylor (x : ℚ) (l j : ℕ) (hj : j ≤ l) :
    ∑ i ∈ range (l+1), markCoeff x l i * ((l-i).choose j : ℚ) =
      binom (l+x) j * ((2*l-j).choose (l-j) : ℚ) := by
  calc
    _ = ∑ i ∈ range (l-j+1), markCoeff x l i * ((l-i).choose j : ℚ) := by
      symm
      apply sum_subset (range_mono (by omega))
      intro i hi hj'
      simp only [mem_range] at hi hj'
      rw [Nat.choose_eq_zero_of_lt (by omega : l-i < j), Nat.cast_zero, mul_zero]
    _ = binom (l+x) j *
        ∑ i ∈ range (l-j+1), binom (l-x) i * binom (l+x-j) (l-j-i) := by
      rw [mul_sum]
      apply sum_congr rfl
      intro i hi
      rw [mem_range] at hi
      have hc := Ring.choose_smul_choose ((l:ℚ)+x)
        (show j ≤ l-i by omega)
      rw [nsmul_eq_mul, show l-i-j = l-j-i by omega] at hc
      unfold markCoeff binom
      rw [mul_assoc, mul_comm (Ring.choose _ (l-i)), hc]
      ring
    _ = _ := by
      rw [vandermonde, show (l:ℚ)-x+(l+x-j) = ↑(2*l-j) by
            rw [Nat.cast_sub (by omega : j ≤ 2*l)]; push_cast; ring]
      unfold binom
      rw [Ring.choose_natCast]

theorem pade_contact (x : ℚ) (l j : ℕ) (hj : j ≤ 2*l) :
    ∑ i ∈ range (l+1), markCoeff x l i * binom (x+i) j =
      ∑ i ∈ range (l+1), markCoeff x l i * ((l-i).choose j : ℚ) := by
  rw [left_taylor x l j hj]
  by_cases h : j ≤ l
  · rw [right_taylor x l j h, Nat.choose_symm_of_eq_add
        (show 2*l-j=l+(l-j) by omega)]
  · rw [Nat.choose_eq_zero_of_lt (by omega : 2*l-j < l), Nat.cast_zero, mul_zero]
    symm
    apply sum_eq_zero
    intro i _
    rw [Nat.choose_eq_zero_of_lt (by omega : l-i < j), Nat.cast_zero, mul_zero]

end
end Kashihara
#print axioms Kashihara.mark_sum
#print axioms Kashihara.pade_contact
