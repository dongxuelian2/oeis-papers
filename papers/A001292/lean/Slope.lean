import Dyadic

/-!
# A kernel-checked estimate for the last row

The finite sieve combines 480 million contributions into a short
sum of logarithms of rational numbers.
-/
noncomputable section
namespace Kashihara.Tests
open Real Finset Profile SieveLog

lemma first (i l : ℕ) :
    score (center (some (i,l))) (beta (some (i,l))) (half (some (i,l))) =
      -term i l / 4 := by
  simp only [score,center,beta,half,term,sub_self,zero_mul,zero_sub]

lemma value :
    S = (((1-2/840-1/250)*X - log (1-(1/250)^2)) -
      (D 5000000 + 96*log 2)) / 4 := by
  have hinj : Function.Injective (some : ℕ × ℕ → Layer) := by
    intro _ _ h
    exact Option.some.inj h
  rw [S,layers,sum_insert (by simp),sum_image hinj.injOn,sum_product,count]
  simp only [first,← sum_div,sum_neg_distrib,Nat.cast_ofNat]
  rw [D,score,center,beta,half,one_pow,div_one,X]
  ring

theorem slope : 0.2488 ≤ S/X := by
  have h := (truncation 5000000 (by decide)).2
  have l := log_le_sub_one_of_pos (by norm_num : 0 < (1:ℝ)-(1/250)^2)
  rw [le_div_iff₀ X_pos,value]
  norm_num [X,width] at h l ⊢
  linarith

theorem slope_upper : S/X ≤ 0.25 := by
  have h := (truncation 5000000 (by decide)).1
  have l := log_le_sub_one_of_pos (by norm_num : 0 < ((1:ℝ)-(1/250)^2)⁻¹)
  rw [log_inv] at l
  rw [div_le_iff₀ X_pos,value]
  norm_num [X,width] at h l ⊢
  linarith

end Kashihara.Tests
#print axioms Kashihara.Tests.value
#print axioms Kashihara.Tests.slope
#print axioms Kashihara.Tests.slope_upper
