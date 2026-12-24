import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Difference and sum kernels on disjoint intervals

For an interval of length a the interaction with intervals to its
right is a sum of disjoint increments of the same increasing
function. A single affine majorant bounds the full row, uniformly
even when the intervals almost touch.
-/
noncomputable section
namespace Kashihara.Kernel
open Finset Real

def F (x : ℝ) := x * log x

def mix (a b : ℝ) := F (a+b) - F a - F b

@[simp] lemma mix_zero (a : ℝ) : mix a 0 = 0 := by simp [mix,F]

lemma mono {a : ℝ} (ha : 0 ≤ a) : MonotoneOn (mix a) (Set.Ici 0) := by
  apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Ici _)
    (f' := fun x => log (a+x) - log x)
  · unfold mix F
    fun_prop
  · intro x hx
    rw [interior_Ici,Set.mem_Ioi] at hx
    have ht : HasDerivAt (fun x : ℝ => a+x) 1 x := (hasDerivAt_id' x).const_add a
    have h := ((hasDerivAt_mul_log (show a+x ≠ 0 by positivity)).comp x ht).sub_const
      (a * log a) |>.sub (hasDerivAt_mul_log hx.ne')
    simpa [mix,F,Function.comp_def] using! h.hasDerivWithinAt (s:=interior (Set.Ici 0))
  · intro x hx
    rw [interior_Ici,Set.mem_Ioi] at hx
    exact sub_nonneg.mpr (log_le_log hx (by linarith))

lemma log_weight {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    a * (log b - log a) ≤ b - a := by
  have h := log_le_sub_one_of_pos (div_pos hb ha)
  rw [log_div hb.ne' ha.ne'] at h
  rw [mul_comm, ← le_div_iff₀ ha]
  rw [sub_div,div_self ha.ne']
  exact h

lemma mix_bound {a b : ℝ} (ha : 0 < a) (hb : 0 ≤ b) :
    mix a b ≤ a * (1 + log (a+b) - log a) := by
  rcases hb.eq_or_lt with hb|hb
  · rw [← hb,mix_zero,add_zero]
    linarith
  · unfold mix F
    linarith [log_weight hb (add_pos ha hb)]

lemma log_base {a : ℝ} (ha : 0 < a) {m : ℕ} (h : a ≤ 2^m) : log a ≤ m := by
  have h₁ := log_le_log ha h
  rw [log_pow] at h₁
  have h₂ : log 2 ≤ 1 := by linarith [log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2)]
  exact h₁.trans (by simpa using mul_le_mul_of_nonneg_left h₂ (Nat.cast_nonneg (α:=ℝ) m))

def major (H a : ℝ) := 25*a + H/10000000

lemma majorize {H a b : ℝ} (ha : 0 < a) (hb : 0 ≤ b) (h : a+b ≤ 2*H) :
    mix a b ≤ major H a := by
  have hH : 0 < H := by linarith
  have h₁ := log_le_log (by positivity) h
  have h₂ := log_weight ha (by positivity : 0 < H/10000000)
  have h₃ := log_base (by norm_num : (0:ℝ) < 20000000) (m:=25) (by norm_num)
  rw [show (2*H:ℝ) = 20000000 * (H/10000000) by ring,
    log_mul (by norm_num) (by positivity)] at h₁
  norm_num only [Nat.cast_ofNat] at h₃
  apply (mix_bound ha hb).trans
  unfold major
  linarith [mul_le_mul_of_nonneg_left (show log (a+b) ≤ 25 + log (H/10000000) by linarith) ha.le]

/-- A sum of disjoint ordered increments of a monotone function. -/
lemma gaps (s : Finset ℕ) (L U f : ℕ → ℝ) (B : ℝ) (g : ℝ → ℝ)
    (hg : MonotoneOn g (Set.Ici 0)) (hz : g 0 = 0)
    (hl : ∀ i ∈ s, 0 ≤ L i) (hw : ∀ i ∈ s, L i ≤ U i)
    (hs : ∀ i ∈ s, ∀ j ∈ s, i < j → U i ≤ L j)
    (hf : ∀ i ∈ s, f i ≤ g (U i) - g (L i)) (hb : 0 ≤ B) (hu : ∀ i ∈ s, U i ≤ B) :
    ∑ i ∈ s, f i ≤ g B := by
  induction s using induction_on_max generalizing B with
  | empty =>
    rw [sum_empty,← hz]
    exact hg (Set.mem_Ici.mpr le_rfl) hb hb
  | insert i s hi ih =>
    have hi' : i ∈ insert i s := mem_insert_self _ _
    have sub : s ⊆ insert i s := subset_insert _ _
    have h₀ := hl i hi'
    have h₁ := hw i hi'
    have h₂ := hu i hi'
    have t := ih (L i) (fun j hj => hl j (sub hj)) (fun j hj => hw j (sub hj))
      (fun j hj k hk => hs j (sub hj) k (sub hk)) (fun j hj => hf j (sub hj)) h₀
      (fun j hj => hs j (sub hj) i hi' (hi j hj))
    rw [sum_insert (fun h => lt_irrefl _ (hi i h))]
    linarith [hf i hi',hg (h₀.trans h₁) hb h₂]

def Γ := Real.eulerMascheroniConstant + log (2 * π)

lemma gamma_nonneg : 0 ≤ Γ := by
  have h : 1 ≤ 2 * π := by linarith [Real.pi_gt_three]
  unfold Γ
  linarith [one_half_lt_eulerMascheroniConstant,log_nonneg h]

end Kashihara.Kernel
#print axioms Kashihara.Kernel.gaps
#print axioms Kashihara.Kernel.majorize
