import Joint

/-!
# Isolated entries after one division by the parameter

In the chosen coordinates a,b are the two leading brackets, with
the leading mark coefficients included. When the first output
vanishes the portion obtained by dividing the cancelling brackets
by the local parameter is again a linear combination aP+bQ with
integral P,Q. The remaining term is hY, where h is the first-order
coefficient times the negatively weighted bracket.
-/
noncomputable section
namespace Kashihara.Joint
open Real
variable {K : Type*} [Field K] (f : AbsoluteValue K ℝ) (na : IsNonarchimedean f)
  {x c t : ℝ} {a b h X Y P Q : K}

lemma first_size (ha : f a ≤ exp (-x/2)) (hb : f b ≤ exp (x/2-c))
    (hX : f X ≤ 1) (hY : f Y ≤ 1) (hn : IsNonarchimedean f) :
    f (a*X+b*Y) ≤ exp (-first x c) := by
  apply (hn _ _).trans
  rw [map_mul,map_mul]
  apply max_le
  · apply (mul_le_of_le_one_right (f.nonneg a) hX).trans
    exact ha.trans (exp_le_exp.mpr (by unfold first; linarith [min_le_left (x/2) (c-x/2)]))
  · apply (mul_le_of_le_one_right (f.nonneg b) hY).trans
    exact hb.trans (exp_le_exp.mpr (by unfold first; linarith [min_le_right (x/2) (c-x/2)]))

theorem cancelled (ha : f a ≤ exp (-x/2)) (hb' : c < x → f b = exp (x/2-c))
    (hX : f X ≤ 1) (hY : f Y ≤ 1) (h₀ : a*X+b*Y = 0) :
    f Y ≤ exp (first x c - x/2) := by
  rcases lt_or_ge c x with h|h
  · have he : f b*f Y = f a*f X := by
      rw [← map_mul,← map_mul,eq_neg_of_add_eq_zero_left h₀,f.map_neg]
    rw [hb' h] at he
    rw [first,min_eq_right (by linarith : c-x/2 ≤ x/2)]
    apply le_of_mul_le_mul_left _ (exp_pos (x/2-c))
    rw [he,← exp_add,show (x/2-c)+(c-x/2-x/2) = -x/2 by ring]
    exact (mul_le_of_le_one_right (f.nonneg a) hX).trans ha
  · simpa [first,min_eq_left (show x/2 ≤ c-x/2 by linarith)] using hY

include na in
theorem next_size (ha : f a ≤ exp (-x/2)) (hb : f b ≤ exp (x/2-c))
    (hb' : c < x → f b = exp (x/2-c)) (hh : f h ≤ exp (x/2-t))
    (hX : f X ≤ 1) (hY : f Y ≤ 1) (h₀ : a*X+b*Y = 0)
    (hP : f P ≤ 1) (hQ : f Q ≤ 1) :
    f (a*P+b*Q+h*Y) ≤ exp (-second x c t) := by
  have ht := cancelled f ha hb' hX hY h₀
  apply (na _ _).trans
  apply max_le
  · apply (first_size f ha hb hP hQ na).trans
    exact exp_le_exp.mpr (neg_le_neg (min_le_left _ _))
  · rw [map_mul]
    apply (mul_le_mul hh ht (f.nonneg _) (exp_pos _).le).trans
    rw [← exp_add]
    exact exp_le_exp.mpr (by
      unfold second
      linarith [min_le_right (first x c) (t-first x c)])

variable {d : ℕ} {B : Mat K d}

/-- Columns correspond to different inputs chosen for the successive
pivots at a single layer. The vanishing is given in the large field. -/
structure Columns (f : AbsoluteValue K ℝ) (B : Mat K d) (x c t : ℝ) (extra : Prop) where
  a : K
  b : K
  h : K
  X : Mat K d
  Y : Mat K d
  P : Mat K d
  Q : Mat K d
  size_a : f a ≤ exp (-x/2)
  size_b : f b ≤ exp (x/2-c)
  exact_b : extra → c < x → f b = exp (x/2-c)
  size_h : extra → f h ≤ exp (x/2-t)
  unit_X : ∀ j i, f (X j i) ≤ 1
  unit_Y : ∀ j i, f (Y j i) ≤ 1
  unit_P : ∀ j i, f (P j i) ≤ 1
  unit_Q : ∀ j i, f (Q j i) ≤ 1
  vanish : extra → ∀ i, B.mulVec (fun j => a*X j i+b*Y j i) = 0

section
open scoped Classical
variable {f : AbsoluteValue K ℝ} {e : Prop} (z : Columns f B x c t e)

def Columns.entry : Mat K d := Matrix.of fun j i =>
  if e then z.a*z.P j i + z.b*z.Q j i + z.h*z.Y j i else z.a*z.X j i + z.b*z.Y j i

theorem Columns.bound (hn : IsNonarchimedean f) (hb : B.det ≠ 0) (j i) :
    f (z.entry j i) ≤ exp (-(if e then second x c t else first x c)) := by
  rw [Columns.entry,Matrix.of_apply]
  by_cases h : e
  · have he := congrFun (all_zero hb _ (z.vanish h i)) j
    rw [if_pos h,if_pos h]
    exact next_size f hn z.size_a z.size_b (z.exact_b h) (z.size_h h)
      (z.unit_X j i) (z.unit_Y j i) he (z.unit_P j i) (z.unit_Q j i)
  · rw [if_neg h,if_neg h]
    exact first_size f z.size_a z.size_b (z.unit_X j i) (z.unit_Y j i) hn

end
end Kashihara.Joint
#print axioms Kashihara.Joint.next_size
#print axioms Kashihara.Joint.Columns.bound
