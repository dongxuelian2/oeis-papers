import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# Energy transfer for indexed multisets

Each occurrence of a root has its own index. The inequalities hold
for real arrays over any finite set of places, which we take large
enough to contain the supports of the logarithms.
-/
namespace Kashihara
open Finset

noncomputable section
variable {ι : Type*}

def total (x : ι → ℝ) (s : Finset ι) : ℝ := ∑ i ∈ s, |x i|
def mean (x : ι → ℝ) (s : Finset ι) : ℝ := total x s / s.card
def twice (x : ι → ℝ) (s : Finset ι) : ℝ :=
  ∑ i ∈ s, ∑ j ∈ s, |x i - x j|
def pair (x : ι → ℝ) (s : Finset ι) : ℝ :=
  twice x s / (2 * (s.card : ℝ))
def distTo (x : ι → ℝ) (s : Finset ι) (z : ℝ) : ℝ :=
  ∑ i ∈ s, |x i - z|

theorem centered (x : ι → ℝ) (s : Finset ι) (z : ℝ) :
    twice x s ≤ 2 * ((s.card : ℝ) - 1) * distTo x s z := by
  classical
  have aux (i : ι) (hi : i ∈ s) :
      ∑ j ∈ s, |x i - x j| ≤
      (s.card : ℝ) * |x i - z| + distTo x s z - 2 * |x i - z| := by
    calc
      _ ≤ ∑ j ∈ s, (|x i - z| + |x j - z| -
                       (if i = j then 2 * |x i - z| else 0)) := by
          refine sum_le_sum ?_
          intro j _
          by_cases h : i = j
          · subst j
            simp
            linarith
          · rw [if_neg h, sub_zero, abs_sub_comm (x j) z]
            exact abs_sub_le _ _ _
      _ = _ := by
          rw [sum_sub_distrib, sum_add_distrib, sum_const, nsmul_eq_mul]
          simp [hi, distTo]
  unfold twice
  refine le_trans (sum_le_sum aux) (le_of_eq ?_)
  rw [sum_sub_distrib, sum_add_distrib, ← mul_sum, ← mul_sum, sum_const, nsmul_eq_mul]
  unfold distTo
  ring

theorem away (x : ι → ℝ) (s : Finset ι) (z : ℝ) :
    |(s.card : ℝ) * |z| - total x s| ≤ distTo x s z := by
  rw [← nsmul_eq_mul, ← sum_const, total, ← sum_sub_distrib]
  refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum ?_)
  intro i _
  rw [abs_sub_comm |z|]
  exact abs_abs_sub_abs_le _ _

variable [DecidableEq ι]

theorem twice_insert (x : ι → ℝ) (s : Finset ι) (i : ι) (hi : i ∉ s) :
    twice x (insert i s) = twice x s + 2 * distTo x s (x i) := by
  unfold twice distTo
  simp only [sum_insert hi, sub_self, abs_zero, zero_add, sum_add_distrib]
  have eq : (∑ j ∈ s, |x i - x j|) = ∑ j ∈ s, |x j - x i| :=
    sum_congr rfl (fun j _ ↦ abs_sub_comm _ _)
  rw [eq]
  ring

private theorem step_real (n d t u y : ℝ) (hn : 0 < n)
    (hd : d ≤ 2 * (n - 1) * t) (hu : |n*y-u| ≤ t) :
    |(y+u)/(n+1) - u/n| ≤ (d+2*t)/(2*(n+1)) - d/(2*n) := by
  rw [abs_le] at hu ⊢
  constructor <;> field_simp <;> linarith

theorem pair_step (x : ι → ℝ) (s : Finset ι) (i : ι) (hi : i ∉ s)
    (hs : s.Nonempty) :
    |mean x (insert i s) - mean x s| ≤ pair x (insert i s) - pair x s := by
  have ht : total x (insert i s) = |x i| + total x s := sum_insert hi
  unfold mean pair
  rw [twice_insert x s i hi, ht, card_insert_of_notMem hi, Nat.cast_add, Nat.cast_one]
  exact step_real _ _ _ _ _ (Nat.cast_pos.mpr (card_pos.mpr hs))
    (centered x s (x i)) (away x s (x i))

