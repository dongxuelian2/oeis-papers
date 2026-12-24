import Brackets

/-!
# A raw group of readings

Reading j at one embedding of the smaller field has d extensions.
For each real weight the group of d pivots is tested by triangular
matrices at arbitrarily nearby value-group weights. This avoids an
assumption that the real weight itself can be put in a bracket.
-/
noncomputable section
namespace Kashihara.Spectral
open Real Tests Finset Joint
open scoped Classical Matrix

structure Block (d j : ℕ) (D r : ℝ) where
  K : Type
  [field : Field K]
  f : AbsoluteValue K ℝ
  na : IsNonarchimedean f
  B : Mat K d
  w : Fin d → K
  trace : val f (Bᵀ*B).det = d * D
  nz : ∀ i, w i ≠ 0
  different : ∀ i, val f (w i) = D
  a : Reading j f w B r

variable {d j : ℕ} {D r : ℝ}

def Block.price (x : Block d j D r) :=
  letI := x.field
  x.a.price

lemma Block.sum (x : Block d j D r) : d * (r+(j+1/2)*D) ≤ x.price := by
  let _ := x.field
  exact layer x.f x.na x.trace x.nz x.different x.a.tri x.a.nz x.a.small

def Approx (d j : ℕ) (D r m : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ r' : ℝ, r-ε ≤ r' ∧
    ∃ x : Block d j D r', x.price ≤ d * (m+ε)

theorem close {m : ℝ} (h : Approx d j D r m) (hd : 0 < d) :
    r + (j+1/2)*D ≤ m := by
  by_contra! hb
  obtain ⟨s,hs,x,hx⟩ := h ((r+(j+1/2)*D-m)/3) (by linarith)
  have t := le_of_mul_le_mul_left (x.sum.trans hx) (Nat.cast_pos.mpr hd)
  linarith

variable {p : ℕ} {u : ℝ} {w : Weights} {b : Rows w} {v : ℕ}

def Rows.eval (b : Rows w) (v : ℕ) (i : Layer) :=
  signal i (b.weight v) (b.c i v) (b.lam v)

def Nearby (d : ℕ) (i : Layer) (D x c t m : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ y : ℝ, |y-x| ≤ ε ∧
    ∃ a : Frame d i D y c t, a.price ≤ d * (m+ε)

theorem approximate {i : Layer} {x c t m : ℝ} (h : Nearby d i D x c t m) :
    Approx d (index i) D (predicted i x c t) m := by
  intro ε hε
  obtain ⟨y,hy,a,ha⟩ := h ε hε
  have hv := (abs_le.mp (predicted_change i y x c t)).1
  let _ := a.field
  let x' : Block d (index i) D (predicted i y c t) :=
    ⟨a.K,a.f,a.na,a.B,a.w,a.trace,a.nz,a.different,a.read⟩
  exact ⟨predicted i y c t,by linarith,x',ha⟩

/-- m stores the sum of pivot valuations in one layer, divided by d.
false and true distinguish the two members of the conjugate pair. -/
structure Groups (d p : ℕ) (u D : ℝ) (b : Rows w) (v : ℕ) where
  m : Bool → Layer → ℕ → ℝ
  near : ∀ a, ∀ i ∈ layers, ∀ s ∈ range 33, step p s*u ∈ window i →
    Nearby d i D (step p s*u*b.weight v) (b.c i v) (b.weight v-b.lam v) (m a i s)

namespace Groups
variable (x : Groups d p u D b v)

lemma approx (a : Bool) (i : Layer) (hi : i ∈ layers) (s : ℕ) (hs : s ∈ range 33)
    (h : step p s*u ∈ window i) :
    Approx d (index i) D (b.eval v i (step p s*u)) (x.m a i s) :=
  approximate (x.near a i hi s hs h)

def price := ∑ i ∈ layers, ∑ s ∈ range 33,
  if step p s*u ∈ window i then density p s u * ((x.m false i s+x.m true i s)/2) else 0

theorem bound (hp : p.Prime) (hd : 0 < d) :
    combined p (b.eval v) u + D/2 * count p 2 u ≤ x.price := by
  rw [combine_eq hp,price]
  refine sum_le_sum fun i hi => sum_le_sum fun s hs => ?_
  by_cases h : step p s*u ∈ window i
  · rw [if_pos h,if_pos h]
    apply mul_le_mul_of_nonneg_left _ (density_nonneg hp s u)
    have ha := close (x.approx false i hi s hs h) hd
    have hb := close (x.approx true i hi s hs h) hd
    by_cases e : i = none <;> simp only [index,e,if_true,if_false,Nat.cast_zero,
      Nat.cast_one] at ha hb ⊢ <;> linarith
  · rw [if_neg h,if_neg h]

end Groups
end Kashihara.Spectral
#print axioms Kashihara.Spectral.close
#print axioms Kashihara.Spectral.Groups.bound
