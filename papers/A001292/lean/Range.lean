import Digits
import Short
import ThreePlaces
import Mathlib.Algebra.GCDMonoid.Finset
import Mathlib.Data.Nat.GCD.BigOperators

/-!
# A degree for every integer endpoint of at least 39 digits

The statement uses only integer positions and the prescribed
nearest-integer labels. The parameters L and V denote the denominator
and V/X respectively. The cost uses the n = 840 profile.
-/
noncomputable section
namespace Kashihara.Decimal
open Kashihara.Lattice Kashihara.Polygon
open Widths (Z cost)
open Real (log)

variable {d m k H s N : ℕ} {x H₀ L V : ℝ}

theorem normalized (hd : 39 ≤ d)
    (hH : Z (d-1) < H₀) (hH' : H₀ ≤ (d:ℝ)*10^d)
    (hx : 0 ≤ x) (hx' : x < 1)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000) :
    ∃ N : ℕ, ∃ j : Index d → ℕ,
      0 < N ∧ j (.inr 0) = 0 ∧ j (.inr 1) = N ∧ (∀ i, j i ≤ N) ∧
      (let err := fun i => (N:ℝ)*seams d H₀ x i - coord j i
       Valid (coord j) err (.inr 0) (.inr 1) (N*0.2483)) ∧
      100*d ≤ H₀/N ∧ 16*840 + 100 ≤ H₀/N*log 10 ∧
      ¬ 0.2488*(H₀/N*log 10) ≤ 0.2483*(H₀/N*log 10) + cost d N L V := by
  rcases lt_or_ge x (rat d H₀ 3) with he|he
  · exact Short.short_seams hd hH hH' hx he hl hl' hv
  obtain ⟨N,j,hN,h₀,h₁,hj,⟨_,hvalid⟩,hc⟩ := long_seams hd hH hH' he hx' hl hl' hv
  exact ⟨N,j,hN,h₀,h₁,hj,hvalid,hc⟩

def assign (d H s N : ℕ) := Runs.label N H ∘ slot d H s

def residual (d H s N : ℕ) (i : Index d) :=
  (N:ℝ)*((slot d H s i:ℝ)/H)-coord (assign d H s N) i

structure Certificate (d H s N : ℕ) (L V : ℝ) : Prop where
  positive : 0 < N
  first : assign d H s N (.inr 0) = 0
  last : assign d H s N (.inr 1) = N
  within : ∀ i, assign d H s N i ≤ N
  deviations : ∀ i, |residual d H s N i| ≤ 0.2483
  paths : Valid (coord (assign d H s N)) (residual d H s N) (.inr 0) (.inr 1) (N*0.2483)
  spacing : 100*d ≤ (H:ℝ)/N
  size : 16*840 + 100 ≤ (H:ℝ)/N*log 10
  strict : ¬ 0.2488*((H:ℝ)/N*log 10) ≤ 0.2483*((H:ℝ)/N*log 10) + cost d N L V

theorem integer_slots (hd : 39 ≤ d)
    (hH : Z (d-1) < H) (hH' : (H:ℝ) ≤ d*10^d) (hs : s < H)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000) :
    ∃ N, Certificate d H s N L V := by
  have hp : 0 < (H:ℝ) := Nat.cast_pos.mpr (by omega)
  obtain ⟨N,j,hN,h₀,h₁,hj,hvalid,ha,hb,hc⟩ := normalized hd hH hH'
    (div_nonneg (Nat.cast_nonneg s) hp.le) ((div_lt_one hp).mpr (Nat.cast_lt.mpr hs))
    hl hl' hv
  let err := fun i => (N:ℝ)*seams d H ((s:ℝ)/H) i - coord j i
  have hl₀ : err (.inr 0) = 0 := by simp [err,seams,coord,h₀]
  have hl₁ : err (.inr 1) = 0 := by simp [err,seams,coord,h₁]
  have he : ∀ i, |err i| ≤ 0.2483 :=
    residual_bound (Nat.cast_pos.mpr hN) h₀ h₁ hj hl₀ hl₁ hvalid
  have hj' : assign d H s N = j := by
    funext i
    apply rounding (by omega : 0 < H)
    rw [slot_seams hs hH]
    exact he i
  have he' : residual d H s N = err := by
    funext i
    rw [residual,hj',slot_seams hs hH]
  refine ⟨N,hN,by rwa [hj'],by rwa [hj'],by rwa [hj'],by rwa [he'],?_,ha,hb,hc⟩
  rw [hj',he']
  exact hvalid

/-- Every rotation, including the uncut word k=0. -/
theorem all_large (hd : 39 ≤ d) (hm : 10^(d-1) ≤ m) (hm' : m < 10^d) (hk : k < m)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000) :
    ∃ N, Certificate d (digitsThrough d m) (digitsThrough d k) N L V := by
  obtain ⟨hs,hH,hH'⟩ := digit_bounds (by omega : 0 < d) hm hm' hk
  exact integer_slots hd hH hH' hs hl hl' hv

open Finset

def denominator (w : ℕ) := (10^w-1:ℕ)^2

def common (d : ℕ) : ℕ := (range d).lcm (fun i => denominator (i+1))

lemma clears {w : ℕ} (hw : 0 < w) (h : w ≤ d) : denominator w ∣ common d := by
  obtain ⟨i,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hw.ne'
  exact Finset.dvd_lcm (f:=fun i => denominator (i+1)) (mem_range.mpr (by omega : i < d))

theorem common_properties (d : ℕ) :
    0 < common d ∧ common d ≤ 10^(d*(d+1)) ∧ (common d).Coprime 10 := by
  let f := fun i => denominator (i+1)
  have hp (i : ℕ) : 1 < (10:ℕ)^(i+1) := one_lt_pow₀ (by decide) (by omega)
  have h₀ (i : ℕ) : 0 < f i := pow_pos (Nat.sub_pos_of_lt (hp i)) _
  have hdiv : common d ∣ ∏ i ∈ range d, f i :=
    Finset.lcm_dvd (fun b hb => dvd_prod_of_mem f hb)
  have hu (k : ℕ) : ∏ i ∈ range k, f i ≤ 10^(k*(k+1)) := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [prod_range_succ]
      have hk : f k ≤ (10^(k+1))^2 := Nat.pow_le_pow_left (Nat.sub_le _ _) _
      apply (Nat.mul_le_mul ih hk).trans_eq
      rw [← pow_mul,← pow_add]
      congr 1
      ring
  refine ⟨Nat.pos_of_ne_zero (Finset.lcm_ne_zero_iff.mpr (fun i _ => (h₀ i).ne')),
    (Nat.le_of_dvd (prod_pos (fun i _ => h₀ i)) hdiv).trans (hu d),
    Nat.Coprime.of_dvd_left hdiv (Nat.coprime_prod_left_iff.mpr ?_)⟩
  intro i _
  unfold f denominator
  rw [Nat.coprime_pow_left_iff (by decide : 0 < 2)]
  apply (Nat.coprime_pow_right_iff (show 0 < i+1 by omega) _ 10).mp
  rw [Nat.coprime_self_sub_left (hp i).le]
  exact Nat.coprime_one_left _

/-- The width and cut bounds imply both the geometric and the cost estimates. -/
theorem every_rotation (hd : 39 ≤ d) (hm : 10^(d-1) ≤ m) (hm' : m < 10^d) (hk : k < m) :
    ∃ N, Certificate d (digitsThrough d m) (digitsThrough d k) N (common d) 30000000 := by
  obtain ⟨h₀,h₁,_⟩ := common_properties d
  exact all_large hd hm hm' hk (Nat.cast_pos.mpr h₀) (by exact_mod_cast h₁) le_rfl

end Kashihara.Decimal
#print axioms Kashihara.Decimal.common_properties
#print axioms Kashihara.Decimal.every_rotation
#print axioms Kashihara.Decimal.all_large
