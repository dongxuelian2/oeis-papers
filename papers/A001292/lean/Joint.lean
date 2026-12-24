import Local
import Mathlib.LinearAlgebra.Matrix.Block

/-!
# Joint readings at the extensions of an embedding

Within one layer, choose one column realizing each pivot. The earlier
outputs vanish. The reading matrix is lower triangular and factors
as a diagonal times the relative embedding matrix times the matrix
of smaller outputs. Its determinant gives the lower bound on volume.
-/
noncomputable section
namespace Kashihara.Joint
open Matrix Real Finset
variable {K : Type*} [Field K] {d : ℕ} {D : ℝ}
abbrev Mat (K : Type*) (d : ℕ) := Matrix (Fin d) (Fin d) K

def val (f : AbsoluteValue K ℝ) (x : K) := -log (f x)

lemma all_zero {B : Mat K d} (h : B.det ≠ 0) (z : Fin d → K) (hz : B *ᵥ z = 0) :
    z = 0 := by
  have u := (isUnit_iff_isUnit_det B).mpr (isUnit_iff_ne_zero.mpr h)
  apply mulVec_injective_iff_isUnit.mpr u
  rw [hz,mulVec_zero]

variable (f : AbsoluteValue K ℝ) (na : IsNonarchimedean f)

lemma trace_det {B : Mat K d} (h : val f (Bᵀ*B).det = d * D) :
    val f B.det = d * D/2 := by
  unfold val at *
  rw [det_mul,det_transpose,← sq,map_pow,log_pow,Nat.cast_ofNat] at h
  linarith

include na

lemma bounded_sum {ι : Type*} {s : Finset ι} {x : ι → K} {r : ℝ}
    (hr : 0 ≤ r) (hx : ∀ i ∈ s, f (x i) ≤ r) : f (∑ i ∈ s, x i) ≤ r := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using hr
  | @insert a s ha ih =>
    rw [sum_insert ha]
    exact (na _ _).trans (max_le (hx a (mem_insert_self _ _))
      (ih (fun i hi => hx i (mem_insert_of_mem hi))))

