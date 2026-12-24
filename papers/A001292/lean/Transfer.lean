import Frequencies
import Contact

/-!
# Summing the large-field volume inequality

Divide every local term by twice the number of extensions of an
embedding. The masses R₁,R₂ are then the sums over a single member
of each conjugate pair. Equal-shift contacts are counted twice in
the variable same, and unequal-shift contacts once in later.
-/
noncomputable section
namespace Kashihara.Spectral
open Finset Real Charge Tests Kernel

/-- Index a finite set of places by natural numbers, allowing repeated
residue characteristics. Include all places contributing to the means
in the hypotheses. -/
structure Weights where
  V : Finset ℕ
  n : ℕ → ℝ
  p : ℕ → ℕ
  pos : ∀ v ∈ V, 0 ≤ n v
  prime : ∀ v ∈ V, (p v).Prime
  localSum : ∀ t, ∑ v ∈ V with p v = t, n v ≤ 1

namespace Weights
variable (w : Weights)
def avg (z : ℕ → ℝ) := ∑ v ∈ w.V, w.n v * z v

lemma mono {x y : ℕ → ℝ} (h : ∀ v ∈ w.V, x v ≤ y v) : w.avg x ≤ w.avg y :=
  sum_le_sum fun v hv => mul_le_mul_of_nonneg_left (h v hv) (w.pos v hv)

lemma add (x y : ℕ → ℝ) :
    w.avg (fun v => x v+y v) = w.avg x + w.avg y := by
  simp only [avg,mul_add,sum_add_distrib]

lemma sub (x y : ℕ → ℝ) :
    w.avg (fun v => x v-y v) = w.avg x - w.avg y := by
  simp only [avg,mul_sub,sum_sub_distrib]

lemma scale (c : ℝ) (x : ℕ → ℝ) :
    w.avg (fun v => c*x v) = c*w.avg x := by
  rw [avg,avg,mul_sum]
  exact sum_congr rfl fun _ _ => by ring

lemma swap {α : Type*} (s : Finset α) (f : ℕ → α → ℝ) :
    w.avg (fun v => ∑ i ∈ s, f v i) = ∑ i ∈ s, w.avg (fun v => f v i) := by
  simp only [avg,mul_sum]
  rw [sum_comm]

def component (t p : ℕ) := ∑ i ∈ Ico 1 (Nat.log p t+1), log p / ((p^i:ℕ):ℝ)

lemma component_support {t p : ℕ} (ht : 0 < t) (hp : p.Prime)
    (h : p ∉ t.factorial.primeFactors) : component t p = 0 := by
  have ne : ¬p ≤ t := fun hle => h (Nat.mem_primeFactors.mpr
    ⟨hp,Nat.dvd_factorial hp.pos hle,(Nat.factorial_pos _).ne'⟩)
  have hz : Nat.log p t = 0 := by
    by_contra ht'
    have e := Nat.pow_le_of_le_log ht.ne' (Nat.one_le_iff_ne_zero.mpr ht')
    rw [pow_one] at e
    contradiction
  simp [component,hz]

lemma residue (t : ℕ) (ht : 0 < t) :
    w.avg (fun v => component t (w.p v)) ≤ psi t := by
  let F := fun v p => if w.p v = p then component t p else 0
  have he : w.avg (fun v => component t (w.p v)) =
      w.avg (fun v => ∑ p ∈ t.factorial.primeFactors, F v p) := by
    apply sum_congr rfl
    intro v hv
    dsimp [F]
    rw [sum_ite_eq]
    split
    · rfl
    · rw [component_support ht (w.prime v hv) (by assumption)]
  rw [he,w.swap,psi]
  refine sum_le_sum fun p _ => ?_
  have h : 0 ≤ component t p := sum_nonneg fun _ _ =>
    div_nonneg (log_natCast_nonneg _) (Nat.cast_nonneg _)
  have e : w.avg (fun v => F v p) =
      (∑ v ∈ w.V with w.p v = p, w.n v) * component t p := by
    simp only [avg,F,sum_filter,sum_mul,mul_ite,ite_mul,zero_mul,mul_zero]
  rw [e]
  exact (mul_le_mul_of_nonneg_right (w.localSum p) h).trans_eq (one_mul _)

def extra (v : ℕ) := component 4200000000 (w.p v) + component 421 (w.p v)

lemma shift_sum : w.avg w.extra ≤ psi 4200000000 + psi 421 := by
  unfold extra
  rw [w.add]
  exact add_le_add (w.residue _ (by decide)) (w.residue _ (by decide))

end Weights

@[irreducible] def R (q : ℕ) := ∑ k ∈ units, (chosen k).R q
@[irreducible] def arch := ∑ k ∈ units, ((chosen k).C + (chosen k).D)/2
def Q := disc/2 * R 2 + R 1/2 * (psi 4200000000 + psi 421)

lemma R_nonneg (q : ℕ) : 0 ≤ R q := by
  rw [R]
  exact sum_nonneg fun k hk => ((chosen k).order_mass (H_pos hk).le q).1

theorem charge_eq : Tests.C = Tests.integrated + (arch + Q) := by
  rw [Tests.C,Tests.charge,arch,Q,R,R]
  simp only [Kernel.Bands.charge,Kernel.Bands.Q,sum_add_distrib,← mul_sum,← sum_mul,
    ← sum_div]

/-- The three local bounds of Appendix F, integrated in the base
frequency. I is the sum of the isolated readings per conjugate pair.
The volume and both contacts are on the large field before changing
coefficients. -/
structure Volumes (w : Weights) (I : ℕ → ℝ) where
  V : ℕ → ℝ
  same : ℕ → ℝ
  later : ℕ → ℝ
  big : ℕ → ℝ
  small : ℕ → ℝ
  discSum : w.avg small = disc
  isolated : ∀ v ∈ w.V, I v + (big v-small v)/2 * R 2 ≤ V v
  aligned : ∀ v ∈ w.V, same v ≤ big v * R 2
  shifted : ∀ v ∈ w.V, later v ≤ R 1 * w.extra v

namespace Volumes
variable {w : Weights} {I : ℕ → ℝ} (a : Volumes w I)

def large (v : ℕ) := a.V v - (a.same v/2+a.later v)/2 - a.big v/4 * R 2

theorem sum : w.avg I ≤ w.avg a.large + Q := by
  have h₁ : w.avg I ≤ w.avg (fun v =>
      a.large v + (R 2/2*a.small v + R 1/2*w.extra v)) := by
    apply w.mono
    intro v hv
    rw [large]
    linarith [Joint.correction (a.isolated v hv) (a.aligned v hv) (a.shifted v hv)]
  rw [w.add,w.add,w.scale,w.scale,a.discSum] at h₁
  unfold Q
  linarith [mul_le_mul_of_nonneg_left w.shift_sum (div_nonneg (R_nonneg 1) (by norm_num : (0:ℝ) ≤ 2))]

theorem transfer (test fee : ℝ)
    (spectral : w.avg a.large - test - fee ≤ arch) :
    w.avg I - test - fee ≤ arch + Q := by
  linarith [a.sum]

end Volumes
end Kashihara.Spectral
#print axioms Kashihara.Spectral.Weights.shift_sum
#print axioms Kashihara.Spectral.Volumes.transfer
