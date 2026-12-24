import Infinite

/-!
# Deleting auxiliary coordinates

The lattice argument uses the two endpoints of a short interval as
extra points. Drop these before using the bound on the number of
monomials. The data are now indexed by exactly d+2 slots. Repeated
positions may be treated by giving one of the slots coefficient zero.
-/

noncomputable section
namespace Kashihara.Polygon

variable {ι κ : Type*} {x y : κ → ℝ} {s t : ι} {b : ℝ}

lemma walk_image (f : ι → κ) {p} (hp : Walk (x ∘ f) s t p) :
    Walk x (f s) (f t) (p.map (Prod.map f f)) := by
  induction hp with
  | start => exact Walk.start
  | step _ he ih => exact Walk.step ih he

lemma score_image (f : ι → κ) (p : List (ι × ι)) :
    score x y (p.map (Prod.map f f)) = score (x ∘ f) (y ∘ f) p := by
  induction p with
  | nil => rfl
  | cons e _ ih =>
    obtain ⟨i,j⟩ := e
    simp only [List.map_cons, Prod.map_apply, score, ih]
    rfl

theorem reindex (f : ι → κ) (h : Valid x y (f s) (f t) b) :
    Valid (x ∘ f) (y ∘ f) s t b := by
  intro p q hp hq
  simpa only [score_image] using h (walk_image f hp) (walk_image f hq)

end Kashihara.Polygon

namespace Kashihara.Lattice
open Kashihara.Polygon
open Real (log)
open Widths (Z cost)
open scoped Matrix

variable {r d : ℕ} {x H : ℝ}

/-- First d entries are {x - Z_{d-1-i}/H}, then 0 and 1. -/
def seams (d : ℕ) (H x : ℝ) : Index d → ℝ :=
  Sum.elim (early d d H x) ![0,1]

def select (r d : ℕ) : Index d → Full r (Fin (d-r)) :=
  Sum.elim (fun i => if hi : i.val < r then Sum.inl (.inl ⟨i.val,hi⟩) else
    Sum.inr (.inl ⟨i.val-r,by omega⟩)) endpt

lemma select_positions (hd : admissible d r) (hH : Z (d-1) < H)
    (he : rat d H 3 ≤ x) :
    positions r d H x ∘ select r d = seams d H x := by
  funext i
  cases i with
  | inr j => rfl
  | inl i =>
    by_cases hi : i.val < r
    · simp [select,seams,positions,hi,pos,core,early]
    · have hh : 3 ≤ i.val := (sizes hd).1.trans (le_of_not_gt hi)
      have hi' := (rat_anti d ((Z_nn _).trans_lt hH) hh).trans he
      simp only [Function.comp_apply, select,seams,Sum.elim_inl,dif_neg hi,positions,
        pos,Sum.elim_inr,late,early,Nat.add_sub_of_le (le_of_not_gt hi),wrap,
        if_neg (not_lt.mpr hi')]

/-- A path certificate on the original d+2 positions and a strict
contradiction for the area criterion and the n=840 profile. -/
theorem long_seams {L V : ℝ} (hd : 39 ≤ d)
    (hH : Z (d-1) < H) (hH' : H ≤ (d:ℝ)*10^d)
    (he : rat d H 3 ≤ x) (hx : x < 1)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000) :
    ∃ N : ℕ, ∃ label : Index d → ℕ,
      0 < N ∧ label (.inr 0) = 0 ∧ label (.inr 1) = N ∧ (∀ i, label i ≤ N) ∧
      (let err := fun i => (N:ℝ)*seams d H x i - coord label i
       (∀ i, |err i| ≤ 0.248) ∧
       Valid (coord label) err (.inr 0) (.inr 1) (N*0.2483)) ∧
      100*d ≤ H/N ∧ 16*840 + 100 ≤ H/N*log 10 ∧
      ¬ 0.2488*(H/N*log 10) ≤ 0.2483*(H/N*log 10) + cost d N L V := by
  obtain ⟨r,N,j,hr,hN,h₀,h₁,hb,⟨he',hvalid⟩,hcost⟩ := infinite_long hd hH hH' he hx hl hl' hv
  refine ⟨N,j ∘ select r d,hN,h₀,h₁,fun i => hb _,?_,hcost⟩
  simp only [← select_positions hr hH he]
  exact ⟨fun i => he' _,@reindex (Index d) (Full r (Fin (d-r))) (coord j)
    (fun i => (N:ℝ)*positions r d H x i - coord j i)
    (.inr 0) (.inr 1) (N*0.2483) (select r d) (@hvalid)⟩

end Kashihara.Lattice
#print axioms Kashihara.Lattice.long_seams
