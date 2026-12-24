import Joint

/-!
# Costs of contacts in a single aligned family

Index all active slots upstairs, with weights w = ℓ^(-s). For
distinct shifts the earlier slot is the first argument. A positive
shift of index b may include both layers, only the first, or none.
The proof works with arbitrary nonnegative contact matrices having
the specified row sums.
-/
noncomputable section
namespace Kashihara.Joint
open Real Finset

variable {ι : Type*} (I : Finset ι) (a w : ι → ℝ)

def linear := ∑ i ∈ I, w i * a i

def quadratic := ∑ i ∈ I, w i * (a i)^2

def pairs (C : ι → ι → ℝ) := ∑ i ∈ I, ∑ j ∈ I, C i j * (a i * a j)

lemma simultaneous (C : ι → ι → ℝ) (δ : ℝ)
    (hc : ∀ i ∈ I, ∀ j ∈ I, 0 ≤ C i j)
    (hs : ∀ i ∈ I, ∀ j ∈ I, C i j = C j i)
    (hr : ∀ i ∈ I, ∑ j ∈ I, C i j ≤ w i*δ) :
    pairs I a C ≤ δ * quadratic I a w := by
  let F := fun i j => C i j * (a i)^2
  have h₁ : ∑ i ∈ I, ∑ j ∈ I, F i j ≤ δ * quadratic I a w := by
    rw [quadratic,mul_sum]
    apply sum_le_sum
    intro i hi
    unfold F
    rw [← sum_mul]
    exact (mul_le_mul_of_nonneg_right (hr i hi) (sq_nonneg _)).trans_eq (by ring)
  have h₂ : 2*pairs I a C ≤ ∑ i ∈ I, ∑ j ∈ I, (F i j + F j i) := by
    rw [pairs,mul_sum]
    refine sum_le_sum fun i hi => ?_
    rw [mul_sum]
    refine sum_le_sum fun j hj => ?_
    dsimp only [F]
    rw [← hs i hi j hj]
    linarith [mul_nonneg (hc i hi j hj) (sq_nonneg (a i-a j))]
  simp only [sum_add_distrib] at h₂
  have e : ∑ i ∈ I, ∑ j ∈ I, F j i = ∑ i ∈ I, ∑ j ∈ I, F i j := sum_comm
  rw [e] at h₂
  linarith

def shiftFee (p : ℕ) (b : ℕ) := log (p:ℝ)/(p:ℝ)^b

def high (p : ℕ) (b : ℕ) (M : ℝ) : ℝ := if (p:ℝ)^b ≤ M then 1 else 0

def fee (S : Finset ℕ) (p : ℕ) (M : ℝ) := ∑ b ∈ S, shiftFee p b * high p b M

lemma cutoff (p b : ℕ) (U T T₂ : ℝ) (hu : 0 < U)
    {x y z : ℝ} (hx : U ≤ x) (hy : y = (p:ℝ)^b * x)
    (ht : y ≤ T) (ht₂ : 1 < z → y ≤ T₂) (ha : z ≤ 2) :
    z ≤ high p b (T/U) + high p b (T₂/U) := by
  have h : (p:ℝ)^b*U ≤ y := by
    rw [hy]
    exact mul_le_mul_of_nonneg_left hx (by positivity)
  rw [high,if_pos ((le_div_iff₀ hu).mpr (h.trans ht)),high]
  split
  · linarith
  · have t : z ≤ 1 := le_of_not_gt fun hz => by
      have := (le_div_iff₀ hu).mpr (h.trans (ht₂ hz))
      contradiction
    linarith

lemma shifted (S : Finset ℕ) (C : ℕ → ι → ι → ℝ) (p : ℕ) (U T T₂ : ℝ)
    (x : ι → ℝ) (hu : 0 < U)
    (hx : ∀ i ∈ I, U ≤ x i ∧ x i ≤ T ∧ (1 < a i → x i ≤ T₂))
    (ha : ∀ i ∈ I, 0 ≤ a i ∧ a i ≤ 2)
    (hc : ∀ b ∈ S, ∀ i ∈ I, ∀ j ∈ I, 0 ≤ C b i j)
    (ht : ∀ b ∈ S, ∀ i ∈ I, ∀ j ∈ I, C b i j ≠ 0 → x j = (p:ℝ)^b*x i)
    (hr : ∀ b ∈ S, ∀ i ∈ I, ∑ j ∈ I, C b i j ≤ w i*shiftFee p b) :
    ∑ b ∈ S, pairs I a (C b) ≤ linear I a w * (fee S p (T/U) + fee S p (T₂/U)) := by
  rw [fee,fee,← sum_add_distrib,mul_sum]
  refine sum_le_sum fun b hb => ?_
  let r := high p b (T/U) + high p b (T₂/U)
  have h₀ : 0 ≤ r := by unfold r high; split_ifs <;> norm_num
  rw [linear,sum_mul,pairs]
  refine sum_le_sum fun i hi => ?_
  calc
    _ ≤ ∑ j ∈ I, C b i j * (a i * r) := by
      refine sum_le_sum fun j hj => ?_
      by_cases t : C b i j = 0
      · simp [t]
      · exact mul_le_mul_of_nonneg_left
          (mul_le_mul_of_nonneg_left (cutoff p b U T T₂ hu (hx i hi).1
            (ht b hb i hi j hj t) (hx j hj).2.1 (hx j hj).2.2 (ha j hj).2) (ha i hi).1)
          (hc b hb i hi j hj)
    _ ≤ _ := by
      rw [← sum_mul]
      apply (mul_le_mul_of_nonneg_right (hr b hb i hi) (mul_nonneg (ha i hi).1 h₀)).trans_eq
      unfold r
      ring

/-- Volume after one-sided block estimates and the two contact sums.
The relative different in the block estimate cancels against the
absolute different, leaving the different of the coefficient field. -/
theorem correction {V C₀ C₁ G E K P R₁ R₂ : ℝ}
    (hv : G+(E-K)/2*R₂ ≤ V)
    (hc : C₀ ≤ E*R₂)
    (hs : C₁ ≤ R₁*P) :
    G - (K/2*R₂ + R₁/2*P) ≤ V - (C₀/2+C₁)/2 - E/4*R₂ := by
  linarith

end Kashihara.Joint
#print axioms Kashihara.Joint.simultaneous
#print axioms Kashihara.Joint.shifted
#print axioms Kashihara.Joint.correction
