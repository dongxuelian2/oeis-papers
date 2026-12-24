import Hull
import Mathlib.Analysis.SpecialFunctions.Log.Basic

noncomputable section
namespace Kashihara.Polygon
open Finset Real Kashihara.Newton

/-!
# Heights on circles

At log radius u, a product of maxima gives a uniform bound for the
profiles of the logarithms. This works both for Mahler measure in
the complex plane and the nonarchimedean Gauss norm, for any root order.
-/

variable {ι : Type*} {n : ℕ}

theorem profile_exp (x : ℕ → ℝ) (w u : ℝ) (k : ℕ) (hk : k ≤ n) :
    exp (profile x w n k + k*u) ≤
      exp w * ∏ i ∈ range n, max (exp u) (exp (x i)) := by
  have h : ((range n).filter fun i => i < k) = range k := by
    ext i
    simp only [mem_filter, mem_range]
    omega
  have he : (k:ℝ)*u = ∑ i ∈ range n, if i < k then u else 0 := by
    rw [← sum_filter, h, sum_const, card_range, nsmul_eq_mul]
  rw [profile, he, add_assoc, ← sum_add_distrib, exp_add, exp_sum]
  apply mul_le_mul_of_nonneg_left _ (exp_pos _).le
  refine prod_le_prod (fun _ _ => (exp_pos _).le) ?_
  intro i _
  rcases lt_or_ge i k with g|g
  · simp [g,not_le.mpr g]
  · simp [g,not_lt.mpr g]

theorem below_of_radius {j : ι → ℕ} {y : ι → ℝ} {x : ℕ → ℝ} {w : ℝ}
    (h : ∀ u : ℝ, ∃ i, exp w * (∏ a ∈ range n, max (exp u) (exp (x a))) ≤
      exp (y i) * (exp u)^(j i)) :
    Below j y n (profile x w n) := by
  intro k hk u
  obtain ⟨i,hi⟩ := h u
  have hs := (profile_exp x w u k hk).trans hi
  rw [← exp_nat_mul, ← exp_add, exp_le_exp] at hs
  exact ⟨i, by unfold coord; linarith⟩

end Kashihara.Polygon
