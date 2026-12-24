import Envelope

noncomputable section
namespace Kashihara.Polygon
open Finset

/-!
# Trapezoidal envelopes and triangular enlargements

The definitions include the boundary cases l = 0 and r = 1. Division
by zero in Lean makes the corresponding slope disappear. We integrate
each excess on just one side of the strip, according to its sign.
-/

def roof (l r z : ℝ) : ℝ :=
  1 - max (l-z) 0 / l - max (z-r) 0 / (1-r)

def primitive (l r z : ℝ) : ℝ :=
  2*z + (max (l-z) 0)^2 / l - (max (z-r) 0)^2 / (1-r)

lemma hinge (a b : ℝ) (h : a ≤ b) :
    max b 0 ^ 2 - max a 0 ^ 2 ≤ (b-a)*(max a 0 + max b 0) := by
  have h' : max b 0 - max a 0 ≤ b-a := by
    by_cases ha : 0 ≤ a
    · rw [max_eq_left ha,max_eq_left (ha.trans h)]
    · rw [max_eq_right (not_le.mp ha).le]
      rcases le_total 0 b with hb|hb
      · rw [max_eq_left hb]
        linarith
      · rw [max_eq_right hb]
        linarith
  linarith [mul_le_mul_of_nonneg_right h' (add_nonneg (le_max_right a 0) (le_max_right b 0))]

variable {l r a b : ℝ}

lemma roof_nonneg (hl : 0 ≤ l) (hlr : l ≤ r) (hr : r ≤ 1) (ha : 0 ≤ a) (ha' : a ≤ 1) :
    0 ≤ roof l r a := by
  unfold roof
  rcases le_total l a with h|h
  · rw [max_eq_right (sub_nonpos.mpr h),zero_div,sub_zero]
    by_cases e : r = 1
    · simp [e]
    · apply sub_nonneg.mpr
      rw [div_le_iff₀ (sub_pos.mpr (lt_of_le_of_ne hr e))]
      exact max_le (by linarith) (by linarith)
  · rw [max_eq_right (sub_nonpos.mpr (h.trans hlr)),zero_div,sub_zero]
    by_cases e : l = 0
    · simp [e]
    · apply sub_nonneg.mpr
      rw [div_le_iff₀ (lt_of_le_of_ne hl (Ne.symm e))]
      exact max_le (by linarith) (by linarith)

lemma roof_le_one (hl : 0 ≤ l) (hr : r ≤ 1) (x : ℝ) : roof l r x ≤ 1 := by
  unfold roof
  linarith [div_nonneg (le_max_right (l-x) 0) hl,
    div_nonneg (le_max_right (x-r) 0) (sub_nonneg.mpr hr)]

lemma plateau (ha : l ≤ a) (hb : a ≤ r) : roof l r a = 1 := by
  simp [roof, max_eq_right (sub_nonpos.mpr ha), max_eq_right (sub_nonpos.mpr hb)]

lemma roof_chord (hl : 0 ≤ l) (hr : r ≤ 1) (hab : a ≤ b) :
    (b-a)*(roof l r a + roof l r b) ≤ primitive l r b - primitive l r a := by
  have e := div_le_div_of_nonneg_right (hinge (l-b) (l-a) (by linarith)) hl
  have e' := div_le_div_of_nonneg_right (hinge (a-r) (b-r) (by linarith))
    (sub_nonneg.mpr hr)
  unfold roof primitive
  simp only [div_eq_mul_inv] at e e' ⊢
  linarith

lemma sq_div_self (a : ℝ) : a^2/a = a := by
  by_cases h : a = 0
  · simp [h]
  · field_simp

theorem roof_majorant (hl : 0 ≤ l) (hlr : l ≤ r) (hr : r ≤ 1) :
    Majorant (roof l r) (1 + (r-l)) := by
  refine ⟨roof_nonneg hl hlr hr le_rfl zero_le_one,
    roof_nonneg hl hlr hr zero_le_one le_rfl,primitive l r,?_,
    fun _ _ hab => roof_chord hl hr hab⟩
  unfold primitive
  rw [max_eq_right (sub_nonpos.mpr (hlr.trans hr)),max_eq_left (sub_nonneg.mpr hr),
    sub_zero,max_eq_left hl,max_eq_right (sub_nonpos.mpr (hl.trans hlr)),
    sq_div_self,sq_div_self]
  simp
  ring

variable {ι : Type*} [Fintype ι] {u x y : ι → ℝ} {s t : ι} {N h w : ℝ}

/-- Add tents of heights e i centered at the u i. -/
def enlarged (u e : ι → ℝ) (h l r z : ℝ) : ℝ :=
  h*roof l r z + ∑ i, e i * roof (u i) (u i) z

theorem enlarged_bound {e : ι → ℝ} (hu : ∀ i, 0 ≤ u i ∧ u i ≤ 1)
    (hl : 0 ≤ l) (hlr : l ≤ r) (hr : r ≤ 1) (hh : 0 ≤ h) (he : ∀ i, 0 ≤ e i) :
    Majorant (enlarged u e h l r) (h*(1 + (r-l)) + ∑ i, e i) ∧
      ∀ i, h*roof l r (u i) + e i ≤ enlarged u e h l r (u i) := by
  have top (i : ι) : Majorant (fun z => e i * roof (u i) (u i) z) (e i) := by
    simpa using ((roof_majorant (hu i).1 le_rfl (hu i).2).smul (he i))
  refine ⟨((roof_majorant hl hlr hr).smul hh).add
    (Majorant.sum (f:=fun i z => e i * roof (u i) (u i) z) fun i _ => top i), ?_⟩
  intro i
  apply add_le_add_right
  have hs : e i * roof (u i) (u i) (u i) ≤ ∑ j, e j * roof (u j) (u j) (u i) :=
    single_le_sum (fun j _ => mul_nonneg (he j)
      (roof_nonneg (hu j).1 le_rfl (hu j).2 (hu i).1 (hu i).2)) (mem_univ i)
  rwa [plateau le_rfl le_rfl,mul_one] at hs

theorem strip {e : ι → ℝ} (hN : 0 < N) (hx : x s = 0) (hx' : x t = N)
    (hu : ∀ i, 0 ≤ u i ∧ u i ≤ 1)
    (hs : ∀ i, x i + y i = N*u i)
    (hord : ∀ i k, x i < x k → u i ≤ u k)
    (hl : 0 ≤ l) (hlr : l ≤ r) (hr : r ≤ 1) (hspan : r-l ≤ 0.001)
    (hh : 0 ≤ h) (hw : 0 ≤ w) (he : ∀ i, 0 ≤ e i)
    (budget : h + w + (∑ i, e i) ≤ 0.248)
    (hy : ∀ i, -roof l r (u i)*w - e i ≤ y i ∧ y i ≤ roof l r (u i)*h + e i) :
    Valid x y s t (N*0.2483) := by
  let p := fun i => if 0 ≤ y i then e i else 0
  let m := fun i => if 0 ≤ y i then 0 else e i
  have hp (i) : 0 ≤ p i := by unfold p; split <;> simp [he]
  have hm (i) : 0 ≤ m i := by unfold m; split <;> simp [he]
  have cost : (∑ i, p i) + (∑ i, m i) = ∑ i, e i := by
    rw [← sum_add_distrib]
    exact sum_congr rfl (by intro i _; unfold p m; split <;> simp)
  obtain ⟨up,hup⟩ := enlarged_bound hu hl hlr hr hh hp
  obtain ⟨lo,hlo⟩ := enlarged_bound hu hl hlr hr hw hm
  have h₀ (i) := roof_nonneg hl hlr hr (hu i).1 (hu i).2
  have up' (i) : y i ≤ enlarged u p h l r (u i) := by
    apply le_trans _ (hup i)
    unfold p
    split <;> linarith [(hy i).2,mul_nonneg hh (h₀ i)]
  have lo' (i) : -y i ≤ enlarged u m w l r (u i) := by
    apply le_trans _ (hlo i)
    unfold m
    split <;> linarith [(hy i).1,mul_nonneg hw (h₀ i)]
  have cap : (h*(1+(r-l)) + ∑ i, p i) + (w*(1+(r-l)) + ∑ i, m i) ≤ 0.2483 := by
    linarith [mul_le_mul_of_nonneg_left hspan (add_nonneg hh hw),
      sum_nonneg (s:=univ) (fun i _ => he i)]
  intro p₁ p₂ e₁ e₂
  exact (sheared hN hx hx' hu hs hord up lo up' lo' e₁ e₂).trans
    (mul_le_mul_of_nonneg_left cap hN.le)

end Kashihara.Polygon
#print axioms Kashihara.Polygon.strip
