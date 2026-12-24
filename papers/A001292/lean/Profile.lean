import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Criterion

noncomputable section
namespace Kashihara.Profile
open Real Set Finset MeasureTheory intervalIntegral

/-!
# Frequency integrals for the layers of the Padé tests

Each first layer has center j and half-width a = β. The extra second
layer has j = 1 and a = η, with the same mark as its first layer.
We integrate against du / u^2, and keep the constant coefficient of
the mark height separate from the logarithmic gain.
-/

def mass (j a : ℝ) : ℝ := ∫ u in (j-a)..(j+a), 1/u^2

def triangle (j u : ℝ) : ℝ := min (u/2) (j-u/2) / u^2

def gain (j a : ℝ) : ℝ := ∫ u in (j-a)..(j+a), triangle j u

def width (j a : ℝ) : ℝ := 2*a/(j^2-a^2)

def score (j b a : ℝ) : ℝ :=
  ((b-a)*width j a - Real.log (1 - a^2/j^2))/4

theorem mass_eval {j a : ℝ} (ha : 0 < a) (hj : a < j) :
    mass j a = width j a := by
  have hu : 0 < j - a := sub_pos.mpr hj
  have hx (x : ℝ) (h : x ∈ Set.uIcc (j-a) (j+a)) : 0 < x := by
    rw [Set.uIcc_of_le (by linarith)] at h
    exact hu.trans_le h.1
  have hcont : ContinuousOn (fun x : ℝ => 1/x^2) (Set.uIcc (j-a) (j+a)) :=
    continuousOn_const.div (continuousOn_id.pow 2) fun x h => pow_ne_zero 2 (hx x h).ne'
  unfold mass
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f:=fun x => -x⁻¹) _
    hcont.intervalIntegrable]
  · have ht : 0 < j + a := by linarith
    unfold width
    rw [sq_sub_sq]
    field_simp
    ring
  · intro x h
    exact (hasDerivAt_inv (hx x h).ne').neg.congr_deriv (by simp [one_div])

theorem triangle_integrable {j l h : ℝ} (hl : 0 < l) (hu : l ≤ h) :
    IntervalIntegrable (triangle j) volume l h := by
  apply ContinuousOn.intervalIntegrable
  rw [Set.uIcc_of_le hu]
  have hc : Continuous fun x : ℝ => min (x/2) (j-x/2) :=
    (continuous_id.div_const _).min (continuous_const.sub (continuous_id.div_const _))
  exact hc.continuousOn.div (continuousOn_id.pow 2)
    (fun x hx => pow_ne_zero 2 (hl.trans_le hx.1).ne')

theorem gain_eval {j b a : ℝ} (ha : 0 < a) (hj : a < j) :
    gain j a = 2 * score j b a + (j-b)/2 * width j a := by
  have hu : 0 < j - a := sub_pos.mpr hj
  have hp : 0 < j := ha.trans hj
  have ht : 0 < j + a := by linarith
  have hl := triangle_integrable (j:=j) hu (show j-a ≤ j by linarith)
  have hr := triangle_integrable (j:=j) hp (show j ≤ j+a by linarith)
  have L : (∫ u in (j-a)..j, triangle j u) =
      Real.log j / 2 - Real.log (j-a) / 2 := by
    apply integral_eq_sub_of_hasDerivAt (f := fun u => Real.log u / 2) _ hl
    intro x hx
    rw [Set.uIcc_of_le (by linarith)] at hx
    have hx' := hu.trans_le hx.1
    apply ((Real.hasDerivAt_log hx'.ne').div_const 2).congr_deriv
    rw [triangle, min_eq_left (by linarith [hx.2])]
    field_simp
  have R : (∫ u in j..(j+a), triangle j u) =
      (-Real.log (j+a)/2 - j*(j+a)⁻¹) - (-Real.log j/2 - j*j⁻¹) := by
    apply integral_eq_sub_of_hasDerivAt (f := fun u => -Real.log u/2 - j*u⁻¹) _ hr
    intro x hx
    rw [Set.uIcc_of_le (by linarith)] at hx
    have hx' := hp.trans_le hx.1
    apply (((Real.hasDerivAt_log hx'.ne').neg.div_const 2).sub
      ((hasDerivAt_inv hx'.ne').const_mul j)).congr_deriv
    rw [triangle, min_eq_right (by linarith [hx.1])]
    field_simp
    ring
  have logeq : Real.log (1-a^2/j^2) =
      Real.log (j+a) + Real.log (j-a) - 2*Real.log j := by
    rw [show 1-a^2/j^2 = (j+a)*(j-a)/j^2 by field_simp; ring,
      Real.log_div (mul_pos ht hu).ne' (pow_ne_zero _ hp.ne'),
      Real.log_mul ht.ne' hu.ne', Real.log_pow]
    norm_num
  rw [gain, ← integral_add_adjacent_intervals hl hr, L, R, score, logeq,
    width, sq_sub_sq]
  field_simp
  ring


theorem first_layer {j b : ℝ} (hb : 0 < b) (hj : b < j) :
    score j b b = -Real.log (1 - b^2/j^2) / 4 ∧
    gain j b = -Real.log (1 - b^2/j^2) / 2 + (j-b)/2 * mass j b := by
  rw [gain_eval hb hj, mass_eval hb hj]
  simp only [score, sub_self, zero_mul, zero_sub]
  exact ⟨True.intro, by ring⟩

/-- The slope equality for any finite collection of intervals, including
overlapping extra layers. The flag fee per conjugate pair is log 2 / 2. -/
theorem profile_sum {ι : Type*} (T : Finset ι) (j b a : ι → ℝ)
    (M : ℝ) (ha : ∀ i ∈ T, 0 < a i) (hj : ∀ i ∈ T, a i < j i) :
    (∑ i ∈ T, gain (j i) (a i)) - M*Real.log 2/2 =
      2 * ((∑ i ∈ T, score (j i) (b i) (a i)) - M*Real.log 2/4) +
        ∑ i ∈ T, (j i - b i)/2 * mass (j i) (a i) := by
  have h (i) (hi : i ∈ T) : gain (j i) (a i) =
      2 * score (j i) (b i) (a i) + (j i - b i)/2 * mass (j i) (a i) := by
    rw [mass_eval (ha i hi) (hj i hi), gain_eval (ha i hi) (hj i hi)]
  rw [sum_congr rfl h, sum_add_distrib, ← mul_sum]
  ring

/-- Recover the scalar inequality for one root from the preprint input
after inserting the local and height bounds, before evaluating integrals.
Here M is the number of conjugate pairs and R = n / b₀. -/
theorem deduction {ι : Type*} (T : Finset ι) (j b a : ι → ℝ)
    (M : ℝ) (ha : ∀ i ∈ T, 0 < a i) (hj : ∀ i ∈ T, a i < j i)
    (hb : ∀ i ∈ T, b i ≤ j i)
    (S B n R b₀ W h hU X loss C : ℝ)
    (ds : S = (∑ i ∈ T, score (j i) (b i) (a i)) - M * Real.log 2 / 4)
    (db : B = ∑ i ∈ T, (j i - b i)/2 * mass (j i) (a i))
    (hs : 0 ≤ S) (hR : 0 < R) (hb₀ : 0 ≤ b₀) (hb₀' : b₀ ≤ 2)
    (hn : n = R*b₀) (hw : b₀*h/2 - Real.log n ≤ W)
    (hu : hU ≤ (h+3*Real.log 2)/(2*R))
    (analytic :
      (∑ i ∈ T, (gain (j i) (a i) * W -
        n * (j i - b i)/2 * mass (j i) (a i) * hU)) -
        X*loss - M*Real.log 2/2*W ≤ C) :
    b₀*S*h ≤ X*loss + (Real.log n*(2*S+B) + 3*B*Real.log 2 + C) := by
  have hB : 0 ≤ B := by
    rw [db]
    refine sum_nonneg fun i hi => mul_nonneg (by linarith [hb i hi]) ?_
    rw [mass_eval (ha i hi) (hj i hi), width, sq_sub_sq]
    have hz := ha i hi
    have hz' := hz.trans (hj i hi)
    have hz'' := sub_pos.mpr (hj i hi)
    positivity
  apply integrated hs hB hR (Real.log_nonneg (by norm_num)) hb₀ hb₀' hn hw hu
  have he := profile_sum T j b a M ha hj
  rw [← ds, ← db] at he
  have he' : (∑ i ∈ T, n * (j i - b i)/2 * mass (j i) (a i) * hU) =
      n * B * hU := by
    rw [db, mul_sum, sum_mul]
    exact sum_congr rfl (fun i _ => by ring)
  rw [sum_sub_distrib, he', ← sum_mul] at analytic
  linarith [congrArg (fun t => t * W) he]

/-- Sufficient half-mass inequality. The flag contact sum on one
line is at most hU + log 2 and the whole mark mass is at most n. -/
theorem stability {n h hU W : ℝ} (hn : 12 ≤ n) (hh : 8*n + 50 ≤ h)
    (hu : hU ≤ (h + 3 * Real.log 2) / n) (hw : h/2 - Real.log n ≤ W) :
    hU + Real.log 2 + n < W/2 := by
  have hp : 0 < n := by linarith
  have l2 : Real.log 2 ≤ 1 := by linarith [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2)]
  have ln := Real.log_le_sub_one_of_pos (show 0 < n/2 by positivity)
  rw [Real.log_div hp.ne' (by norm_num)] at ln
  have he : (h + 3 * Real.log 2) / n ≤ (h + 3)/12 := by
    apply (div_le_iff₀ hp).mpr
    linarith [mul_le_mul_of_nonneg_left hn (show 0 ≤ h + 3 by linarith)]
  linarith

end Kashihara.Profile
#print axioms Kashihara.Profile.stability
#print axioms Kashihara.Profile.gain_eval
#print axioms Kashihara.Profile.deduction
