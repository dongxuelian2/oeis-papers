import IntegerProduct
import Selection

/-!
# Existence of the required factorization

The integer polynomial of the given vector supplies the content and
primitive factors. Its rational image is nonzero at zero and one.
The retained factors are pairwise coprime and irreducible over the
rationals. Their product divides the polynomial and is separable.
-/
noncomputable section
namespace Kashihara.Places
open Polynomial Finset Polygon

variable {ι : Type*} [Fintype ι] {j t : ι → ℕ} {a : ι → ℤ}

def integral (j t : ι → ℕ) (a : ι → ℤ) : ℤ[X] :=
  ∑ i, monomial (j i) (a i * 10^(t i))

theorem integral_cast (K : Type*) [Field K] :
    (integral j t a).map (Int.castRingHom K) = reading K j t a := by
  simp [integral,reading,Polynomial.map_sum,term]

end Kashihara.Places

namespace Kashihara.Word
open Finset Polynomial Places Decimal Runs Integers Kashihara.Lattice
variable {d m k N p : ℕ} {coef : Index d → ℤ}

def source (d m k N : ℕ) (coef : Index d → ℤ) :=
  integral (assign d (digitsThrough d m) (digitsThrough d k) N) (addr d m k) coef

lemma source_cast : castQ (source d m k N coef) = compressed m k d N coef := integral_cast _

theorem eval_zero (hd : 0 < d) (hm : m < 10^d) (hk : k < m)
    (hc : Cleared m k coef) (hn : 0 < N) :
    eval 0 (compressed m k d N coef) ≠ 0 := by
  have hH : 0 < digits (runs m k) := by
    rw [(actual hk).2]
    exact size_positive _ (by omega)
  let H := digits (runs m k)
  let q := (H-1)/(2*N)
  have hq : q < digits (runs m k) :=
    lt_of_le_of_lt (Nat.div_le_self _ _) (show H-1 < H by unfold H; omega)
  have h : (fun t => (0:ℚ) ^ label N H t) = keep q := by
    funext t
    by_cases ht : t ≤ q
    · rw [(label_zero hn hH t).mpr ht,pow_zero]
      exact (if_pos ht).symm
    · rw [zero_pow (mt (label_zero hn hH t).mp ht)]
      exact (if_neg ht).symm
  obtain ⟨i,a,S,v,hi,he⟩ := partial_formula _ _ hq
  rw [identify hd hm hk hc,eval_mul,eval_C,poly_eval,h,he]
  refine mul_ne_zero (Nat.cast_pos.mpr (common_properties d).1).ne' ?_
  simpa using partial_obstruction hi Nat.prime_two a S v 0

theorem eval_unit (hd : 0 < d) (hm : m < 10^d) (hk : k < m)
    (hc : Cleared m k coef) (N : ℕ) :
    eval 1 (compressed m k d N coef) ≠ 0 := by
  have hr : 0 < rotation m k := lt_of_lt_of_le (by positivity) (length hm hk).1
  rw [eval_one hd hm hk hc]
  exact (mul_pos (Nat.cast_pos.mpr (common_properties d).1) (Nat.cast_pos.mpr hr)).ne'

lemma abs_int (z : ℤ) : |(z:ℚ)| = z.natAbs := by
  rw [← Int.cast_abs,← Int.natCast_natAbs,Int.cast_natCast]

def canon (b : Decomposition (source d m k N coef))
    (hn : source d m k N coef ≠ 0) : Factors d m k N coef where
  J := b.J
  f i := castQ (b.f i)
  mult := b.m
  val i := (eval 1 (b.f i)).natAbs
  c := (source d m k N coef).content.natAbs
  scalar := b.a
  sign := by rw [abs_int,b.scalar]
  hc := Int.natAbs_pos.mpr (mt content_eq_zero_iff.mp hn)
  positive _ hi := natDegree_pos_iff_degree_pos.mpr (degree_pos_of_irreducible (b.irreducible _ hi))
  used := b.used
  values i _ := by
    have e := eval_map_apply (p:=b.f i) (Int.castRingHom ℚ) 1
    rw [map_one] at e
    rw [castQ,e]
    exact abs_int _
  fac := by
    have he := congrArg (fun f => f.map (Int.castRingHom ℚ)) b.eq
    rw [← source_cast,castQ]
    simpa only [Polynomial.map_mul,Polynomial.map_C,Polynomial.map_prod,
      Polynomial.map_pow,Int.coe_castRingHom,castQ] using he

/-- The primitive integer coefficients and their rational images
are given for calculations with the Gauss norm. -/
structure Primitive (F : Factors d m k N coef) : Prop where
  content : F.c = (source d m k N coef).content.natAbs
  lifts : ∀ i ∈ F.J, ∃ f : ℤ[X], f.IsPrimitive ∧ castQ f = F.f i
  irreducible : ∀ i ∈ F.J, Irreducible (F.f i)
  coprime : ∀ i ∈ F.J, ∀ j ∈ F.J, i ≠ j → IsCoprime (F.f i) (F.f j)

theorem factorization (hd : 0 < d) (hm : m < 10^d) (hk : k < m)
    (hc : Cleared m k coef) (N : ℕ) :
    ∃ F : Factors d m k N coef, Primitive F := by
  obtain ⟨b⟩ := factor (source d m k N coef)
  have hn : source d m k N coef ≠ 0 := by
    intro h
    apply eval_unit hd hm hk hc N
    rw [← source_cast,h,castQ,Polynomial.map_zero,Polynomial.eval_zero]
  refine ⟨canon b hn,rfl,?_,b.irreducible,?_⟩
  · exact fun i hi => ⟨b.f i,b.primitive i hi,rfl⟩
  · intro i hi j hj he
    exact (b.irreducible i hi).coprime_iff_not_dvd.mpr (fun h => he (b.unique i hi j hj h))

namespace Primitive
variable {F : Factors d m k N coef} (h : Primitive F)

include h
lemma separable (p : ℕ) : (F.kept p).Separable :=
  separable_prod' (fun i hi j hj => h.coprime i (mem_filter.mp hi).1 j (mem_filter.mp hj).1)
    (fun i hi => (h.irreducible i (mem_filter.mp hi).1).separable)

lemma degree (p : ℕ) : (F.kept p).natDegree = F.size p :=
  natDegree_prod _ _ (fun i hi => (h.irreducible i (mem_filter.mp hi).1).ne_zero)

end Primitive

theorem Factors.divides (F : Factors d m k N coef) (p : ℕ) :
    F.kept p ∣ compressed m k d N coef := by
  rw [Factors.kept,F.fac]
  apply dvd_mul_of_dvd_right
  exact dvd_trans (prod_dvd_prod_of_dvd F.f (fun i => F.f i ^ F.mult i) (fun i hi =>
    dvd_pow_self _ (F.used i (mem_filter.mp hi).1).ne')) (prod_dvd_prod_of_subset _ _ _ (filter_subset _ _))

end Kashihara.Word
#print axioms Kashihara.Word.factorization
#print axioms Kashihara.Word.Primitive.separable
#print axioms Kashihara.Word.Factors.divides
