import Readings

/-!
# Integrating over the base frequency

Write z = p^s u, with 1 < u ≤ p. Only -9 ≤ s ≤ 23 can meet any
of the tests. The density, including du/u², of one reading f(z)
is p^s * f(z)/z². Summing the integrals over the 33 possible
shifts recovers exactly the integral on the supporting interval.
-/
noncomputable section
namespace Kashihara.Spectral
open Tests Real Finset MeasureTheory intervalIntegral

def lo (i : Layer) := center i - half i
def hi (i : Layer) := center i + half i
def window (i : Layer) := Set.Ioc (lo i) (hi i)

lemma endpoints (i : Layer) (h : i ∈ layers) :
    1/420 ≤ lo i ∧ lo i < hi i ∧ hi i ≤ 10000000 ∧ (i = none → hi i ≤ 251/250) := by
  have hv := (valid i h).1
  cases i with
  | none => norm_num [lo,hi,center,half]
  | some v =>
    obtain ⟨k,l⟩ := v
    simp only [layers,mem_insert,reduceCtorEq,false_or,mem_image,Option.some.injEq,
      exists_eq_right,mem_product,units,mem_filter,mem_range] at h
    have hk : (1:ℝ) ≤ k := by exact_mod_cast h.1.2.1
    have h₀ : (0:ℝ) ≤ l := Nat.cast_nonneg l
    have hl : (l:ℝ) ≤ 4999999 := by exact_mod_cast (show l ≤ 4999999 by omega)
    simp only [lo,hi,center,half,reduceCtorEq,false_implies,and_true] at hv ⊢
    exact ⟨by linarith,by linarith,by linarith⟩

def step (p : ℕ) (s : ℕ) : ℝ := (p:ℝ)^s/(p:ℝ)^9

variable {p : ℕ} (hp : p.Prime)
include hp

lemma step_pos (s : ℕ) : 0 < step p s := by
  have := hp.pos
  unfold step
  positivity

omit hp in
lemma step_next (s : ℕ) : step p (s+1) = step p s*p := by
  unfold step
  rw [pow_succ]
  ring

lemma base : (1:ℝ) ≤ p := by exact_mod_cast hp.one_le

lemma span (i : Layer) (h : i ∈ layers) :
    step p 0 ≤ lo i ∧ hi i ≤ step p 33 := by
  have hp' : (2:ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hp₀ : (0:ℝ) < p := Nat.cast_pos.mpr hp.pos
  have ht := endpoints i h
  constructor
  · apply le_trans _ ht.1
    rw [step,pow_zero]
    exact one_div_le_one_div_of_le (by norm_num) ((show (420:ℝ) ≤ 2^9 by norm_num).trans
      (pow_le_pow_left₀ (by norm_num) hp' 9))
  · apply ht.2.2.1.trans
    rw [step,show 33 = 24+9 by rfl,pow_add,mul_div_cancel_right₀ _ (by positivity)]
    exact (show (10000000:ℝ) ≤ 2^24 by norm_num).trans (pow_le_pow_left₀ (by norm_num) hp' 24)

omit hp
def supported (i : Layer) (f : ℝ → ℝ) := (window i).indicator fun z => f z / z^2

def slice (p : ℕ) (s : ℕ) (i : Layer) (f : ℝ → ℝ) (u : ℝ) :=
  step p s * supported i f (step p s * u)

def pack (p : ℕ) (i : Layer) (f : ℝ → ℝ) (u : ℝ) :=
  ∑ s ∈ range 33, slice p s i f u

lemma integrable {i : Layer} (h : i ∈ layers) {f : ℝ → ℝ} (hf : Continuous f) :
    Integrable (supported i f) := by
  have he := endpoints i h
  rw [supported,window,integrable_indicator_iff measurableSet_Ioc]
  apply (intervalIntegrable_iff_integrableOn_Ioc_of_le he.2.1.le).mp
  exact weighted (valid i h).1 (valid i h).2.1 f hf

lemma intval_sum {α : Type*} {a b : ℝ} {I : Finset α} {f : α → ℝ → ℝ}
    (h : ∀ i ∈ I, IntervalIntegrable (f i) volume a b) :
    IntervalIntegrable (fun x => ∑ i ∈ I, f i x) volume a b := by
  simpa only [← Finset.sum_apply] using IntervalIntegrable.sum I h

include hp
lemma slice_int {i : Layer} (h : i ∈ layers) {f : ℝ → ℝ} (hf : Continuous f) (s : ℕ) :
    IntervalIntegrable (slice p s i f) volume 1 p := by
  have hs := step_pos hp s
  have t : IntervalIntegrable (supported i f) volume (step p s * 1) (step p s*p) :=
    (integrable h hf).intervalIntegrable
  have e := (t.comp_mul_left (c:=step p s)).const_mul (step p s)
  rw [mul_div_cancel_left₀ _ hs.ne',mul_div_cancel_left₀ _ hs.ne'] at e
  exact e

lemma pack_int {i : Layer} (h : i ∈ layers) {f : ℝ → ℝ} (hf : Continuous f) :
    IntervalIntegrable (pack p i f) volume 1 p :=
  intval_sum (fun s _ => slice_int hp h hf s)

theorem unpack {i : Layer} (h : i ∈ layers) {f : ℝ → ℝ} (hf : Continuous f) :
    (∫ u in (1:ℝ)..p, pack p i f u) = ∫ z in (lo i)..(hi i), f z / z^2 := by
  have hs (s : ℕ) : (∫ u in (1:ℝ)..p, slice p s i f u) =
      ∫ z in (step p s)..(step p (s+1)), supported i f z := by
    unfold slice
    rw [intervalIntegral.integral_const_mul,integral_comp_mul_left _ (step_pos hp s).ne',
      smul_eq_mul,step_next,mul_one,mul_inv_cancel_left₀ (step_pos hp s).ne']
  unfold pack
  rw [integral_finsetSum (f:=fun s => slice p s i f) (fun s _ => slice_int hp h hf s)]
  have ht := integrable h hf
  simp_rw [hs]
  rw [sum_integral_adjacent_intervals (a:=step p) (f:=supported i f)
    (fun _ _ => ht.intervalIntegrable)]
  obtain ⟨ha,hb⟩ := span hp i h
  have hc := (endpoints i h).2.1.le
  rw [integral_of_le (ha.trans (hc.trans hb)),integral_of_le hc,supported,window,
    setIntegral_indicator measurableSet_Ioc,Set.inter_eq_self_of_subset_right
      (Set.Ioc_subset_Ioc ha hb)]

end Kashihara.Spectral
#print axioms Kashihara.Spectral.unpack