theorem total_step (x : ι → ℝ) (s : Finset ι) (i : ι) (hi : i ∉ s)
    (hs : s.Nonempty) :
    0 ≤ total x (insert i s) - total x s ∧
    mean x (insert i s) - mean x s ≤ total x (insert i s) - total x s := by
  have ht : total x (insert i s) = |x i| + total x s := sum_insert hi
  have hn : 0 < (s.card : ℝ) := Nat.cast_pos.mpr (card_pos.mpr hs)
  have hsum : 0 ≤ total x s := sum_nonneg (fun _ _ ↦ abs_nonneg _)
  unfold mean
  rw [ht, card_insert_of_notMem hi, Nat.cast_add, Nat.cast_one, add_sub_cancel_right]
  refine ⟨abs_nonneg _, ?_⟩
  have hx : 0 ≤ (s.card : ℝ)^2 * |x i| := by positivity
  field_simp
  linarith

variable {V : Type*} [DecidableEq V]

/-- Sum of the chosen nonarchimedean or pair costs. -/
def energy (vset special : Finset V) (x : V → ι → ℝ) (s : Finset ι) : ℝ :=
  ∑ v ∈ vset, if v ∈ special then pair (x v) s else total (x v) s

/-- The product formula identifies this expression with the average
absolute logarithmic height for a Galois invariant multiset of roots. -/
def height (vset : Finset V) (x : V → ι → ℝ) (s : Finset ι) : ℝ :=
  (∑ v ∈ vset, mean (x v) s) / 2

theorem energy_step (vset special : Finset V) (x : V → ι → ℝ)
    (s : Finset ι) (i : ι) (hi : i ∉ s) (hs : s.Nonempty) :
    0 ≤ energy vset special x (insert i s) - energy vset special x s ∧
    2 * (height vset x (insert i s) - height vset x s) ≤
      energy vset special x (insert i s) - energy vset special x s := by
  unfold energy height
  rw [← sum_sub_distrib, ← sub_div, mul_div_cancel₀ _ (by norm_num : (2:ℝ) ≠ 0),
      ← sum_sub_distrib]
  constructor
  · apply sum_nonneg
    intro v _
    by_cases hv : v ∈ special
    · rw [if_pos hv, if_pos hv]
      exact (abs_nonneg _).trans (pair_step (x v) s i hi hs)
    · rw [if_neg hv, if_neg hv]
      exact (total_step (x v) s i hi hs).1
  · apply sum_le_sum
    intro v _
    by_cases hv : v ∈ special
    · rw [if_pos hv, if_pos hv]
      exact (le_abs_self _).trans (pair_step (x v) s i hi hs)
    · rw [if_neg hv, if_neg hv]
      exact (total_step (x v) s i hi hs).2

theorem transfer (vset special : Finset V) (x : V → ι → ℝ)
    (s t : Finset ι) (hs : s.Nonempty) (hst : s ⊆ t) :
    max 0 (2 * (height vset x t - height vset x s)) ≤
      energy vset special x t - energy vset special x s := by
  have aux (u : Finset ι) :
      max 0 (2 * (height vset x (s ∪ u) - height vset x s)) ≤
        energy vset special x (s ∪ u) - energy vset special x s := by
    induction u using Finset.induction_on with
    | empty => simp
    | @insert a u ha ih =>
      rw [union_insert]
      by_cases h : a ∈ s ∪ u
      · rwa [insert_eq_of_mem h]
      have hsu : (s ∪ u).Nonempty := by
        obtain ⟨i,hi⟩ := hs
        exact ⟨i, mem_union_left _ hi⟩
      have hi := energy_step vset special x _ a h hsu
      rw [max_le_iff] at ih ⊢
      constructor <;> linarith [hi.1,hi.2]
  simpa only [union_sdiff_of_subset hst] using aux (t \ s)

/-- The transfer inequality used in the area criterion, with room
to spare in the bound on b. -/
theorem energy_transfer (vset special : Finset V) (x : V → ι → ℝ)
    (s t : Finset ι) (hs : s.Nonempty) (hst : s ⊆ t)
    (b : ℝ) (hb : 0 ≤ b) (hb' : b ≤ 2) :
    energy vset special x s - b * height vset x s ≤
      energy vset special x t - b * height vset x t := by
  have h := transfer vset special x s t hs hst
  rw [max_le_iff] at h
  by_cases hh : 0 ≤ height vset x t - height vset x s
  · linarith [mul_le_mul_of_nonneg_right hb' hh]
  · linarith [mul_nonpos_of_nonneg_of_nonpos hb (le_of_not_ge hh)]

end
end Kashihara
#print axioms Kashihara.energy_transfer
