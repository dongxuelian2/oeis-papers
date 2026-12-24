import Fibre

/-!
# A simpler subbody using one large height among the first three

Take two distinct exceptional coordinates a and b. Reserve a fixed
δ for |y_b|. Coordinate a receives all the slack from translating a
box, at most c. The remaining r coordinates have side lengths c
except coordinate g whose length is W c.
-/

noncomputable section
namespace Kashihara.Lattice

open MeasureTheory Finset
open scoped ENNReal

section Lengths
variable {J : Type*} [Fintype J] [DecidableEq J]

def lengths (B G : J) (c δ W : ℝ) (i : J) : ℝ :=
  (if i = G then W else 1) * (if i = B then 2*δ else c)

lemma lengths_prod (B G : J) (c δ W : ℝ) :
    ∏ i, lengths B G c δ W i =
      W * (2*δ * c^(Fintype.card J-1)) := by
  simp only [lengths, prod_mul_distrib, prod_ite_eq', mem_univ, ↓reduceIte]
  rw [← mul_prod_erase _ (fun i => if i = B then 2*δ else c) (mem_univ B), if_pos rfl]
  have h : ∏ i ∈ Finset.univ.erase B, (if i = B then 2*δ else c) =
      ∏ _i ∈ Finset.univ.erase B, c :=
    prod_congr rfl (fun i hi => if_neg (mem_erase.mp hi).1)
  rw [h,prod_const,card_erase_of_mem (mem_univ B),card_univ]

def start (B G : J) (δ W t : ℝ) (i : J) : ℝ :=
  if i = B then -δ else -(if i = G then W else 1)*t

def stop (B G : J) (c δ W t : ℝ) (i : J) : ℝ :=
  if i = B then δ else (if i = G then W else 1)*(c-t)

omit [Fintype J] in
lemma start_cont (B G : J) (δ W : ℝ) : Continuous (start B G δ W) := by
  apply continuous_pi
  intro i
  by_cases hi : i = B <;> simp only [start,hi, ↓reduceIte] <;> fun_prop

omit [Fintype J] in
lemma stop_cont (B G : J) (c δ W : ℝ) : Continuous (stop B G c δ W) := by
  apply continuous_pi
  intro i
  by_cases hi : i = B <;> simp only [stop,hi, ↓reduceIte] <;> fun_prop

omit [Fintype J] in
lemma side {B G : J} (h : B ≠ G) (c δ W t : ℝ) (i : J) :
    stop B G c δ W t i - start B G δ W t i = lengths B G c δ W i := by
  by_cases hi : i = B
  · simp only [start,stop,lengths,hi,if_pos,if_neg h]
    ring
  · simp only [start,stop,lengths,if_neg hi]
    ring

end Lengths

variable {r : ℕ} {F : Finset (Index r)} {lam : Index r → ℝ} {a b g : Index r}
    {c δ W : ℝ}

lemma box_mem (ha : a ∈ F) (hb : b ∈ F) (hba : b ≠ a) (hga : g ≠ a)
    (hδ : 0 ≤ δ) (hlam : ∀ i, 0 ≤ lam i) (hg : W ≤ lam g)
    (hone : ∀ i, i ≠ a → i ≠ b → i ≠ g → 1 ≤ lam i)
    (v : Others a → ℝ) (t u : ℝ)
    (ht : (t,v) ∈ sweep c (start ⟨b,hba⟩ ⟨g,hga⟩ δ W)
      (stop ⟨b,hba⟩ ⟨g,hga⟩ c δ W))
    (hu : (u,v) ∈ sweep c (start ⟨b,hba⟩ ⟨g,hga⟩ δ W)
      (stop ⟨b,hba⟩ ⟨g,hga⟩ c δ W)) (_htu : t ≤ u) (z : ℝ) (hz : |z| ≤ u-t) :
    (separate a).symm (z,v) ∈ body F lam (c+δ) := by
  let e : Index r → ℝ := fun i => (if i = a then |z| else 0) + (if i = b then δ else 0)
  have hu₀ : 0 ≤ c-u := sub_nonneg.mpr hu.1.2
  have ht₀ : 0 ≤ t := ht.1.1
  refine ⟨c-u,t,e,hu₀,ht₀,?_,?_,?_,?_⟩
  · intro i
    unfold e
    split_ifs <;> positivity
  · intro i hi
    simp [e,show i ≠ a by rintro rfl; contradiction,
      show i ≠ b by rintro rfl; contradiction]
  · simp only [e, sum_add_distrib, sum_ite_eq', mem_univ, ↓reduceIte]
    linarith
  intro i
  have le₀ := mul_nonneg (hlam i) ht₀
  have ge₀ := mul_nonneg (hlam i) hu₀
  by_cases hi : i = a
  · subst i
    rw [separate_main]
    simp only [e, if_pos, if_neg hba.symm, add_zero]
    constructor <;> linarith [neg_abs_le z,le_abs_self z]
  rw [separate_other a z v i hi]
  have e₁ := ht.2.1 ⟨i,hi⟩
  have e₂ := hu.2.2 ⟨i,hi⟩
  simp only [start,stop,Subtype.mk.injEq] at e₁ e₂
  by_cases hi' : i = b
  · rw [if_pos hi'] at e₁ e₂
    simp only [e,if_neg hi, if_pos hi', zero_add]
    constructor <;> linarith
  rw [if_neg hi'] at e₁ e₂
  have he : (if i = g then W else 1) ≤ lam i := by
    split_ifs with he
    · exact he.symm ▸ hg
    · exact hone i hi hi' he
  simp only [e,if_neg hi, if_neg hi', add_zero, sub_zero]
  constructor <;> linarith [mul_le_mul_of_nonneg_right he ht₀,mul_le_mul_of_nonneg_right he hu₀]

theorem swept_volume (ha : a ∈ F) (hb : b ∈ F) (hba : b ≠ a) (hga : g ≠ a)
    (hbg : b ≠ g) (hc : 0 ≤ c) (hδ : 0 ≤ δ) (hW : 0 ≤ W)
    (hlam : ∀ i, 0 ≤ lam i) (hg : W ≤ lam g)
    (hone : ∀ i, i ≠ a → i ≠ b → i ≠ g → 1 ≤ lam i) :
    ENNReal.ofReal (4*δ*W*c^(r+1)) ≤ volume (body F lam (c+δ)) := by
  let B : Others a := ⟨b,hba⟩
  let G : Others a := ⟨g,hga⟩
  have h : B ≠ G := fun e => hbg (congrArg Subtype.val e)
  have bound := fibre_bound a (body F lam (c+δ))
    (start_cont B G δ W) (stop_cont B G c δ W) (side h c δ W)
    (box_mem ha hb hba hga hδ hlam hg hone)
  have hn : Fintype.card (Others a) - 1 = r := by
    have hp := Fintype.card_subtype_compl (fun i => i = a)
    have h₁ : Fintype.card {i : Index r // i = a} = 1 := Fintype.card_unique
    have h₂ : Fintype.card (Index r) = r + 2 := by simp [Index]
    exact (congrArg (fun n : ℕ => n - 1) hp).trans (by rw [h₁,h₂]; omega)
  have hw : ∀ i ∈ Finset.univ, 0 ≤ lengths B G c δ W i := by
    intro i _
    unfold lengths
    split_ifs <;> positivity
  rw [← ENNReal.ofReal_prod_of_nonneg hw,lengths_prod,hn,
    ← ENNReal.ofReal_mul hc, ← ENNReal.ofReal_ofNat (n:=2),
    ← ENNReal.ofReal_mul (by norm_num)] at bound
  convert bound using 2
  ring

end Kashihara.Lattice
#print axioms Kashihara.Lattice.swept_volume
