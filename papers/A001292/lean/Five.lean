import Boxes
import Mathlib.Data.Finset.Max
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Tactic.FinCases

/-!
# Upper and lower bounds on walks through five ordered columns

Repeated labels are allowed. All points in a column are first
dominated by the highest point for that sign. For a positive
horizontal displacement the column indices strictly increase.
For a vertical step use the same representative at both ends.
-/
noncomputable section
namespace Kashihara.Short

open Finset Kashihara.Polygon
open scoped Matrix

variable {ι : Type*} {x y : ι → ℝ} {l r : ι} {X Y D : Fin 5 → ℝ} {ε : ℝ}

lemma sorted_to_all (hX : Monotone X) (hl : x l = X 0) (hr : x r = X 4)
    (hc : ∀ i, ∃ a, X a = x i ∧ y i ≤ Y a + ε)
    (hd : ∀ a b, a ≤ b → D a + edge X Y a b ≤ D b)
    {p} (hp : Walk x l r p) :
    score x y p ≤ D 4 - D 0 + 2 * ε * (X 4 - X 0) := by
  classical
  have chooseTop (t : ℝ) : ∃ a, ∀ b, X b = t → X a = t ∧ Y b ≤ Y a := by
    let S := univ.filter (fun b => X b = t)
    by_cases h : S.Nonempty
    · obtain ⟨a,ha,hm⟩ := S.exists_max_image Y h
      exact ⟨a,fun b hb => ⟨(mem_filter.mp ha).2,hm b (mem_filter.mpr ⟨mem_univ _,hb⟩)⟩⟩
    · exact ⟨0,fun b hb => (h ⟨b,mem_filter.mpr ⟨mem_univ _,hb⟩⟩).elim⟩
  choose f hf using chooseTop
  have eq (i) : X (f (x i)) = x i := by
    obtain ⟨j,hj,_⟩ := hc i
    exact (hf (x i) j hj).1
  have up (i) : y i ≤ Y (f (x i)) + ε := by
    obtain ⟨j,hj,h⟩ := hc i
    exact h.trans (add_le_add_left (hf (x i) j hj).2 ε)
  let F := fun i => D (f (x i))
  have dp (i j) (hij : x i ≤ x j) :
      F i + edge x (fun b => Y (f (x b))) i j ≤ F j := by
    rcases hij.eq_or_lt with e|e
    · simp [edge,F,e]
    have h : f (x i) ≤ f (x j) := by
      by_contra! he
      have hc' := hX he.le
      rw [eq,eq] at hc'
      exact e.not_ge hc'
    have h' := hd _ _ h
    rw [edge,eq,eq] at h'
    exact h'
  have h := upper_walk up dp hp
  have h₀ := hd 0 (f (x l)) (by omega)
  have h₄ := hd (f (x r)) 4 (by omega)
  rw [edge,eq,hl,sub_self,zero_mul,add_zero] at h₀
  rw [edge,eq,hr,sub_self,zero_mul,add_zero] at h₄
  unfold F at h
  rw [hl,hr] at h
  linarith

variable {a b c n : ℝ}

lemma ordered (ha : 0 ≤ a) (hab : a ≤ b) (hbc : b ≤ c) (hc : c ≤ n) :
    Monotone ![0,a,b,c,n] := by
  intro i j h
  fin_cases i <;> fin_cases j <;> (try exact absurd h (by decide)) <;> norm_num <;> linarith

lemma potentials (a b c n y₀ y₁ y₂ y₃ y₄ : ℝ) :
    ∃ D : Fin 5 → ℝ, D 0 = 0 ∧ D 4 = optimum a b c n y₀ y₁ y₂ y₃ y₄ ∧
    ∀ i j, i ≤ j → D i + edge ![0,a,b,c,n] ![y₀,y₁,y₂,y₃,y₄] i j ≤ D j := by
  let p := a*(y₀+y₁)
  let q := max (b*(y₀+y₂)) (p+(b-a)*(y₁+y₂))
  let w := max (max (c*(y₀+y₃)) (p+(c-a)*(y₁+y₃))) (q+(c-b)*(y₂+y₃))
  let t := max (max (n*(y₀+y₄)) (p+(n-a)*(y₁+y₄)))
      (max (q+(n-b)*(y₂+y₄)) (w+(n-c)*(y₃+y₄)))
  refine ⟨![0,p,q,w,t],rfl,rfl,?_⟩
  intro i j hij
  fin_cases i <;> fin_cases j <;> (try exact absurd hij (by decide)) <;> norm_num [edge]
  all_goals
    first | exact le_rfl | exact le_max_left _ _ | exact le_max_right _ _
          | exact le_trans (le_max_left _ _) (le_max_left _ _)
          | exact le_trans (le_max_right _ _) (le_max_left _ _)
          | exact le_trans (le_max_left _ _) (le_max_right _ _)
          | exact le_trans (le_max_right _ _) (le_max_right _ _)

def Fits (x y : ι → ℝ) (a b c n y₀ y₁ y₂ y₃ y₄ ε : ℝ) : Prop :=
  ∀ i, (x i = 0 ∧ y i ≤ y₀ + ε) ∨ (x i = a ∧ y i ≤ y₁ + ε) ∨
    (x i = b ∧ y i ≤ y₂ + ε) ∨ (x i = c ∧ y i ≤ y₃ + ε) ∨
    (x i = n ∧ y i ≤ y₄ + ε)

theorem five {y₀ y₁ y₂ y₃ y₄ : ℝ}
    (ha : 0 ≤ a) (hab : a ≤ b) (hbc : b ≤ c) (hc : c ≤ n)
    (hl : x l = 0) (hr : x r = n)
    (he : Fits x y a b c n y₀ y₁ y₂ y₃ y₄ ε)
    {p} (hp : Walk x l r p) :
    score x y p ≤ optimum a b c n y₀ y₁ y₂ y₃ y₄ + 2*ε*n := by
  obtain ⟨D,h₀,h₄,hd⟩ := potentials a b c n y₀ y₁ y₂ y₃ y₄
  have hf (i) : ∃ j, ![0,a,b,c,n] j = x i ∧ y i ≤ ![y₀,y₁,y₂,y₃,y₄] j + ε := by
    rcases he i with h|h|h|h|h
    · exact ⟨0,h.1.symm,h.2⟩
    · exact ⟨1,h.1.symm,h.2⟩
    · exact ⟨2,h.1.symm,h.2⟩
    · exact ⟨3,h.1.symm,h.2⟩
    · exact ⟨4,h.1.symm,h.2⟩
  have h := sorted_to_all (ordered ha hab hbc hc) hl hr hf hd hp
  simpa [h₀,h₄] using h

end Kashihara.Short
#print axioms Kashihara.Short.five
