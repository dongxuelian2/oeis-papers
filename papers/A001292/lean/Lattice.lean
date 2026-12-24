import Mathlib.Algebra.Module.ZLattice.Basic
import Mathlib.MeasureTheory.Group.GeometryOfNumbers
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.ToLin
import Energy

noncomputable section
namespace Kashihara.Lattice
open Matrix Module MeasureTheory Finset
open scoped ENNReal Matrix

/-!
# A lattice point for the long-cut case

We apply the Minkowski theorem in Mathlib to the inverse image of a
body under a real matrix. The integer input uses -nᵢ, -j, N, in that
order. The volume inequality for this body is a hypothesis.
-/

theorem matrix_minkowski {ι : Type*} [Fintype ι] [DecidableEq ι]
    (M : Matrix ι ι ℝ) (B : Set (ι → ℝ))
    (hd : M.det ≠ 0) (hs : ∀ x ∈ B, -x ∈ B) (hc : Convex ℝ B)
    (hv : ENNReal.ofReal (|M.det| * 2^(Fintype.card ι)) < volume B) :
    ∃ z : ι → ℤ, z ≠ 0 ∧ M *ᵥ (fun i => (z i : ℝ)) ∈ B := by
  let A := Matrix.toLin' M
  have hA : LinearMap.det A ≠ 0 := by simpa [A] using hd
  let b := Pi.basisFun ℝ ι
  have hv' : volume (ZSpan.fundamentalDomain b) * 2^finrank ℝ (ι → ℝ) <
      volume (A ⁻¹' B) := by
    have hb : Matrix.of b = (1 : Matrix ι ι ℝ) := by
      ext i j
      simp [b, Pi.basisFun_apply, Matrix.one_apply, Pi.single_apply, eq_comm]
    rw [ZSpan.volume_fundamentalDomain, hb, det_one, abs_one, ENNReal.ofReal_one, one_mul,
        finrank_pi, Measure.addHaar_preimage_linearMap volume hA, abs_inv]
    have key := ENNReal.mul_lt_mul_right
      (ENNReal.ofReal_ne_zero_iff.mpr (inv_pos.mpr (abs_pos.mpr hd)))
      ENNReal.ofReal_ne_top hv
    dsimp only [A]
    rw [LinearMap.det_toLin']
    rwa [← ENNReal.ofReal_mul (inv_pos.mpr (abs_pos.mpr hd)).le,
       ← mul_assoc, inv_mul_cancel₀ (abs_ne_zero.mpr hd), one_mul,
       ENNReal.ofReal_pow (by norm_num), ENNReal.ofReal_ofNat] at key
  have symm : ∀ x ∈ A ⁻¹' B, -x ∈ A ⁻¹' B := by
    intro x hx
    rw [Set.mem_preimage, map_neg]
    exact hs (A x) hx
  have : Countable (Submodule.span ℤ (Set.range b)).toAddSubgroup :=
    inferInstanceAs (Countable (Submodule.span ℤ (Set.range b)))
  obtain ⟨⟨x,hx⟩,hne,hmem⟩ := exists_ne_zero_mem_lattice_of_measure_mul_two_pow_lt_measure
    (ZSpan.isAddFundamentalDomain' b volume) symm (hc.linear_preimage A) hv'
  have repr (i) : ∃ j : ℤ, (j : ℝ) = x i :=
    (b.mem_span_iff_repr_mem ℤ x).mp hx i
  choose z hz using repr
  have he : (fun i => (z i : ℝ)) = x := funext hz
  refine ⟨z, ?_, ?_⟩
  · intro h
    apply hne
    apply Subtype.ext
    simpa [h] using! he.symm
  · rw [he]
    exact hmem

abbrev Index (r : ℕ) := Fin r ⊕ Fin 2
variable {r : ℕ}

def mat (u : Fin r → ℝ) (x q : ℝ) : Matrix (Index r) (Index r) ℝ :=
  fromBlocks 1 (Matrix.of (fun i => ![0, u i])) 0 !![1, x; 1, x-q]

theorem determinant (u : Fin r → ℝ) (x q : ℝ) : (mat u x q).det = -q := by
  rw [mat, det_fromBlocks_zero₂₁, det_one, det_fin_two]
  simp

theorem coords (u : Fin r → ℝ) (x q : ℝ) (v : Index r → ℝ) :
    mat u x q *ᵥ v =
      Sum.elim (fun i => v (.inl i) + u i * v (.inr 1))
               ![v (.inr 0) + x * v (.inr 1),v (.inr 0) + (x-q) * v (.inr 1)] := by
  rw [mat, fromBlocks_mulVec, one_mulVec, zero_mulVec, zero_add]
  funext i
  cases i with
  | inl i => simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  | inr j =>
    fin_cases j <;> simp [dotProduct, Fin.sum_univ_two]

/-- The exceptional coordinates in F can have nonnegative excesses.
The sum of all excesses plus the span is at most a. -/
def body (F : Finset (Index r)) (lam : Index r → ℝ) (a : ℝ) :
    Set (Index r → ℝ) :=
  {y | ∃ (h l : ℝ) (e : Index r → ℝ), 0 ≤ h ∧ 0 ≤ l ∧ (∀ i, 0 ≤ e i) ∧
    (∀ i ∉ F, e i = 0) ∧ h+l + (∑ i, e i) ≤ a ∧
    (∀ i, -lam i*l - e i ≤ y i ∧ y i ≤ lam i*h + e i)}

lemma symmetric {F : Finset (Index r)} {lam : Index r → ℝ} {a : ℝ} :
    ∀ y ∈ body F lam a, -y ∈ body F lam a := by
  rintro y ⟨h,l,e,hh,hl,he,hF,hs,hy⟩
  refine ⟨l,h,e,hl,hh,he,hF,by linarith,fun i => ?_⟩
  rw [Pi.neg_apply]
  constructor <;> linarith [(hy i).1,(hy i).2]

theorem convex (F : Finset (Index r)) (lam : Index r → ℝ) (a : ℝ) :
    Convex ℝ (body F lam a) := by
  rintro y ⟨h,l,e,hh,hl,he,hF,hs,hy⟩ z ⟨h',l',e',hh',hl',he',hF',hs',hz⟩
    t u ht hu hv
  refine ⟨t*h+u*h',t*l+u*l',fun i => t*e i+u*e' i,by positivity,by positivity,?_,?_,?_,?_⟩
  · exact fun i => add_nonneg (mul_nonneg ht (he i)) (mul_nonneg hu (he' i))
  · intro i hi
    simp [hF i hi,hF' i hi]
  · rw [sum_add_distrib, ← mul_sum, ← mul_sum]
    linarith [mul_le_mul_of_nonneg_left hs ht, mul_le_mul_of_nonneg_left hs' hu,
      congrArg (fun z => z * a) hv]
  · intro i
    simp only [Pi.add_apply,Pi.smul_apply,smul_eq_mul]
    constructor
    · linarith [mul_le_mul_of_nonneg_left (hy i).1 ht,mul_le_mul_of_nonneg_left (hz i).1 hu]
    · linarith [mul_le_mul_of_nonneg_left (hy i).2 ht,mul_le_mul_of_nonneg_left (hz i).2 hu]

theorem bounded {F : Finset (Index r)} {lam y : Index r → ℝ} {a : ℝ}
    (hlam : ∀ i, lam i ≤ 1) (hy : y ∈ body F lam a) : ∀ i, |y i| ≤ a := by
  obtain ⟨h,l,e,hh,hl,he,_,hs,hy⟩ := hy
  intro i
  have t : e i ≤ ∑ k, e k := single_le_sum (fun j _ => he j) (mem_univ i)
  exact abs_le.mpr ⟨by linarith [(hy i).1, mul_le_mul_of_nonneg_right (hlam i) hl],
    by linarith [(hy i).2, mul_le_mul_of_nonneg_right (hlam i) hh]⟩

theorem separation {F : Finset (Index r)} {lam y : Index r → ℝ} {a : ℝ}
    (hlam : ∀ i, lam i ≤ 1) (hF : ∀ j, Sum.inr j ∉ F)
    (hy : y ∈ body F lam a) : y (.inr 0) - y (.inr 1) ≤ a := by
  obtain ⟨h,l,e,hh,hl,he,hout,hs,hy⟩ := hy
  have t := sum_nonneg (s:=univ) (fun j _ => he j)
  linarith [(hy (.inr 0)).2,(hy (.inr 1)).1,hout _ (hF 0),hout _ (hF 1),
    mul_le_mul_of_nonneg_right (hlam (.inr 0)) hh,
    mul_le_mul_of_nonneg_right (hlam (.inr 1)) hl]

def errors (u : Fin r → ℝ) (x q : ℝ) (N j : ℤ) (n : Fin r → ℤ) : Index r → ℝ :=
  Sum.elim (fun i => (N:ℝ)*u i - n i) ![(N:ℝ)*x - j,(N:ℝ)*(x-q) - j]

/-- The core existence argument. The volume lower bound is the result
of integration over spans and the comparisons in Tent and Widths. -/
theorem long_cut (u : Fin r → ℝ) (x q a : ℝ)
    (F : Finset (Index r)) (lam : Index r → ℝ)
    (hq : 0 < q) (ha : a < 1) (hlam : ∀ i, lam i ≤ 1)
    (hF : ∀ j, Sum.inr j ∉ F)
    (hv : ENNReal.ofReal (q * 2^(r+2)) < volume (body F lam a)) :
    ∃ N j : ℤ, ∃ n : Fin r → ℤ, 0 < N ∧ (N:ℝ)*q ≤ a ∧
        errors u x q N j n ∈ body F lam a := by
  have hd : (mat u x q).det ≠ 0 := by rw [determinant]; exact neg_ne_zero.mpr hq.ne'
  have hmeasure : ENNReal.ofReal (|(mat u x q).det| * 2^Fintype.card (Index r)) <
      volume (body F lam a) := by simpa [Index, determinant, abs_of_pos hq] using hv
  obtain ⟨z,hz,hm⟩ := matrix_minkowski (mat u x q) _ hd symmetric (convex _ _ _) hmeasure
  have hn : z (.inr 1) ≠ 0 := by
    intro h
    rw [coords] at hm
    have b := bounded hlam hm
    have aux (i : Index r) (h : |(z i : ℝ)| ≤ a) : z i = 0 := by
      have hb := h.trans_lt ha
      rw [← Int.cast_abs, ← Int.cast_one, Int.cast_lt, Int.abs_lt_one_iff] at hb
      exact hb
    apply hz
    funext i
    apply aux
    cases i with
    | inl i => simpa [h] using b (.inl i)
    | inr i =>
      fin_cases i
      · simpa [h] using b (.inr 0)
      · simpa [h] using (show 0 ≤ a from (abs_nonneg _).trans (b (.inr 0)))
  obtain ⟨w,hw,hpos⟩ : ∃ w : Index r → ℤ,
      mat u x q *ᵥ (fun i => (w i : ℝ)) ∈ body F lam a ∧ 0 < w (.inr 1) := by
    rcases lt_or_gt_of_ne hn with h|h
    · refine ⟨-z,?_, neg_pos.mpr h⟩
      have h' := symmetric _ hm
      rw [← mulVec_neg] at h'
      simpa only [Pi.neg_apply,Int.cast_neg] using! h'
    · exact ⟨z, hm, h⟩
  have he : errors u x q (w (.inr 1)) (-w (.inr 0)) (fun i => -w (.inl i)) ∈ body F lam a := by
    rw [coords] at hw
    simpa only [errors,Int.cast_neg,sub_neg_eq_add,mul_comm,add_comm] using hw
  refine ⟨_,_,_,hpos,?_,he⟩
  have hsep := separation hlam hF he
  simp [errors] at hsep
  linarith

end Kashihara.Lattice
#print axioms Kashihara.Lattice.long_cut
