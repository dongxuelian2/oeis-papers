import Jets
import Densities

/-!
# Elementary operations on the two bracket rows

A divisible pair in a ring with principal evaluation kernel can
be divided after cancelling its first reading. For variation of a
bracket valuation, the bounds on both layers are 1/2-Lipschitz.
-/
noncomputable section
namespace Kashihara.Joint
open Real

lemma divide_pair {S K : Type*} [CommRing S] [Field K]
    (θ : S →+* K) (ξ : S) (f : AbsoluteValue K ℝ)
    (small : ∀ a, f (θ a) ≤ 1) (generate : ∀ a, θ a = 0 → ξ ∣ a)
    {a b : K} {X Y C : S} (hb : b ≠ 0) (hc : a = b * θ C)
    (h : a * θ X + b * θ Y = 0) :
    ∃ T, C*X+Y = ξ*T ∧ ∃ P Q, f P ≤ 1 ∧ f Q ≤ 1 ∧ b*θ T = a*P+b*Q := by
  have he : θ (C*X+Y) = 0 := by
    rw [hc,mul_assoc,← mul_add] at h
    rw [map_add,map_mul]
    exact (mul_eq_zero.mp h).resolve_left hb
  obtain ⟨T,hT⟩ := generate _ he
  exact ⟨T,hT,0,θ T,by simp,small _,by ring⟩

lemma min_bound {a b a' b' t : ℝ} (ha : |a'-a| ≤ t) (hb : |b'-b| ≤ t) :
    |min a' b' - min a b| ≤ t := by
  rw [abs_le] at ha hb ⊢
  have h₁ : min a b - t ≤ min a' b' :=
    le_min (by linarith [min_le_left a b]) (by linarith [min_le_right a b])
  have h₂ : min a' b' - t ≤ min a b :=
    le_min (by linarith [min_le_left a' b']) (by linarith [min_le_right a' b'])
  constructor <;> linarith

lemma first_change (a b c : ℝ) :
    |first a c - first b c| ≤ |a-b|/2 := by
  have h₀ := le_abs_self (a-b)
  have h₁ := neg_le_abs (a-b)
  apply min_bound <;> rw [abs_le] <;> constructor <;> linarith

lemma second_change (a b c t : ℝ) :
    |second a c t - second b c t| ≤ |a-b|/2 := by
  apply min_bound (first_change a b c)
  rw [sub_sub_sub_cancel_left,abs_sub_comm]
  exact first_change a b c

end Kashihara.Joint

namespace Kashihara.Spectral
open Real Tests Joint
open scoped Classical Matrix

def index (i : Layer) : ℕ := if i = none then 1 else 0
def predicted (i : Layer) (x c t : ℝ) :=
  if i = none then second x c t else first x c

lemma predicted_change (i : Layer) (a b c t : ℝ) :
    |predicted i a c t - predicted i b c t| ≤ |a-b|/2 := by
  unfold predicted
  split
  · exact second_change a b c t
  · exact first_change a b c

structure Frame (d : ℕ) (i : Layer) (D x c t : ℝ) where
  K : Type
  [field : Field K]
  f : AbsoluteValue K ℝ
  na : IsNonarchimedean f
  B : Mat K d
  w : Fin d → K
  trace : val f (Bᵀ*B).det = d * D
  nz : ∀ j, w j ≠ 0
  different : ∀ j, val f (w j) = D
  cols : Columns f B x c t (i = none)
  tri : (outputs (index i) w B cols.entry).IsLowerTriangular
  pivots : ∀ j, outputs (index i) w B cols.entry j j ≠ 0

variable {d : ℕ} {i : Layer} {D x c t : ℝ} (a : Frame d i D x c t)

lemma Frame.injective : letI := a.field; a.B.det ≠ 0 := by
  let _ := a.field
  have h : (outputs (index i) a.w a.B a.cols.entry).det ≠ 0 := by
    rw [Matrix.det_of_isLowerTriangular _ a.tri]
    exact Finset.prod_ne_zero_iff.mpr (fun j _ => a.pivots j)
  rw [outputs,Matrix.det_mul,Matrix.det_mul] at h
  exact (mul_ne_zero_iff.mp (mul_ne_zero_iff.mp h).1).2

def Frame.read : letI := a.field
    Reading (index i) a.f a.w a.B (predicted i x c t) :=
  letI := a.field
  ⟨a.cols.entry,a.tri,a.pivots,fun j k => by
    have ht := a.cols.bound a.na a.injective j k
    by_cases h : i = none
    · rw [predicted,if_pos h]; rwa [if_pos h] at ht
    · rw [predicted,if_neg h]; rwa [if_neg h] at ht⟩

def Frame.price : ℝ :=
  letI := a.field
  a.read.price

end Kashihara.Spectral
#print axioms Kashihara.Joint.divide_pair
#print axioms Kashihara.Spectral.Frame.read
