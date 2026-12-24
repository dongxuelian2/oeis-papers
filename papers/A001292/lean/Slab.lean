import Five
import Envelope

/-!
# The certified box bound with the physical scales restored

In the first and last columns we use the entire anchor intervals.
The middle three ordinates may differ from the model by 0.00005.
-/

noncomputable section
namespace Kashihara.Short
open Kashihara.Polygon

def span (a b c n x t u v w : ℝ) : ℝ :=
  optimum a b c n x u v w 0 + optimum a b c n 0 (-u) (-v) (-w) (t-x)

lemma mul_optimum {s : ℝ} (hs : 0 ≤ s) (a b c n u v w z r : ℝ) :
    s * optimum a b c n u v w z r =
    optimum a b c n (s*u) (s*v) (s*w) (s*z) (s*r) := by
  simp only [optimum,mul_add,mul_max_of_nonneg _ _ hs,mul_left_comm s]

lemma mul_span {s : ℝ} (hs : 0 ≤ s) (a b c n x t u v w : ℝ) :
    s * span a b c n x t u v w = span a b c n (s*x) (s*t) (s*u) (s*v) (s*w) := by
  rw [span,mul_add, mul_optimum hs, mul_optimum hs, mul_zero, mul_neg, mul_neg,
    mul_neg,mul_sub,span]

def unscaled (n i j k q h x : ℝ) : ℝ :=
  span (n-i) (n-j) (n-k) n (n*x) (n*q/1000)
    (n*x+i-n*q) (n*x+j-n*(q*(1-h)/10)) (n*x+k-n*(q*(1-2*h)/100))

lemma to_test (n i j k q h s : ℝ) :
    160000000000000 * unscaled n i j k q h (q*s/16000) =
      test n i j k (1000000*q) (10000*h) s := by
  unfold unscaled
  rw [mul_span (by norm_num : (0:ℝ) ≤ 160000000000000)]
  change _ = span (n-i) (n-j) (n-k) n _ _ _ _ _
  congr 1 <;> push_cast <;> ring

theorem models {x q h : ℝ} (hq : 0 < q) (hq' : q ≤ 1) (hh : 0 ≤ h)
    (hh' : h ≤ 0.0264) (hx : 0 ≤ x) (hx' : x ≤ q/1000) :
    ∃ n i j k : ℕ, (0 < n ∧ n ≤ 180 ∧ i ≤ n ∧ j ≤ i ∧ k ≤ j) ∧
      unscaled n i j k q h x ≤ n*0.248 := by
  let s := 16000*x/q
  have hs : 0 ≤ s := by unfold s; positivity
  have hs' : s ≤ 16 := (div_le_iff₀ hq).mpr (by linarith)
  obtain ⟨n,i,j,k,b,g⟩ := all_boxes (x:=1000000*q) (y:=10000*h)
    ⟨by positivity,by linarith⟩ ⟨by positivity,by linarith⟩ ⟨hs,hs'⟩
  have hx₀ : q*s/16000 = x := by
    unfold s
    field_simp
  have he := to_test n i j k q h s
  rw [hx₀] at he
  unfold ok at g
  exact ⟨n,i,j,k,b,by linarith⟩

variable {ι : Type*} {X Y : ι → ℝ} {l r : ι} {a b c n x t u v w : ℝ}

def Inside (X Y : ι → ℝ) (a b c n x t u v w : ℝ) : Prop :=
  ∀ i, (X i = 0 ∧ 0 ≤ Y i ∧ Y i ≤ x) ∨
    (X i = a ∧ |Y i - u| ≤ 0.00005) ∨ (X i = b ∧ |Y i - v| ≤ 0.00005) ∨
    (X i = c ∧ |Y i - w| ≤ 0.00005) ∨
    (X i = n ∧ x-t ≤ Y i ∧ Y i ≤ 0)

lemma fits_both (hi : Inside X Y a b c n x t u v w) :
    Fits X Y a b c n x u v w 0 0.00005 ∧
    Fits X (fun i => -Y i) a b c n 0 (-u) (-v) (-w) (t-x) 0.00005 := by
  constructor <;> intro i <;> rcases hi i with h|h|h|h|h
  all_goals
    first
    | exact Or.inl ⟨h.1,by linarith [h.2.1,h.2.2]⟩
    | exact Or.inr (Or.inl ⟨h.1,by linarith [(abs_le.mp h.2).1,(abs_le.mp h.2).2]⟩)
    | exact Or.inr (Or.inr (Or.inl ⟨h.1,by linarith [(abs_le.mp h.2).1,(abs_le.mp h.2).2]⟩))
    | exact Or.inr (Or.inr (Or.inr (Or.inl ⟨h.1,by linarith [(abs_le.mp h.2).1,(abs_le.mp h.2).2]⟩)))
    | exact Or.inr (Or.inr (Or.inr (Or.inr ⟨h.1,by linarith [h.2.1,h.2.2]⟩)))

theorem slab (ha : 0 ≤ a) (hab : a ≤ b) (hbc : b ≤ c) (hc : c ≤ n)
    (hl : X l = 0) (hr : X r = n)
    (hi : Inside X Y a b c n x t u v w)
    (h : span a b c n x t u v w ≤ n*0.248) :
    Valid X Y l r (n*0.2483) := by
  obtain ⟨hp,hm⟩ := fits_both hi
  intro p q ep eq
  have hp' := five ha hab hbc hc hl hr hp ep
  have hm' := five ha hab hbc hc hl hr hm eq
  rw [neg_score] at hm'
  unfold span at h
  linarith

end Kashihara.Short
#print axioms Kashihara.Short.models
#print axioms Kashihara.Short.slab
