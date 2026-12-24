import AtOne

/-!
# Local inequality for the full root set at a good prime

The inputs from local field theory are stated separately. The orbits
are disjoint. The different is paid only within the orbit, leaving
all cross-orbit terms for the extra losses at 1. Diagonal contacts
are represented by zero. Both kinds of cover use this calculation.
-/
noncomputable section
namespace Kashihara.Inertia
open Finset
variable {ι κ J : Type*} [DecidableEq ι] [DecidableEq J]

def threshold (both : Bool) (p : ℕ) : ℝ := if both then p else 2
def penalty (both : Bool) (p : ℕ) : ℝ := if both then 1/(p:ℝ) else 0

/-- The local derivative estimates before charging the different.
u is the signed valuation, z is the positive part of the valuation
of one minus the root. -/
def cap (both : Bool) (u z δ ω : ℝ) : ℝ :=
  if 0 < z then (if both then 1+ω else max 0 (1+ω-z/2))
  else if u = 0 then δ else 1+ω

lemma charge (both : Bool) (p : ℕ) {a z δ ω u : ℝ}
    (ha : 1 ≤ a) (hω : 0 ≤ ω) (hd : δ = 1 - 1/a + ω)
    (hu : u ≠ 0 → 1 ≤ a * |u|) (hz : 0 ≤ z) :
    cap both u z δ ω - |u| - penalty both p * z ≤
      δ + if 0 < z then max 0 (1/a - z/threshold both p) else 0 := by
  by_cases h : 0 < z
  · cases both
    · simp only [cap,penalty,threshold,h,if_true,Bool.false_eq_true,if_false]
      linarith [loss_first (z:=z) ha hω hd,abs_nonneg u]
    · simp only [cap,penalty,threshold,h,if_true]
      rw [one_div,inv_mul_eq_div]
      linarith [loss_second (z:=z) (p:=p) hd,abs_nonneg u]
  · have he : z = 0 := by linarith
    simp only [cap,lt_self_iff_false,if_false,he,mul_zero,sub_zero,add_zero]
    split
    · linarith [abs_nonneg u]
    · rename_i h'
      have hp : 0 < a := by linarith
      have hx : 1/a ≤ |u| := (div_le_iff₀ hp).mpr (by linarith [hu h'])
      linarith

/-- The part of the off-diagonal pair sum with the first root fixed. -/
lemma directed (s : Finset ι) (o : ι → Finset J)
    (disj : (s : Set ι).PairwiseDisjoint o) (z δ : ι → ℝ)
    (γ : J → J → ℝ) (i : ι) (hi : i ∈ s) (x : J)
    (intra : δ i ≤ ∑ y ∈ o i, γ x y)
    (cross : ∀ j ∈ s, j ≠ i → ∀ y ∈ o j, min (z i) (z j) ≤ γ x y) :
    δ i + (∑ j ∈ s.erase i, ((o j).card:ℝ) * min (z i) (z j)) ≤
      ∑ y ∈ s.biUnion o, γ x y := by
  rw [sum_biUnion disj,← add_sum_erase _ _ hi]
  apply add_le_add intra
  apply sum_le_sum
  intro j hj
  obtain ⟨hne,hj⟩ := mem_erase.mp hj
  rw [← nsmul_eq_mul,← sum_const]
  exact sum_le_sum (cross j hj hne)

/-- Dropping all the cross-orbit terms involving a nonpositive z
from the excess budget is harmless. -/
lemma restrict_pairs (s : Finset ι) (a z : ι → ℝ)
    (ha : ∀ i ∈ s, 1 ≤ a i) (hz : ∀ i ∈ s, 0 ≤ z i) :
    let t := s.filter fun i => 0 < z i
    (∑ i ∈ t, ∑ j ∈ t.erase i, a i * a j * min (z i) (z j)) ≤
      ∑ i ∈ s, ∑ j ∈ s.erase i, a i * a j * min (z i) (z j) := by
  intro t
  have hs : t ⊆ s := filter_subset _ _
  have h (i) (hi : i ∈ s) (j) (hj : j ∈ s.erase i) :
      0 ≤ a i * a j * min (z i) (z j) := by
    have hj' := (mem_erase.mp hj).2
    exact mul_nonneg (mul_nonneg (zero_le_one.trans (ha i hi)) (zero_le_one.trans (ha j hj')))
      (le_min (hz i hi) (hz j hj'))
  refine le_trans ?_ (sum_le_sum_of_subset_of_nonneg hs (fun i hi _ => sum_nonneg (h i hi)))
  exact sum_le_sum fun i hi =>
    sum_le_sum_of_subset_of_nonneg (erase_subset_erase i hs) (fun j hj _ => h i (hs hi) j hj)

variable {ℓ p L c y : ℕ} [Fact ℓ.Prime] [DecidableEq κ]

/-- The entire excess, including the single-orbit case. -/
theorem excess_sum (both : Bool) (hp : p.Prime)
    (F : Finset κ) (vals m : κ → ℕ)
    (s : Finset ι) (owner : ι → κ) (l : ι → ℕ) (a z : ι → ℝ)
    (hv : ∀ j ∈ F, vals j ≠ 0) (hc : c ≠ 0) (hL : L ≠ 0) (hy : y ≠ 0)
    (fac : c * ∏ j ∈ F, vals j ^ m j = L*y^p)
    (members : ∀ i ∈ s, owner i ∈ F ∧ ¬ p ∣ m (owner i))
    (weight : ∀ j ∈ F, ¬ p ∣ m j →
        padicValNat ℓ (vals j) = ∑ i ∈ s with owner i = j, l i)
    (ha : ∀ i ∈ s, 1 ≤ a i) (hz : ∀ i ∈ s, 0 ≤ z i)
    (hl : ∀ i ∈ s, a i * z i = l i) :
    (∑ i ∈ s, a i * (if 0 < z i then max 0 (1/a i-z i/threshold both p) else 0)) ≤
      (∑ i ∈ s, ∑ j ∈ s.erase i, a i * a j * min (z i) (z j)) +
        if ℓ ∣ L*c then 1 else 0 := by
  let t := s.filter fun i => 0 < z i
  have ht : t ⊆ s := filter_subset _ _
  have hcong := AtOne.congruence F vals m s owner l hv hc hL hy fac members weight
  have hsum : (∑ i ∈ t, m (owner i) * l i) = ∑ i ∈ s, m (owner i) * l i := by
    apply sum_subset ht
    intro i hi hi'
    have he : z i = 0 := le_antisymm (le_of_not_gt (fun he => hi' (mem_filter.mpr ⟨hi,he⟩)))
      (hz i hi)
    have hd := hl i hi
    rw [he,mul_zero] at hd
    rw [show l i = 0 by exact_mod_cast hd.symm, mul_zero]
  rw [← hsum] at hcong
  have hpos : 0 < threshold both p ∧ threshold both p ≤ p := by
    have h : (2:ℝ) ≤ p := by exact_mod_cast hp.two_le
    cases both <;> simp only [threshold,Bool.false_eq_true,if_false,if_true] <;>
      constructor <;> linarith
  have hl' (i) (hi : i ∈ t) : 1 ≤ l i := by
    have ha' := zero_lt_one.trans_le (ha i (ht hi))
    have he := mul_pos ha' (mem_filter.mp hi).2
    rw [hl i (ht hi)] at he
    exact Nat.cast_pos.mp he
  have h := orbit_bound t a z (fun i => m (owner i)) l p hp (threshold both p)
    hpos.1 hpos.2 (fun i hi => ha i (ht hi)) (fun i hi => (mem_filter.mp hi).2) hl'
    (fun i hi => hl i (ht hi)) (fun i hi => (members i (ht hi)).2) (ℓ ∣ L*c) hcong
  have e : (∑ i ∈ s, a i * (if 0 < z i then max 0 (1/a i-z i/threshold both p) else 0)) =
      ∑ i ∈ t, excess (a i) (z i) (threshold both p) := by
    simp [t,sum_filter,excess,mul_ite]
  rw [e]
  exact h.trans (add_le_add_left (restrict_pairs s a z ha hz) _)

set_option maxHeartbeats 600000 in
/-- Good-prime estimate for both choices of b₀. The valuation scale is
v_ℓ(ℓ) = 1. The final term contributes one unit per prime. -/
theorem good_prime (both : Bool) (hp : p.Prime)
    (F : Finset κ) (vals m : κ → ℕ)
    (s : Finset ι) (owner : ι → κ) (l : ι → ℕ) (o : ι → Finset J)
    (T : Finset J) (hT : T = s.biUnion o) (disj : (s : Set ι).PairwiseDisjoint o)
    (hne : ∀ i ∈ s, (o i).Nonempty)
    (u near loss : J → ℝ) (z δ ω : ι → ℝ) (γ : J → J → ℝ)
    (hv : ∀ j ∈ F, vals j ≠ 0) (hc : c ≠ 0) (hL : L ≠ 0) (hy : y ≠ 0)
    (fac : c * ∏ j ∈ F, vals j ^ m j = L*y^p)
    (members : ∀ i ∈ s, owner i ∈ F ∧ ¬ p ∣ m (owner i))
    (weight : ∀ j ∈ F, ¬ p ∣ m j →
        padicValNat ℓ (vals j) = ∑ i ∈ s with owner i = j, l i)
    (hz : ∀ i ∈ s, 0 ≤ z i)
    (hl : ∀ i ∈ s, ((o i).card:ℝ) * z i = l i)
    (hω : ∀ i ∈ s, 0 ≤ ω i)
    (hd : ∀ i ∈ s, δ i = 1 - 1/((o i).card:ℝ) + ω i)
    (hn : ∀ i ∈ s, ∀ x ∈ o i, near x = z i)
    (hu : ∀ i ∈ s, ∀ x ∈ o i, u x ≠ 0 → 1 ≤ ((o i).card:ℝ) * |u x|)
    (derivative : ∀ i ∈ s, ∀ x ∈ o i, loss x ≤ cap both (u x) (z i) (δ i) (ω i))
    (different : ∀ i ∈ s, ∀ x ∈ o i, δ i ≤ ∑ y ∈ o i, γ x y)
    (cross : ∀ i ∈ s, ∀ x ∈ o i, ∀ j ∈ s, j ≠ i → ∀ y ∈ o j, min (z i) (z j) ≤ γ x y) :
    (∑ x ∈ T, loss x) ≤ (∑ x ∈ T, |u x|) + (∑ x ∈ T, ∑ y ∈ T, γ x y) +
        penalty both p * (∑ x ∈ T, near x) + if ℓ ∣ L*c then 1 else 0 := by
  let a := fun i => ((o i).card:ℝ)
  let E := fun i => if 0 < z i then max 0 (1/a i-z i/threshold both p) else 0
  let B := fun i => ∑ j ∈ s.erase i, a j * min (z i) (z j)
  have ha (i) (hi : i ∈ s) : 1 ≤ a i := Nat.one_le_cast.mpr (card_pos.mpr (hne i hi))
  have h := excess_sum both hp F vals m s owner l a z hv hc hL hy fac members weight ha hz hl
  have hB (i) : (∑ j ∈ s.erase i, a i * a j * min (z i) (z j)) = a i * B i := by
    simp only [B,mul_sum,mul_assoc]
  rw [sum_congr (rfl : s = s) (fun i _ => hB i)] at h
  have he : (∑ x ∈ T, (loss x - |u x| - penalty both p * near x -
      ∑ y ∈ T, γ x y)) ≤ ∑ i ∈ s, a i * (E i - B i) := by
    rw [hT,sum_biUnion disj]
    apply sum_le_sum
    intro i hi
    dsimp only [a]
    rw [← nsmul_eq_mul,← sum_const]
    apply sum_le_sum
    intro x hx
    have h₁ := charge both p (ha i hi) (hω i hi) (hd i hi) (hu i hi x hx) (hz i hi)
    have h₂ := directed s o disj z δ γ i hi x (different i hi x hx) (cross i hi x hx)
    change _ ≤ δ i + E i at h₁
    change δ i + B i ≤ _ at h₂
    rw [hn i hi x hx]
    linarith [derivative i hi x hx]
  simp only [sum_sub_distrib,← mul_sum,mul_sub] at he
  change (∑ i ∈ s, a i * E i) ≤ _ at h
  linarith

end Kashihara.Inertia
#print axioms Kashihara.Inertia.good_prime
