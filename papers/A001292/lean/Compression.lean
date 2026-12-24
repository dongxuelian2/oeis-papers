import Runs
import Divisibility

/-!
# A surviving factor of the actual compressed polynomial

Use the nearest-integer labels, rounding halves up. The proof needs
a nonempty word, a nonzero power at 1 and a product decomposition in
the polynomial ring.
-/
namespace Kashihara.Runs
open Finset Polynomial
noncomputable section

def label (N H t : ℕ) : ℕ := (2*N*t+H)/(2*H)

theorem label_zero {N H : ℕ} (hN : 0 < N) (hH : 0 < H) (t : ℕ) :
    label N H t = 0 ↔ t ≤ (H-1)/(2*N) := by
  unfold label
  rw [Nat.div_eq_zero_iff, Nat.le_div_iff_mul_le (by omega : 0 < 2*N), Nat.mul_comm t]
  omega

def poly (n : ℕ → ℕ) : List Run → ℚ[X]
  | [] => 0
  | r :: rs =>
    C (10^(digits (r :: rs)) * endpoint r.width r.start) * X^(n (digits (r :: rs))) -
    C (10^(digits rs) * endpoint r.width (r.start+r.count)) * X^(n (digits rs)) + poly n rs

theorem poly_eval (n : ℕ → ℕ) (rs : List Run) (a : ℚ) :
    eval a (poly n rs) = encode (fun t => a^(n t)) rs := by
  induction rs with
  | nil => simp [poly,encode]
  | cons r rs ih =>
    rw [poly,encode,eval_add,eval_sub,eval_mul,eval_mul,eval_C,eval_C,
        eval_X_pow,eval_X_pow,ih]

theorem polynomial_survives {ι : Type*} {p N : ℕ} (hp : p.Prime) (hN : 0 < N)
    (rs : List Run) (hH : 0 < digits rs) (L y c : ℚ) (hL : L ≠ 0) (hy : y ≠ 0)
    (J : Finset ι) (f : ι → ℚ[X]) (m : ι → ℕ)
    (hyp : (word rs : ℚ) = y^p)
    (fac : C L * poly (label N (digits rs)) rs = C c * ∏ j ∈ J, (f j) ^ m j) :
    ∃ j ∈ J, p.Coprime (m j) := by
  let H := digits rs
  let q := (H-1)/(2*N)
  have hq : q < digits rs :=
    lt_of_le_of_lt (Nat.div_le_self _ _) (show H-1 < digits rs by unfold H; omega)
  have eval_at (a : ℚ) : L * encode (fun t => a ^ label N H t) rs =
      c * ∏ j ∈ J, (eval a (f j)) ^ m j := by
    have h := congrArg (eval a) fac
    simp only [eval_mul, eval_C, eval_prod, eval_pow, poly_eval] at h
    exact h
  have h0 := eval_at 0
  have h1 := eval_at 1
  have hn : (fun t => (0:ℚ) ^ label N H t) = keep q := by
    funext t
    by_cases ht : t ≤ q
    · rw [(label_zero hN hH t).mpr ht, pow_zero]
      exact (if_pos ht).symm
    · rw [zero_pow (mt (label_zero hN hH t).mp ht)]
      exact (if_neg ht).symm
  rw [hn] at h0
  simp only [one_pow] at h1
  have nonz : L * encode (fun _ => 1) rs ≠ 0 := by
    rw [full _ _ (fun _ _ => rfl), hyp]
    exact mul_ne_zero hL (pow_ne_zero _ hy)
  have nc := (mul_ne_zero_iff.mp (h1 ▸ nonz : c * ∏ j ∈ J, eval 1 (f j) ^ m j ≠ 0)).1
  apply compression_survives hp rs q hq y J (fun j => eval 0 (f j) / eval 1 (f j)) m hyp
  simp only [div_pow, prod_div_distrib]
  rw [← mul_div_mul_left _ _ nc, ← h0, ← h1, mul_div_mul_left _ _ hL]
  exact (mul_div_cancel₀ _ (mul_ne_zero_iff.mp nonz).2).symm

end
end Kashihara.Runs
#print axioms Kashihara.Runs.polynomial_survives
