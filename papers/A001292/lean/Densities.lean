import Unfolding
import Masses

/-!
# Two masses and isolated outputs at each base frequency

The factor du/u² is included in every density. Conjugate pairs
are represented once, since only one normalized mean is required.
-/
noncomputable section
namespace Kashihara.Spectral
open scoped Classical
open Finset Real Tests MeasureTheory intervalIntegral

def density (p s : ℕ) (u : ℝ) := (step p s)⁻¹ / u^2
def count (p q : ℕ) (u : ℝ) := ∑ i ∈ layers, factor q i * pack p i (fun _ => 1) u
def combined (p : ℕ) (F : Layer → ℝ → ℝ) (u : ℝ) := ∑ i ∈ layers, pack p i (F i) u

variable {p : ℕ} (hp : p.Prime) {F : Layer → ℝ → ℝ}
include hp

lemma density_nonneg (s : ℕ) (u : ℝ) : 0 ≤ density p s u :=
  div_nonneg (inv_nonneg.mpr (step_pos hp s).le) (sq_nonneg _)

lemma slice_eq (s : ℕ) (i : Layer) (f : ℝ → ℝ) (u : ℝ) :
    slice p s i f u = if step p s * u ∈ window i then
      density p s u * f (step p s * u) else 0 := by
  unfold slice supported Set.indicator density
  by_cases h : step p s * u ∈ window i
  · have hs := step_pos hp s
    rw [if_pos h,if_pos h]
    by_cases hu : u = 0
    · simp [hu]
    field_simp
  · rw [if_neg h,if_neg h,mul_zero]

lemma count_int (q : ℕ) : IntervalIntegrable (count p q) volume 1 p :=
  intval_sum (f:=fun i u => factor q i * pack p i (fun _ => 1) u)
    (fun _ hi => (pack_int hp hi continuous_const).const_mul _)

theorem count_integral (q : ℕ) : (∫ u in (1:ℝ)..p, count p q u) = R q := by
  unfold count
  rw [integral_finsetSum (f:=fun i u => factor q i * pack p i (fun _ => 1) u)
    (fun _ hi => (pack_int hp hi continuous_const).const_mul _),factor_sum]
  apply sum_congr rfl
  intro i hi
  rw [intervalIntegral.integral_const_mul,unpack hp hi continuous_const]
  rfl

lemma combined_int (h : ∀ i ∈ layers, Continuous (F i)) :
    IntervalIntegrable (combined p F) volume 1 p :=
  intval_sum (f:=fun i => pack p i (F i)) (fun i hi => pack_int hp hi (h i hi))

theorem combined_integral (h : ∀ i ∈ layers, Continuous (F i)) :
    (∫ u in (1:ℝ)..p, combined p F u) =
      ∑ i ∈ layers, ∫ z in (lo i)..(hi i), F i z/z^2 := by
  unfold combined
  rw [integral_finsetSum (f:=fun i => pack p i (F i))
    (fun i hi => pack_int hp hi (h i hi))]
  exact sum_congr rfl (fun i hi => unpack hp hi (h i hi))

lemma combine_eq (F : Layer → ℝ → ℝ) (D u : ℝ) :
    combined p F u + D/2 * count p 2 u =
    ∑ i ∈ layers, ∑ s ∈ range 33, if step p s*u ∈ window i then
      density p s u * (F i (step p s*u) + (if i = none then 3/2 else 1/2)*D)
      else 0 := by
  unfold combined count
  rw [mul_sum,← sum_add_distrib]
  refine sum_congr rfl fun i hi => ?_
  unfold pack
  rw [mul_sum,mul_sum,← sum_add_distrib]
  refine sum_congr rfl fun s _ => ?_
  rw [slice_eq hp,slice_eq hp,factor]
  split_ifs <;> ring

end Kashihara.Spectral
#print axioms Kashihara.Spectral.count_integral
#print axioms Kashihara.Spectral.combined_integral
