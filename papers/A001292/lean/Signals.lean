import Transfer

/-!
# Integrating the two isolated readings

On the extra layer use the second reading only. It is the difference
between the two-layer minimum and the first reading on that interval.
This permits a uniform estimate and subtracts the loss exactly once.
-/
noncomputable section
namespace Kashihara.Spectral
open Real Tests Profile MeasureTheory intervalIntegral

def degree (i : Layer) := 840 * (center i - beta i)/2

def signal (i : Layer) (w c t u : ℝ) :=
  if i = none then Joint.second (u*w) c (w-t) else Joint.first (u*w) c

def loss (i : Layer) (t : ℝ) := if i = none then t else 0

def reading (i : Layer) (w c t : ℝ) :=
  ∫ u in (center i-half i)..(center i+half i), signal i w c t u / u^2

lemma first_bound {w j r B L c : ℝ} (u : ℝ) (hw : 0 ≤ w)
    (hr : r ≤ B+L) (hc : j*w-L+r-B ≤ c) :
    min (u/2) (j-u/2)*w - B - L + r ≤ Joint.first (u*w) c := by
  rw [Joint.first,le_min_iff]
  constructor
  · linarith [mul_le_mul_of_nonneg_right (min_le_left (u/2) (j-u/2)) hw]
  · linarith [mul_le_mul_of_nonneg_right (min_le_right (u/2) (j-u/2)) hw]

lemma second_bound {w c t : ℝ} (u : ℝ) (hw : 0 ≤ w) (hc : w ≤ c) (ht : 0 ≤ t) :
    min (u/2) (1-u/2)*w - t ≤ Joint.second (u*w) c (w-t) := by
  have h := first_bound (c:=c) (r:=0) (B:=0) (L:=0) (j:=1) u hw (by norm_num) (by linarith)
  have hu : Joint.first (u*w) c ≤ u*w/2 := min_le_left _ _
  rw [Joint.second,le_min_iff]
  constructor
  · linarith
  · linarith [mul_le_mul_of_nonneg_right (min_le_right (u/2) (1-u/2)) hw]

lemma lower {i : Layer} {w c r t B L : ℝ} (u : ℝ)
    (hw : 0 ≤ w) (ht : 0 ≤ t) (hr : r ≤ B+L)
    (hc : center i*w-L+r-B ≤ c) (he : i = none → w ≤ c) :
    min (u/2) (center i-u/2)*w + (r-B-L-loss i t) ≤ signal i w c t u := by
  by_cases h : i = none
  · specialize he h
    simp only [h,center,loss,signal,if_true]
    linarith [second_bound u hw he ht]
  · simp only [signal,h,if_false,loss]
    linarith [first_bound u hw hr hc]

lemma continuous_signal (i : Layer) (w c t : ℝ) : Continuous (signal i w c t) := by
  unfold signal Joint.second Joint.first
  by_cases h : i = none <;> simp only [h,↓reduceIte] <;> fun_prop

lemma weighted {j a : ℝ} (ha : 0 < a) (hj : a < j) (f : ℝ → ℝ) (hf : Continuous f) :
    IntervalIntegrable (fun u => f u / u^2) volume (j-a) (j+a) := by
  apply ContinuousOn.intervalIntegrable
  rw [Set.uIcc_of_le (by linarith)]
  exact hf.continuousOn.div (continuousOn_id.pow 2) fun x hx =>
    pow_ne_zero _ ((sub_pos.mpr hj).trans_le hx.1).ne'

theorem read_le {i : Layer} {w c r t B L : ℝ} (hi : i ∈ layers)
    (hw : 0 ≤ w) (ht : 0 ≤ t) (hr : r ≤ B+L)
    (hc : center i*w-L+r-B ≤ c) (he : i = none → w ≤ c) :
    gain (center i) (half i)*w + length i*(r-B-L-loss i t) ≤ reading i w c t := by
  obtain ⟨ha,hj,_⟩ := valid i hi
  have hu : center i-half i ≤ center i+half i := by linarith
  have a := triangle_integrable (j:=center i) (sub_pos.mpr hj) hu
  have b := weighted ha hj (fun _ => 1) continuous_const
  have h := integral_mono_on hu ((a.mul_const w).add (b.mul_const (r-B-L-loss i t)))
    (weighted ha hj _ (continuous_signal i w c t)) (fun u _ => by
      apply le_trans (le_of_eq ?_) (div_le_div_of_nonneg_right (lower u hw ht hr hc he) (sq_nonneg u))
      unfold triangle
      ring)
  rw [integral_add (a.mul_const w) (b.mul_const _),intervalIntegral.integral_mul_const,
    intervalIntegral.integral_mul_const] at h
  exact h

end Kashihara.Spectral
#print axioms Kashihara.Spectral.second_bound
#print axioms Kashihara.Spectral.read_le
