import Profile
import Global

/-!
# From the spectral specialization to a bound on the mean height

The last n=840 row is used here, with the odd indices through
9,999,999. The index none adds one more copy of the order-one
triangle over the short central interval of order two. The spectral
estimate after inserting the local bounds is an explicit hypothesis.
Slope.lean proves the bound used for S/X.
-/
noncomputable section
namespace Kashihara.Tests
open Finset Real Profile
abbrev Layer := Option (ℕ × ℕ)

@[irreducible] def units : Finset ℕ := (range 420).filter fun k => 0 < k ∧ k.Coprime 840

@[irreducible] def layers : Finset Layer :=
  insert none ((units ×ˢ range 5000000).image some)

def center : Layer → ℝ
  | none => 1
  | some (_,l) => 2*(l:ℝ)+1

def beta : Layer → ℝ
  | none => 1-2/840
  | some (k,_) => 1-2*(k:ℝ)/840

def half : Layer → ℝ
  | none => 1/250
  | some (k,_) => 1-2*(k:ℝ)/840

def X := width 1 (1/250)
@[irreducible] def S : ℝ := (∑ i ∈ layers, score (center i) (beta i) (half i)) -
  (units.card:ℝ)*log 2/4
@[irreducible] def B : ℝ := ∑ i ∈ layers, (center i - beta i)/2 * mass (center i) (half i)
def cost (C : ℝ) := log 840 * (2*S+B) + 3*B*log 2 + C

lemma X_pos : 0 < X := by norm_num [X,width]

lemma valid (i : Layer) (hi : i ∈ layers) :
    0 < half i ∧ half i < center i ∧ beta i ≤ center i := by
  cases i with
  | none => norm_num [half,center,beta]
  | some v =>
    obtain ⟨k,l⟩ := v
    simp only [layers,mem_insert,reduceCtorEq,false_or,mem_image,Option.some.injEq,
      exists_eq_right,mem_product,units,mem_filter,mem_range] at hi
    have hk : (k:ℝ) < 420 := by exact_mod_cast hi.1.1
    have hp : (0:ℝ) < k := Nat.cast_pos.mpr hi.1.2.1
    have hl := Nat.cast_nonneg (α:=ℝ) l
    simp only [half,beta,center]
    constructor <;> [skip;constructor] <;> linarith

/-- All means are over the g selected roots. C includes the archimedean
and arithmetic costs remaining after the height subtractions. -/
structure Bounds (g : ℕ) (H L C : ℝ) where
  h : Fin g → ℝ
  hU : Fin g → ℝ
  W : Fin g → ℝ
  loss : Fin g → ℝ
  totalHeight : (∑ r, h r) = g * H
  totalLoss : (∑ r, loss r) = g * L
  weights : ∀ r, h r/2 - log 840 ≤ W r
  cover : ∀ r, hU r ≤ (h r + 3*log 2)/(2*840)
  analytic : ∀ r,
    (∑ i ∈ layers, (gain (center i) (half i) * W r -
      840 * (center i - beta i)/2 * mass (center i) (half i) * hU r)) -
      X*loss r - units.card*log 2/2*W r ≤ C

variable {g : ℕ} {H L C : ℝ}

theorem single (b : Bounds g H L C) (hs : 0.2488 ≤ S/X) (r : Fin g) :
    S*b.h r ≤ X*b.loss r + cost C := by
  have ds : 0 ≤ S := (show (0:ℝ) ≤ 0.2488*X by
    exact mul_nonneg (by norm_num) X_pos.le).trans ((le_div_iff₀ X_pos).mp hs)
  have t := deduction layers center beta half (units.card:ℝ)
    (fun i hi => (valid i hi).1) (fun i hi => (valid i hi).2.1)
    (fun i hi => (valid i hi).2.2) S B 840 840 1 (b.W r) (b.h r) (b.hU r)
    X (b.loss r) C (by rw [S]) (by rw [B]) ds (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by simpa only [one_mul] using b.weights r) (b.cover r) (b.analytic r)
  rw [one_mul] at t
  exact t

theorem mean (b : Bounds g H L C) (hg : 0 < g) (hs : 0.2488 ≤ S/X) :
    1*S*H ≤ X*L + cost C := by
  have he := sum_le_sum (s:=univ) (fun r _ => single b hs r)
  rw [← mul_sum,b.totalHeight,sum_add_distrib,← mul_sum,b.totalLoss,sum_const,
    card_univ,Fintype.card_fin,nsmul_eq_mul] at he
  apply le_of_mul_le_mul_left _ (Nat.cast_pos.mpr hg : (0:ℝ) < g)
  linarith

end Kashihara.Tests
#print axioms Kashihara.Tests.valid
#print axioms Kashihara.Tests.mean
