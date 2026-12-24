import Bands
import LayerSums

/-!
# A parameter bound independent of the numerical table

The reserve in the d ≥ 39 argument allows very crude logarithmic
bounds. The archimedean partition can be arbitrary subject to order,
size and endpoint conditions.
-/
noncomputable section
namespace Kashihara.Tests
open Finset Real Kernel Charge Profile SieveLog

abbrev Partitions := (k : ℕ) → Bands (H k)

@[irreducible] def integrated := ∑ i ∈ layers, K (freq i) * length i

@[irreducible] def charge (b : Partitions) :=
  integrated + ∑ k ∈ units, (b k).charge

@[irreducible] def massSum := ∑ i ∈ layers, length i

@[irreducible] def moment := ∑ i ∈ layers, (freq i:ℝ) * length i

lemma sum_over (f : Layer → ℝ) :
    ∑ i ∈ layers, f i = f none + ∑ k ∈ units, ∑ l ∈ range 5000000, f (some (k,l)) := by
  have hinj : Function.Injective (some : ℕ × ℕ → Layer) := by
    intro _ _ h
    exact Option.some.inj h
  rw [layers,sum_insert (by simp),sum_image hinj.injOn,sum_product]

lemma length_pos (i : Layer) (hi : i ∈ layers) : 0 < length i := by
  obtain ⟨h₁,h₂,_⟩ := valid i hi
  rw [length,mass_eval h₁ h₂,width]
  exact div_pos (by positivity) (by nlinarith)

theorem mass_le : massSum ≤ 930 := by
  have h := sum_le_sum (s:=units) fun k hk => (layer_sum k 5000000 hk (by decide)).1
  rw [sum_sub_distrib,sum_add_distrib,sum_const,sum_const,count] at h
  simp only [nsmul_eq_mul,Nat.cast_ofNat] at h
  have e : length none ≤ 1 := by
    rw [length,mass_eval (valid none (by simp [layers])).1
      (valid none (by simp [layers])).2.1]
    norm_num [center,half,width]
  rw [massSum,sum_over]
  linarith [H_sum]

theorem moment_le : moment ≤ 1104 := by
  have h := sum_le_sum (s:=units) fun k hk => (layer_sum k 5000000 hk (by decide)).2
  rw [sum_const,count,nsmul_eq_mul] at h
  have t := log_base (by norm_num : (0:ℝ) < 5000000) (m:=23) (by norm_num)
  rw [moment,sum_over]
  simp only [freq,Nat.cast_zero,Nat.cast_ofNat,zero_mul,zero_add] at *
  linarith

theorem B_bound : 0 ≤ B ∧ B ≤ 1569 := by
  rw [B]
  constructor
  · exact sum_nonneg fun i hi => mul_nonneg
      (div_nonneg (sub_nonneg.mpr (valid i hi).2.2) (by norm_num)) (length_pos i hi).le
  · have h (i : Layer) (hi : i ∈ layers) :
        (center i - beta i)/2 ≤ (freq i:ℝ)+1/2 := by
      cases i with
      | none => norm_num [center,beta,freq]
      | some v =>
        obtain ⟨k,l⟩ := v
        have t := (valid (some (k,l)) hi).1
        simp only [center,beta,freq,half] at *
        linarith
    have t := sum_le_sum (s:=layers)
      fun i hi => mul_le_mul_of_nonneg_right (h i hi) (length_pos i hi).le
    simp only [add_mul,sum_add_distrib,← mul_sum] at t
    apply t.trans
    rw [← moment,← massSum]
    linarith [mass_le,moment_le]

theorem K_bound : integrated ≤ 18129 := by
  have t := sum_le_sum (s:=layers) fun i hi =>
    mul_le_mul_of_nonneg_right (K_le (freq i)) (length_pos i hi).le
  simp only [add_mul,mul_assoc,sum_add_distrib,← mul_sum] at t
  rw [integrated]
  apply t.trans
  rw [← moment,← massSum]
  linarith [mass_le,moment_le]

theorem charge_bound (b : Partitions) : charge b ≤ 165256 := by
  have t := sum_le_sum (s:=units) fun k hk => (b k).bound (H_pos hk).le
  rw [← mul_sum] at t
  unfold charge
  linarith [H_sum,K_bound]

theorem budget (b : Partitions) : cost (charge b)/X ≤ 30000000 := by
  have h := (le_div_iff₀ X_pos).mp slope
  have u := (div_le_iff₀ X_pos).mp slope_upper
  have t := mul_le_mul_of_nonneg_right small_log.2 (show 0 ≤ 2*S+B by
    linarith [X_pos,B_bound.1])
  have v := mul_le_mul_of_nonneg_left small_log.1 B_bound.1
  rw [div_le_iff₀ X_pos,cost]
  have hx : X = 500/62499 := by norm_num [X,width]
  linarith [B_bound.2,charge_bound b]

end Kashihara.Tests
#print axioms Kashihara.Tests.mass_le
#print axioms Kashihara.Tests.moment_le
#print axioms Kashihara.Tests.B_bound
#print axioms Kashihara.Tests.budget
