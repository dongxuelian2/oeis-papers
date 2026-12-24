import Tree
import Polygon
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# From integers at the corners to all the intervening real positions
-/

namespace Kashihara.Short
noncomputable section

lemma cast_opt (a b c n u v w z r : ℤ) :
    ((optimum a b c n u v w z r : ℤ) : ℝ) =
    optimum (a:ℝ) b c n u v w z r := by
  unfold optimum
  push_cast
  rfl

lemma cast_test (n i j k q h s : ℤ) :
    ((test n i j k q h s : ℤ) : ℝ) = test (n:ℝ) i j k q h s := by
  unfold test
  dsimp only
  rw [Int.cast_add, cast_opt, cast_opt]
  push_cast
  rfl

def avg (a x y : ℝ) : ℝ := (1-a)*x+a*y
variable {a x y z u v r : ℝ}

lemma avg_mono (ha : 0 ≤ a) (ha' : a ≤ 1) (hx : x ≤ y) (hu : u ≤ v) :
    avg a x u ≤ avg a y v :=
  add_le_add (mul_le_mul_of_nonneg_left hx (sub_nonneg.mpr ha'))
    (mul_le_mul_of_nonneg_left hu ha)

lemma avg_add (h : x ≤ avg a y z) (h' : u ≤ avg a v r) :
    x+u ≤ avg a (y+v) (z+r) := by unfold avg at *; linarith

lemma avg_max (ha : 0 ≤ a) (ha' : a ≤ 1) (h : x ≤ avg a y z) (h' : u ≤ avg a v r) :
    max x u ≤ avg a (max y v) (max z r) :=
  max_le (h.trans (avg_mono ha ha' (le_max_left _ _) (le_max_left _ _)))
    (h'.trans (avg_mono ha ha' (le_max_right _ _) (le_max_right _ _)))

lemma avg_edge (d : ℝ) (h : x = avg a y z) (h' : u = avg a v r) :
    d*(x+u) ≤ avg a (d*(y+v)) (d*(z+r)) := by
  rw [h,h']
  unfold avg
  exact le_of_eq (by ring)

lemma avg_opt {i j k n x₀ x₁ x₂ x₃ x₄ y₀ y₁ y₂ y₃ y₄ z₀ z₁ z₂ z₃ z₄ : ℝ}
    (ha : 0 ≤ a) (ha' : a ≤ 1) (h₀ : x₀ = avg a y₀ z₀)
    (h₁ : x₁ = avg a y₁ z₁) (h₂ : x₂ = avg a y₂ z₂)
    (h₃ : x₃ = avg a y₃ z₃) (h₄ : x₄ = avg a y₄ z₄) :
    optimum i j k n x₀ x₁ x₂ x₃ x₄ ≤
      avg a (optimum i j k n y₀ y₁ y₂ y₃ y₄) (optimum i j k n z₀ z₁ z₂ z₃ z₄) := by
  unfold optimum
  dsimp only
  repeat' first | apply avg_max ha ha' | apply avg_add | apply avg_edge | assumption

def ok (n i j k : ℕ) (q h s : ℝ) : Prop :=
  test (n:ℝ) i j k q h s ≤ n * 39680000000000

variable {n i j k p q e h f s : ℕ}

lemma of_point (b : point n i j k p e f) : ok n i j k p e f := by
  have hc : test (n:ℤ) i j k p e f ≤ n * (39680000000000:ℤ) := of_decide_eq_true b
  have hc' := Int.cast_le (R:=ℝ) |>.mpr hc
  rw [cast_test] at hc'
  push_cast at hc'
  exact hc'

lemma lerp (hx : x ≤ y) (hy : y ≤ z) : ∃ a : ℝ, 0 ≤ a ∧ a ≤ 1 ∧ y = avg a x z := by
  rcases (hx.trans hy).eq_or_lt with he|he
  · exact ⟨0,le_rfl,zero_le_one,by unfold avg; linarith⟩
  · have h := sub_pos.mpr he
    exact ⟨(y-x)/(z-x), div_nonneg (sub_nonneg.mpr hx) h.le,
      (div_le_one h).mpr (by linarith),by unfold avg; field_simp; ring⟩

lemma avg_le {K : ℝ} (ha : 0 ≤ a) (ha' : a ≤ 1) (hy : y ≤ K) (hz : z ≤ K)
    (hx : x ≤ avg a y z) : x ≤ K := by
  refine (hx.trans (avg_mono ha ha' hy hz)).trans_eq ?_
  unfold avg
  ring

lemma axis_q (hx : x ≤ y) (hy : y ≤ z) (b : ok n i j k x u v) (c : ok n i j k z u v) :
    ok n i j k y u v := by
  obtain ⟨a,ha,ha',rfl⟩ := lerp hx hy
  apply avg_le ha ha' b c
  unfold test
  dsimp only
  apply avg_add <;> apply avg_opt ha ha' <;> unfold avg <;> ring

lemma axis_h (hx : x ≤ y) (hy : y ≤ z) (b : ok n i j k u x v) (c : ok n i j k u z v) :
    ok n i j k u y v := by
  obtain ⟨a,ha,ha',rfl⟩ := lerp hx hy
  apply avg_le ha ha' b c
  unfold test
  dsimp only
  apply avg_add <;> apply avg_opt ha ha' <;> unfold avg <;> ring

lemma axis_s (hx : x ≤ y) (hy : y ≤ z) (b : ok n i j k u v x) (c : ok n i j k u v z) :
    ok n i j k u v y := by
  obtain ⟨a,ha,ha',rfl⟩ := lerp hx hy
  apply avg_le ha ha' b c
  unfold test
  dsimp only
  apply avg_add <;> apply avg_opt ha ha' <;> unfold avg <;> ring

def Possible (x y z : ℝ) : Prop :=
  ∃ n i j k, (0 < n ∧ n ≤ 180 ∧ i ≤ n ∧ j ≤ i ∧ k ≤ j) ∧ ok n i j k x y z

lemma inside_box (hb : box p q e h f s n i j k)
    (hx : (p:ℝ) ≤ x ∧ x ≤ q) (hy : (e:ℝ) ≤ y ∧ y ≤ h) (hz : (f:ℝ) ≤ z ∧ z ≤ s) :
    Possible x y z := by
  simp only [box,Bool.and_eq_true,decide_eq_true_eq] at hb
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨u,a⟩,b⟩,c⟩,d⟩,g⟩,l⟩,m⟩,w⟩ := hb
  exact ⟨n,i,j,k,u,axis_q hx.1 hx.2
    (axis_h hy.1 hy.2
      (axis_s hz.1 hz.2 (of_point a) (of_point b))
      (axis_s hz.1 hz.2 (of_point c) (of_point d)))
    (axis_h hy.1 hy.2
      (axis_s hz.1 hz.2 (of_point g) (of_point l))
      (axis_s hz.1 hz.2 (of_point m) (of_point w)))⟩

theorem inside_tree {t : Tree} (hb : check p q e h f s t)
    (hx : (p:ℝ) ≤ x ∧ x ≤ q) (hy : (e:ℝ) ≤ y ∧ y ≤ h) (hz : (f:ℝ) ≤ z ∧ z ≤ s) :
    Possible x y z := by
  induction t generalizing p q e h f s with
  | leaf n i j k =>
    simp only [check] at hb
    exact inside_box hb hx hy hz
  | width a l r il ir =>
    simp only [check,Bool.and_eq_true] at hb
    rcases le_total x (a:ℝ) with ha|ha
    · exact il hb.1 ⟨hx.1,ha⟩ hy hz
    · exact ir hb.2 ⟨ha,hx.2⟩ hy hz
  | slope a l r il ir =>
    simp only [check,Bool.and_eq_true] at hb
    rcases le_total y (a:ℝ) with ha|ha
    · exact il hb.1 hx ⟨hy.1,ha⟩ hz
    · exact ir hb.2 hx ⟨ha,hy.2⟩ hz
  | cut a l r il ir =>
    simp only [check,Bool.and_eq_true] at hb
    rcases le_total z (a:ℝ) with ha|ha
    · exact il hb.1 hx hy ⟨hz.1,ha⟩
    · exact ir hb.2 hx hy ⟨ha,hz.2⟩

theorem all_boxes (hx : 0 ≤ x ∧ x ≤ 1000000) (hy : 0 ≤ y ∧ y ≤ 264)
    (hz : 0 ≤ z ∧ z ≤ 16) : Possible x y z :=
  inside_tree corners (by simpa using hx) (by simpa using hy) (by simpa using hz)

end
end Kashihara.Short
#print axioms Kashihara.Short.all_boxes
