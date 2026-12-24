import Mathlib.Data.Real.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# Excess for inertia orbits above one

Each i indexes an orbit, with size a i, valuation z i, and primitive
factor multiplicity m i. Its total valuation l i is an integer.
The contact from i to j occurs in the directed discriminant sum.
All formulas below use valuations in units of log of the prime.
-/
namespace Kashihara
open Finset
noncomputable section
variable {ι : Type*} [DecidableEq ι]

def excess (a z t : ℝ) := a * max 0 (1 / a - z / t)

lemma excess_le_one {a z t : ℝ} (ha : 1 ≤ a) (hz : 0 < z) (ht : 0 < t) :
    excess a z t ≤ 1 := by
  have ha' : 0 < a := by linarith
  unfold excess
  have h : max 0 (1 / a - z / t) ≤ 1 / a :=
    max_le (by positivity) (sub_le_self _ (by positivity))
  calc
    _ ≤ a * (1 / a) := mul_le_mul_of_nonneg_left h ha'.le
    _ = _ := by field_simp

lemma excess_zero {a z t : ℝ} (ha : 1 ≤ a) (ht : 0 < t) (ht' : t ≤ a * z) :
    excess a z t = 0 := by
  have ha' : 0 < a := by linarith
  have h : 1 / a - z / t ≤ 0 := by
    field_simp
    linarith
  rw [excess, max_eq_left h, mul_zero]

lemma contact_unit {a b x y : ℝ} (ha : 1 ≤ a) (hb : 1 ≤ b)
    (hx : 1 ≤ a * x) (hy : 1 ≤ b * y) : 1 ≤ a * b * min x y := by
  rcases le_total x y with h|h
  · rw [min_eq_left h]
    linarith [mul_le_mul_of_nonneg_left hx (show 0 ≤ b by linarith)]
  · rw [min_eq_right h]
    linarith [mul_le_mul_of_nonneg_left hy (show 0 ≤ a by linarith)]

/-- All excesses are paid for by directed pairs between distinct orbits,
plus at most one unit at a prime dividing the denominator or the content. -/
theorem orbit_bound (s : Finset ι) (a z : ι → ℝ) (m l : ι → ℕ)
    (p : ℕ) (hp : p.Prime) (t : ℝ) (ht : 0 < t) (htp : t ≤ p)
    (ha : ∀ i ∈ s, 1 ≤ a i) (hz : ∀ i ∈ s, 0 < z i)
    (hl : ∀ i ∈ s, 1 ≤ l i) (hval : ∀ i ∈ s, a i * z i = l i)
    (hm : ∀ i ∈ s, ¬ p ∣ m i)
    (exceptional : Prop) [Decidable exceptional]
    (hcong : exceptional ∨ p ∣ ∑ i ∈ s, m i * l i) :
    ∑ i ∈ s, excess (a i) (z i) t ≤
    (∑ i ∈ s, ∑ j ∈ s.erase i, a i * a j * min (z i) (z j)) +
    if exceptional then 1 else 0 := by
  by_cases single : ∃ i, s = {i}
  · obtain ⟨i,rfl⟩ := single
    have hi : i ∈ ({i} : Finset ι) := mem_singleton_self _
    by_cases h : exceptional
    · simpa [h] using excess_le_one (ha i hi) (hz i hi) ht
    · have hd : p ∣ m i * l i := by simpa using hcong.resolve_left h
      have hdiv := (hp.dvd_mul.mp hd).resolve_left (hm i hi)
      have hle : p ≤ l i := Nat.le_of_dvd (hl i hi) hdiv
      have hge : t ≤ a i * z i := by
        rw [hval i hi]
        exact htp.trans (Nat.cast_le.mpr hle)
      simp [h,excess_zero (ha i hi) ht hge]
  · have hx (i : ι) (hi : i ∈ s) : 1 ≤ a i * z i := by
      rw [hval i hi]
      exact_mod_cast hl i hi
    refine le_trans ?_ (le_add_of_nonneg_right ?_)
    · apply sum_le_sum
      intro i hi
      have he : (s.erase i).Nonempty := by
        by_contra h
        have heq : s.erase i = ∅ := not_nonempty_iff_eq_empty.mp h
        apply single
        exact ⟨i,by rw [← insert_erase hi, heq, insert_empty_eq]⟩
      obtain ⟨j,hj⟩ := he
      have unit (k : ι) (hk : k ∈ s.erase i) :
          1 ≤ a i * a k * min (z i) (z k) :=
        contact_unit (ha i hi) (ha k (mem_erase.mp hk).2)
          (hx i hi) (hx k (mem_erase.mp hk).2)
      refine (excess_le_one (ha i hi) (hz i hi) ht).trans ((unit j hj).trans ?_)
      exact single_le_sum (fun k hk ↦ zero_le_one.trans (unit k hk)) hj
    · split <;> norm_num

end
end Kashihara
#print axioms Kashihara.orbit_bound
