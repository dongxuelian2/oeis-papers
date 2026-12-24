import Transfer

/-!
# Charge for nonzero shift differences

The second interval ends at 251/250. Its endpoint ratio to 1/420
is 421.68, so the integer cutoff in the extra sum is 421.
-/
noncomputable section
namespace Kashihara.Spectral
open Finset Real Joint

def offsets (p : ℕ) := Ico 1 (Nat.log p 4200000000+1)

theorem fee_eq {p t : ℕ} {U : ℝ} (hp : p.Prime) (ht : t ≠ 0)
    (h₀ : t ≤ 4200000000) (hu : 0 ≤ U) (h : ⌊U⌋₊ = t) :
    fee (offsets p) p U = Weights.component t p := by
  let S := Ico 1 (Nat.log p t+1)
  have eq (b : ℕ) : (p:ℝ)^b ≤ U ↔ b ≤ Nat.log p t := by
    rw [Nat.le_log_iff_pow_le hp.one_lt ht,← h,Nat.le_floor_iff hu,Nat.cast_pow]
  have hs : S ⊆ offsets p := Ico_subset_Ico le_rfl (Nat.succ_le_succ (Nat.log_mono_right h₀))
  have he : ∀ b ∈ offsets p, b ∉ S → shiftFee p b * high p b U = 0 := by
    intro b hb h'
    rw [high,if_neg (fun hu => h' (mem_Ico.mpr
      ⟨(mem_Ico.mp hb).1,Nat.lt_succ_of_le ((eq b).mp hu)⟩)),mul_zero]
  rw [fee,← sum_subset hs he]
  apply sum_congr rfl
  intro b hb
  rw [high,if_pos ((eq b).mpr (Nat.le_of_lt_succ (mem_Ico.mp hb).2)),mul_one,
    shiftFee,Nat.cast_pow]

theorem both_fees {p : ℕ} (hp : p.Prime) :
    fee (offsets p) p (10000000 / (1/420)) + fee (offsets p) p (251/250 / (1/420)) =
    Weights.component 4200000000 p + Weights.component 421 p := by
  congr 1
  · exact fee_eq hp (by decide) le_rfl (by norm_num) ((Nat.floor_eq_iff (by norm_num)).mpr
      (by norm_num))
  · exact fee_eq hp (by decide) (by decide) (by norm_num) ((Nat.floor_eq_iff (by norm_num)).mpr
      (by norm_num))

lemma relevant {p b : ℕ} (hp : p.Prime) (hb : 0 < b) {z : ℝ} (hz : 1/420 ≤ z)
    (hh : (p:ℝ)^b * z ≤ 10000000) : b ∈ offsets p := by
  have h : (p:ℝ)^b * (1/420) ≤ 10000000 :=
    (mul_le_mul_of_nonneg_left hz (by positivity)).trans hh
  have hi : p^b ≤ 4200000000 := by exact_mod_cast (show (p:ℝ)^b ≤ 4200000000 by linarith)
  exact mem_Ico.mpr ⟨hb,Nat.lt_succ_of_le (Nat.le_log_of_pow_le hp.one_lt hi)⟩

end Kashihara.Spectral
#print axioms Kashihara.Spectral.both_fees