lemma small_det {Z : Mat K d} {r : ℝ} (hr : 0 ≤ r) (hz : ∀ i j, f (Z i j) ≤ r) :
    f Z.det ≤ r^d := by
  rw [det_apply']
  apply bounded_sum f na (pow_nonneg hr _)
  intro σ _
  have e : f ((↑(Equiv.Perm.sign σ) : ℤ) : K) = 1 := by
    rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with h|h <;>
      simp [h,f.map_neg]
  rw [map_mul,e,one_mul,map_prod]
  apply (prod_le_prod (fun _ _ => f.nonneg _) (fun i _ => hz (σ i) i)).trans_eq
  rw [prod_const,card_univ,Fintype.card_fin]

def outputs (j : ℕ) (w : Fin d → K) (B Z : Mat K d) :=
  diagonal (fun i => w i ^ j) * B * Z

def sumval (f : AbsoluteValue K ℝ) (T : Mat K d) := ∑ i, val f (T i i)

theorem layer {B Z : Mat K d} {w : Fin d → K} {j : ℕ} {r : ℝ}
    (hb : val f (Bᵀ*B).det = d*D)
    (hw : ∀ i, w i ≠ 0) (hw' : ∀ i, val f (w i) = D)
    (ht : (outputs j w B Z).IsLowerTriangular)
    (hn : ∀ i, outputs j w B Z i i ≠ 0)
    (hz : ∀ i k, f (Z i k) ≤ exp (-r)) :
    d * (r + (j + 1/2) * D) ≤ sumval f (outputs j w B Z) := by
  have hdet : val f (outputs j w B Z).det = sumval f (outputs j w B Z) := by
    rw [det_of_isLowerTriangular _ ht,val,map_prod,log_prod (fun i _ => (f.pos (hn i)).ne')]
    simp only [sumval,val,sum_neg_distrib]
  have hnz : (outputs j w B Z).det ≠ 0 := by
    rw [det_of_isLowerTriangular _ ht]
    exact prod_ne_zero_iff.mpr (fun i _ => hn i)
  have hB := trace_det f hb
  rw [outputs,det_mul,det_mul,det_diagonal] at hnz
  have hp := (mul_ne_zero_iff.mp hnz).1
  have hZ := (mul_ne_zero_iff.mp hnz).2
  have hd := (mul_ne_zero_iff.mp hp).1
  have hb' := (mul_ne_zero_iff.mp hp).2
  have hv : d*r ≤ val f Z.det := by
    have t := log_le_log (f.pos hZ) (small_det f na (exp_pos _).le hz)
    rw [log_pow,log_exp] at t
    unfold val
    linarith
  have hd' : val f (∏ i, w i ^ j) = d*j*D := by
    rw [val,map_prod,log_prod (fun i _ => (f.pos (pow_ne_zero j (hw i))).ne')]
    have h (i : Fin d) : log (f (w i^j)) = j*(-D) := by
      rw [map_pow,log_pow,← hw' i,val,neg_neg]
    simp_rw [h]
    rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul]
    ring
  rw [← hdet,outputs,det_mul,det_mul,det_diagonal,val,map_mul,map_mul,
    log_mul (mul_pos (f.pos hd) (f.pos hb')).ne' (f.pos hZ).ne',
    log_mul (f.pos hd).ne' (f.pos hb').ne']
  unfold val at hd' hB hv
  linarith

structure Reading (j : ℕ) (f : AbsoluteValue K ℝ) (w : Fin d → K)
    (B : Mat K d) (r : ℝ) where
  Z : Mat K d
  tri : (outputs j w B Z).IsLowerTriangular
  nz : ∀ i, outputs j w B Z i i ≠ 0
  small : ∀ i k, f (Z i k) ≤ exp (-r)

def Reading.price {j : ℕ} {f : AbsoluteValue K ℝ} {w : Fin d → K}
    {B : Mat K d} {r : ℝ} (a : Reading j f w B r) := sumval f (outputs j w B a.Z)

def first (x c : ℝ) := min (x/2) (c-x/2)
def second (x c t : ℝ) := min (first x c) (t-first x c)
def gain (x c t : ℝ) := min x (min t (2*c-x))

omit na in
lemma twice (x c t : ℝ) : gain x c t = first x c + second x c t := by
  unfold gain second first
  rw [← min_add_add_left,add_sub_cancel]
  rcases le_total (x/2) (c-x/2) with h|h
  · rw [min_eq_left h,show x/2+x/2=x by ring,← min_assoc,
      min_eq_left (by linarith [min_le_left x t] : min x t ≤ 2*c-x)]
  · rw [min_eq_right h,show c-x/2+(c-x/2)=2*c-x by ring,
      min_eq_right (by linarith [min_le_right t (2*c-x)] : min t (2*c-x) ≤ x), min_comm]

/-- The two layers of the isolated estimate contribute the predicted
minimum plus twice the relative different in logarithmic units. -/
theorem double {B : Mat K d} {w : Fin d → K} {x c t : ℝ}
    (hb : val f (Bᵀ*B).det = d*D)
    (hw : ∀ i, w i ≠ 0) (hw' : ∀ i, val f (w i) = D)
    (a : Reading 0 f w B (first x c)) (b : Reading 1 f w B (second x c t)) :
    d*(gain x c t + 2*D) ≤ a.price + b.price := by
  have t₀ := layer f na hb hw hw' a.tri a.nz a.small
  have t₁ := layer f na hb hw hw' b.tri b.nz b.small
  rw [Reading.price,Reading.price,twice]
  simp only [Nat.cast_zero,Nat.cast_one] at t₀ t₁
  linarith

end Kashihara.Joint
#print axioms Kashihara.Joint.double
#print axioms Kashihara.Joint.layer
