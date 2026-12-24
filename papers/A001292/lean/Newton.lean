import Energy

/-!
# The area identity for Newton polygons

The inputs are sorted logarithms of the moduli of the roots at each
place, the log norm of the leading coefficient and pointwise upper and
lower polygon bounds. Twice the integral of a piecewise linear function
with integer breakpoints equals the sum of consecutive endpoint
values on the unit intervals. We use this exact formula for area.
-/
noncomputable section
namespace Kashihara.Newton
open Finset

def pairs (x : ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ i ∈ range n, ∑ j ∈ range i, |x i - x j|

def profile (x : ℕ → ℝ) (w : ℝ) (n k : ℕ) : ℝ :=
  w + ∑ i ∈ range n, if k ≤ i then x i else 0

def quad (y : ℕ → ℝ) (n : ℕ) : ℝ := ∑ i ∈ range n, (y i + y (i + 1))

theorem at_zero (x : ℕ → ℝ) (w : ℝ) (n : ℕ) :
    profile x w n 0 = w + ∑ i ∈ range n, x i := by simp [profile]

theorem at_end (x : ℕ → ℝ) (w : ℝ) (n : ℕ) :
    profile x w n n = w := by
  have h : (∑ i ∈ range n, if n ≤ i then x i else 0) = 0 := by
    refine sum_eq_zero fun i hi => ?_
    exact if_neg (not_le_of_gt (mem_range.mp hi))
  simp [profile, h]

theorem shift (x : ℕ → ℝ) (w : ℝ) (n k : ℕ) (hk : k ≤ n) :
    profile x w (n+1) k = profile x w n k + x n := by
  simp [profile, sum_range_succ, hk, add_assoc]

theorem quad_step (x : ℕ → ℝ) (w : ℝ) (n : ℕ) :
    quad (profile x w (n+1)) (n+1) =
    quad (profile x w n) n + n * (2 * x n) + 2*w + x n := by
  unfold quad
  rw [sum_range_succ, shift x w n n le_rfl, at_end, at_end]
  have h : (∑ i ∈ range n, (profile x w (n+1) i + profile x w (n+1) (i+1))) =
      (∑ i ∈ range n, (profile x w n i + profile x w n (i+1) + 2*x n)) := by
    refine sum_congr rfl fun i hi => ?_
    have hi' := mem_range.mp hi
    rw [shift x w n i hi'.le, shift x w n (i+1) hi']
    ring
  rw [h, sum_add_distrib, sum_const, card_range, nsmul_eq_mul]
  ring

theorem pairs_step (x : ℕ → ℝ) (n : ℕ) (hx : Monotone x) :
    pairs x (n+1) = pairs x n + n * x n - ∑ i ∈ range n, x i := by
  have h : (∑ i ∈ range n, |x n - x i|) = ∑ i ∈ range n, (x n - x i) := by
    refine sum_congr rfl fun i hi => abs_of_nonneg ?_
    exact sub_nonneg.mpr (hx (mem_range.mp hi).le)
  unfold pairs
  rw [sum_range_succ, h, sum_sub_distrib, sum_const, card_range, nsmul_eq_mul]
  ring

theorem quadrature (x : ℕ → ℝ) (w : ℝ) (n : ℕ) (hx : Monotone x) :
    pairs x n + n * (profile x w n 0 + profile x w n n) =
      quad (profile x w n) n := by
  induction n with
  | zero => simp [pairs, quad]
  | succ n ih =>
    rw [at_zero, at_end] at ih
    rw [quad_step, pairs_step _ _ hx, at_zero, at_end, sum_range_succ]
    push_cast
    linarith

theorem quad_bound (n : ℕ) {x y z U L : ℕ → ℝ} {lg K : ℝ}
    (hu : ∀ i, i ≤ n → x i + y i + z i ≤ (U i - L i)*lg + K) :
    quad x n + quad y n + quad z n ≤ (quad U n - quad L n)*lg + 2*n*K := by
  have h : ((∑ _i ∈ range n, (2:ℝ)*K)) = 2*n*K := by
    rw [sum_const, card_range, nsmul_eq_mul]
    ring
  unfold quad
  rw [← h, ← sum_sub_distrib, sum_mul, ← sum_add_distrib, ← sum_add_distrib,
      ← sum_add_distrib]
  refine sum_le_sum fun i hi => ?_
  linarith [hu i (mem_range.mp hi).le, hu (i+1) (mem_range.mp hi)]

/-- x,y,z are sorted log moduli at infinity, 2 and 5.
The hypothesis about C is the off-decimal Gauss norm formula with
the product formula already applied. c is log c_* and K is
log (4 (d+2) L). Here lg = log 10 = l2 + l5. -/
theorem area_estimate (n : ℕ) (hn : 0 < (n : ℝ)) {x y z U L : ℕ → ℝ}
    {a b d K lg l2 l5 C c : ℝ}
    (hx : Monotone x) (hy : Monotone y) (hz : Monotone z)
    (log10 : lg = l2+l5)
    (arch : ∀ i, i ≤ n → profile x a n i ≤ U i * lg + K)
    (two : ∀ i, i ≤ n → profile y b n i ≤ -L i * l2)
    (five : ∀ i, i ≤ n → profile z d n i ≤ -L i * l5)
    (off : C = profile x a n 0 + profile x a n n +
               profile y b n 0 + profile y b n n +
               profile z d n 0 + profile z d n n - 2*c) :
    C + (pairs x n + pairs y n + pairs z n) / n ≤
      (quad U n - quad L n)*lg/n + 2*K - 2*c := by
  have h : ∀ i, i ≤ n → profile x a n i + profile y b n i + profile z d n i ≤
      (U i - L i)*lg + K := by
    intro i hi
    have t := congrArg (fun q => L i * q) log10
    linarith [arch i hi,two i hi,five i hi]
  have h' := quad_bound n h
  rw [← quadrature _ _ _ hx, ← quadrature _ _ _ hy, ← quadrature _ _ _ hz] at h'
  rw [off]
  field_simp
  linarith

end Kashihara.Newton
#print axioms Kashihara.Newton.area_estimate
