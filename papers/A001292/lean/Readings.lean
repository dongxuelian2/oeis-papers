import Signals

/-!
# From local row norms and contacts to the integrated inequality

The finite log norm r of a homogeneous row can have either sign. Its
coefficient cancels between the isolated reading and the mark height.
The loss can vary with the place. Only the extra layer pays it.
-/
noncomputable section
namespace Kashihara.Spectral
open Real Finset Tests Charge Profile

def archPart (l : ℕ) := log 2/2 + log ((2*l).choose l)

structure Denoms (w : Weights) where
  nu : ℕ → ℕ → ℝ
  base : w.avg (nu 840) = log 840
  powers : ∀ p ∈ primes, w.avg (nu p) = log p

variable {w : Weights}

def Denoms.E (z : Denoms w) (l v : ℕ) :=
  (l:ℝ)*z.nu 840 v + ∑ p ∈ primes, (l.factorial.factorization p:ℝ)*z.nu p v

lemma Denoms.cost (z : Denoms w) (l : ℕ) : archPart l + w.avg (z.E l) = K l := by
  unfold E
  rw [w.add,w.scale,z.base,w.swap]
  have h (p : ℕ) (hp : p ∈ primes) :
      w.avg (fun v => (l.factorial.factorization p:ℝ)*z.nu p v) =
      (l.factorial.factorization p:ℝ)*log p := by
    rw [w.scale,z.powers p hp]
  rw [sum_congr rfl h,archPart,K]
  ring

/-- U∞ and Uv are the archimedean mean log-plus and the individual
finite log-plus values of the covering coordinate. c is a lower
bound for the evaluated contact. An infinite contact in a single
reading may be truncated consistently with det. In a double reading
with positive weight we use the actual finite contact throughout. -/
structure Rows (w : Weights) where
  z : Denoms w
  weight : ℕ → ℝ
  lam : ℕ → ℝ
  Uv : ℕ → ℝ
  Uinf : ℝ
  c : Layer → ℕ → ℝ
  r : Layer → ℕ → ℝ
  A : Layer → ℝ
  positive : ∀ v ∈ w.V, 0 ≤ weight v
  nonneg : ∀ v ∈ w.V, 0 ≤ lam v
  euclidean : ∀ i ∈ layers, A i ≤ degree i * Uinf + archPart (freq i)
  norm : ∀ i ∈ layers, ∀ v ∈ w.V, r i v ≤ degree i * Uv v + z.E (freq i) v
  det : ∀ i ∈ layers, ∀ v ∈ w.V,
    center i * weight v - z.E (freq i) v + r i v - degree i * Uv v ≤ c i v
  extra : ∀ v ∈ w.V, weight v ≤ c none v
  common : ∀ v ∈ w.V, c none v = c (some (1,0)) v

namespace Rows
variable (b : Rows w)

def hU := b.Uinf + w.avg b.Uv
def W := w.avg b.weight
def total := w.avg b.lam
def mark (i : Layer) := b.A i + w.avg (b.r i)
def signalSum (i : Layer) (v : ℕ) := reading i (b.weight v) (b.c i v) (b.lam v)
def allSites (v : ℕ) := ∑ i ∈ layers, b.signalSum i v
def heightFee := ∑ i ∈ layers, length i * b.mark i
def flagFee := units.card * log 2/2 * b.W

lemma loss_avg (i : Layer) : w.avg (fun v => loss i (b.lam v)) = loss i b.total := by
  by_cases h : i = none
  · simp only [h,loss,if_true,total]
  · simp [loss,h,Weights.avg]

theorem one (i : Layer) (hi : i ∈ layers) :
    gain (center i) (half i) * b.W - degree i * length i * b.hU -
      K (freq i) * length i - length i * loss i b.total ≤
      w.avg (b.signalSum i) - length i * b.mark i := by
  have h : w.avg (fun v => gain (center i) (half i) * b.weight v + length i *
      (b.r i v - degree i * b.Uv v - b.z.E (freq i) v - loss i (b.lam v))) ≤
      w.avg (b.signalSum i) := by
    apply w.mono
    intro v hv
    exact read_le hi (b.positive v hv) (b.nonneg v hv) (b.norm i hi v hv)
      (b.det i hi v hv) (by intro he; rw [he]; exact b.extra v hv)
  rw [w.add,w.scale,w.scale,w.sub,w.sub,w.sub,w.scale,b.loss_avg] at h
  rw [W,hU,mark,← b.z.cost]
  linarith [mul_le_mul_of_nonneg_left (b.euclidean i hi) (length_pos i hi).le]

lemma last : ∑ i ∈ layers, length i * loss i b.total = X*b.total := by
  have hm : (none : Layer) ∈ layers := by simp [layers]
  rw [sum_eq_single_of_mem none hm]
  · rw [length,mass_eval (valid none hm).1 (valid none hm).2.1]
    rfl
  · intro i _ hi
    simp [loss,hi]

theorem analytic (a : Volumes w b.allSites)
    (h : w.avg a.large - b.heightFee - b.flagFee ≤ arch) :
    (∑ i ∈ layers, (gain (center i) (half i) * b.W -
      840 * (center i - beta i)/2 * mass (center i) (half i) * b.hU)) -
      X*b.total - units.card*log 2/2*b.W ≤ Tests.C := by
  have ht := a.transfer _ _ h
  unfold allSites at ht
  rw [w.swap,heightFee,flagFee] at ht
  have hu := sum_le_sum (s:=layers) (fun i hi => b.one i hi)
  rw [sum_sub_distrib,sum_sub_distrib,sum_sub_distrib,b.last] at hu
  rw [charge_eq,Tests.integrated]
  simp only [degree,length,sum_sub_distrib] at hu ht ⊢
  linarith

end Rows
end Kashihara.Spectral
#print axioms Kashihara.Spectral.Denoms.cost
#print axioms Kashihara.Spectral.Rows.analytic
