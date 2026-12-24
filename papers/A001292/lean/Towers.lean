import Linking
import Coupled

/-!
# Integrating the three sums at one place and assembling the test

All raw densities here include the normalization by 2d and u².
The mathematical inputs are the presentation of the groups by
matrices and the local data of the uniformizers. The integral
inequalities are now consequences.
-/
noncomputable section
namespace Kashihara.Spectral
open Tests Finset Real MeasureTheory intervalIntegral

variable {w : Weights}

structure Towers (b : Rows w) where
  d : ℕ
  pos : 0 < d
  big : ℕ → ℝ
  small : ℕ → ℝ
  discSum : w.avg small = Charge.disc
  V : ℕ → ℝ → ℝ
  same : ℕ → ℝ → ℝ
  later : ℕ → ℝ → ℝ
  volInt : ∀ v ∈ w.V, IntervalIntegrable (V v) volume 1 (w.p v)
  sameInt : ∀ v ∈ w.V, IntervalIntegrable (same v) volume 1 (w.p v)
  laterInt : ∀ v ∈ w.V, IntervalIntegrable (later v) volume 1 (w.p v)
  groups : ∀ v ∈ w.V, ∀ u ∈ Set.Ioo (1:ℝ) (w.p v),
    ∃ x : Groups d (w.p v) u (big v-small v) b v, x.price = V v u
  contacts : ∀ v ∈ w.V, ∀ u ∈ Set.Ioo (1:ℝ) (w.p v),
    ∃ a : Contacts d (w.p v) u (big v), a.equalSum = same v u ∧ a.laterSum = later v u

namespace Towers
variable {b : Rows w} (a : Towers b) {v : ℕ}

theorem isolated (hv : v ∈ w.V) :
    b.allSites v + (a.big v-a.small v)/2 * R 2 ≤ ∫ u in (1:ℝ)..(w.p v), a.V v u := by
  have hp := w.prime v hv
  have he (i : Layer) (_ : i ∈ layers) : Continuous (b.eval v i) := continuous_signal _ _ _ _
  have hf := combined_int hp he
  have hg := (count_int hp 2).const_mul ((a.big v-a.small v)/2)
  have t := integral_mono_on_of_le_Ioo (base hp) (hf.add hg) (a.volInt v hv) (fun u hu => by
    obtain ⟨x,hx⟩ := a.groups v hv u hu
    rw [← hx]
    exact x.bound hp a.pos)
  rw [intervalIntegral.integral_add hf hg,combined_integral hp he,
    intervalIntegral.integral_const_mul,count_integral hp] at t
  exact t

theorem aligned (hv : v ∈ w.V) :
    (∫ u in (1:ℝ)..(w.p v), a.same v u) ≤ a.big v * R 2 := by
  have hp := w.prime v hv
  have t := integral_mono_on_of_le_Ioo (base hp) (a.sameInt v hv)
    ((count_int hp 2).const_mul (a.big v)) (fun u hu => by
      obtain ⟨c,hc,_⟩ := a.contacts v hv u hu
      rw [← hc]
      exact c.equal_bound hp a.pos)
  rwa [intervalIntegral.integral_const_mul,count_integral hp] at t

theorem shifted (hv : v ∈ w.V) :
    (∫ u in (1:ℝ)..(w.p v), a.later v u) ≤ R 1 * w.extra v := by
  have hp := w.prime v hv
  have t := integral_mono_on_of_le_Ioo (base hp) (a.laterInt v hv)
    ((count_int hp 1).mul_const (w.extra v)) (fun u hu => by
      obtain ⟨c,_,hc⟩ := a.contacts v hv u hu
      rw [← hc]
      exact c.later_bound hp a.pos)
  rwa [intervalIntegral.integral_mul_const,count_integral hp] at t

def terms : Volumes w b.allSites where
  V v := ∫ u in (1:ℝ)..(w.p v), a.V v u
  same v := ∫ u in (1:ℝ)..(w.p v), a.same v u
  later v := ∫ u in (1:ℝ)..(w.p v), a.later v u
  big := a.big
  small := a.small
  discSum := a.discSum
  isolated _ := a.isolated
  aligned _ := a.aligned
  shifted _ := a.shifted

end Towers
end Kashihara.Spectral
#print axioms Kashihara.Spectral.Towers.isolated
#print axioms Kashihara.Spectral.Towers.aligned
#print axioms Kashihara.Spectral.Towers.shifted
#print axioms Kashihara.Spectral.Towers.terms
