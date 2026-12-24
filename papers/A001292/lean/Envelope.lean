import Hull

noncomputable section
namespace Kashihara.Polygon
open Finset

/-!
# Area bounds after the shear from labels to positions

A function has an upper trapezoid bound when each of its chords is
controlled by the difference of a single primitive. This is all that
is needed to majorize the scores of all walks. A walk may visit points
with the same label in any order. We deal with ties by moving every
visit to the top (or bottom) of its column before undoing the shear.
-/

def Majorant (f : ℝ → ℝ) (c : ℝ) : Prop :=
  0 ≤ f 0 ∧ 0 ≤ f 1 ∧ ∃ g : ℝ → ℝ, g 1 - g 0 = c ∧
    ∀ a b, a ≤ b → (b-a)*(f a+f b) ≤ g b - g a

variable {f g : ℝ → ℝ} {c d : ℝ}

theorem Majorant.add (hf : Majorant f c) (hg : Majorant g d) :
    Majorant (fun x => f x + g x) (c+d) := by
  obtain ⟨h₀,h₁,F,hF,h⟩ := hf
  obtain ⟨i₀,i₁,G,hG,k⟩ := hg
  exact ⟨add_nonneg h₀ i₀,add_nonneg h₁ i₁,fun x => F x + G x,
    by linarith,fun a b h' => by linarith [h a b h',k a b h']⟩

theorem Majorant.smul (hf : Majorant f c) {r : ℝ} (hr : 0 ≤ r) :
    Majorant (fun x => r*f x) (r*c) := by
  obtain ⟨h₀,h₁,F,hF,h⟩ := hf
  exact ⟨mul_nonneg hr h₀,mul_nonneg hr h₁,fun x => r*F x,
    by rw [← mul_sub,hF],fun a b h' =>
      by linarith [mul_le_mul_of_nonneg_left (h a b h') hr]⟩

theorem Majorant.sum {α : Type*} {T : Finset α} {f : α → ℝ → ℝ} {c : α → ℝ}
    (h : ∀ i ∈ T, Majorant (f i) (c i)) :
    Majorant (fun x => ∑ i ∈ T, f i x) (∑ i ∈ T, c i) := by
  classical
  induction T using Finset.induction_on with
  | empty =>
    simp only [sum_empty]
    exact ⟨le_rfl,le_rfl,fun _ => 0,by simp,by simp⟩
  | @insert i T hi ih =>
    simp only [sum_insert hi]
    exact (h i (mem_insert_self _ _)).add (ih fun k hk => h k (mem_insert_of_mem hk))

/-- Oriented trapezoid bound in the label coordinates. The number s
is +1 for the upper boundary and -1 after reflecting the ordinates. -/
lemma segment {N s a b x y z w : ℝ} (hN : 0 < N) (hab : a ≤ b)
    (hx : x + s*z = N*a) (hy : y + s*w = N*b)
    (hz : z ≤ f a) (hw : w ≤ f b)
    (h : ∀ a b, a ≤ b → (b-a)*(f a+f b) ≤ g b - g a) :
    (y-x)*(z+w) ≤ (N*g b-s*w^2) - (N*g a-s*z^2) := by
  have he := mul_le_mul_of_nonneg_left
    ((mul_le_mul_of_nonneg_left (add_le_add hz hw) (sub_nonneg.mpr hab)).trans
       (h a b hab)) hN.le
  rw [show y = N*b - s*w by linarith, show x = N*a - s*z by linarith]
  linarith

variable {ι : Type*} [Fintype ι] {x y u : ι → ℝ} {l r : ι} {N : ℝ}

theorem walk_bound {s : ℝ} (hN : 0 < N)
    (hx : x l = 0) (hx' : x r = N)
    (hu : ∀ i, 0 ≤ u i ∧ u i ≤ 1)
    (hs : ∀ i, x i + s*y i = N*u i)
    (hord : ∀ i k, x i < x k → u i ≤ u k)
    (hf : Majorant f c) (hy : ∀ i, y i ≤ f (u i))
    {p} (hp : Walk x l r p) : score x y p ≤ N*c := by
  classical
  obtain ⟨hf₀,hf₁,G,hG,h⟩ := hf
  have top (i : ι) : ∃ k, x k = x i ∧ ∀ a, x a = x i → y a ≤ y k := by
    obtain ⟨k,hk,hmax⟩ := (univ.filter fun a => x a = x i).exists_max_image y
      ⟨i,mem_filter.mpr ⟨mem_univ _,rfl⟩⟩
    exact ⟨k,(mem_filter.mp hk).2,fun a ha => hmax a (mem_filter.mpr ⟨mem_univ _,ha⟩)⟩
  choose t ht hmax using top
  have coord' (i) : x i + s*y (t i) = N*u (t i) := by
    simpa only [ht i] using hs (t i)
  have inc (i k) (hik : x i ≤ x k) : u (t i) ≤ u (t k) := by
    rcases hik.eq_or_lt with he|hlt
    · have same : y (t i) = y (t k) :=
        le_antisymm (hmax k _ ((ht i).trans he)) (hmax i _ ((ht k).trans he.symm))
      apply le_of_mul_le_mul_left _ hN
      rw [← coord', ← coord',he,same]
    · exact hord _ _ (by simpa only [ht] using hlt : x (t i) < x (t k))
  let F := fun i => N*G (u (t i)) - s*(y (t i))^2
  have dp (i k) (hik : x i ≤ x k) :
      F i + edge x (fun i => y (t i)) i k ≤ F k :=
    (le_sub_iff_add_le').mp (segment hN (inc i k hik)
      (coord' i) (coord' k) (hy _) (hy _) h)
  have eq := upper_walk (eps:=0) (fun i => (hmax i i rfl).trans (le_add_of_nonneg_right le_rfl))
    dp hp
  have left := segment hN (hu (t l)).1 (s:=s) (x:=0) (z:=0)
    (by ring) (coord' l) hf₀ (hy _) h
  have right := segment hN (hu (t r)).2 (s:=s) (y:=N) (w:=0)
    (coord' r) (by ring) (hy _) hf₁ h
  rw [hx] at left
  rw [hx'] at right
  rw [← hG]
  unfold F at eq
  linarith

omit [Fintype ι] in
lemma neg_score (x y : ι → ℝ) (p : List (ι × ι)) :
    score x (fun i => -y i) p = -score x y p := by
  induction p with
  | nil => simp [score]
  | cons ij p ih =>
    rcases ij with ⟨i,j⟩
    rw [score,score,ih]
    unfold edge
    ring

theorem sheared (hN : 0 < N) (hx : x l = 0) (hx' : x r = N)
    (hu : ∀ i, 0 ≤ u i ∧ u i ≤ 1)
    (hs : ∀ i, x i + y i = N*u i)
    (hord : ∀ i k, x i < x k → u i ≤ u k)
    (hf : Majorant f c) (hg : Majorant g d)
    (hy : ∀ i, y i ≤ f (u i)) (hy' : ∀ i, -y i ≤ g (u i)) :
    Valid x y l r (N*(c+d)) := by
  intro p q hp hq
  have a := walk_bound (s:=1) hN hx hx' hu (fun i => by simpa using hs i) hord hf hy hp
  have b := walk_bound (s:=-1) hN hx hx' hu (fun i => by simpa using hs i) hord hg hy' hq
  rw [neg_score] at b
  linarith

end Kashihara.Polygon
#print axioms Kashihara.Polygon.sheared
