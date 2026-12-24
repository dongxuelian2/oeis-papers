import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.Polynomial.UniqueFactorization
import Mathlib.Data.Fintype.EquivFin

/-!
# Integer primitive irreducible factorization with natural indices

The sign of the unit used by the normalization is retained in the
scalar. At one we allow factors of either sign.
-/
noncomputable section
namespace Kashihara.Integers
open Polynomial Finset UniqueFactorizationMonoid

variable {A : Type*} [Zero A] (s : Finset A)

def enumerate (i : ℕ) := if h : i < s.card then (s.equivFin.symm ⟨i,h⟩).val else 0

lemma enumeration : Set.BijOn (enumerate s) (range s.card) s := by
  constructor
  · intro i hi
    rw [enumerate,dif_pos (mem_range.mp hi)]
    exact Subtype.property _
  · constructor
    · intro i hi j hj h
      rw [enumerate,enumerate,dif_pos (mem_range.mp hi),dif_pos (mem_range.mp hj)] at h
      exact congrArg Fin.val (s.equivFin.symm.injective (Subtype.ext h))
    · intro t ht
      let a : s := ⟨t,ht⟩
      refine ⟨(s.equivFin a).val,mem_range.mpr (s.equivFin a).isLt,?_⟩
      rw [enumerate,dif_pos (s.equivFin a).isLt]
      simp [a]

def castQ (P : ℤ[X]) := P.map (Int.castRingHom ℚ)

structure Decomposition (P : ℤ[X]) where
  J : Finset ℕ
  f : ℕ → ℤ[X]
  m : ℕ → ℕ
  a : ℤ
  scalar : a.natAbs = P.content.natAbs
  eq : P = C a * ∏ i ∈ J, f i ^ m i
  used : ∀ i ∈ J, 0 < m i
  primitive : ∀ i ∈ J, (f i).IsPrimitive
  irreducible : ∀ i ∈ J, Irreducible (castQ (f i))
  unique : ∀ i ∈ J, ∀ j ∈ J, castQ (f i) ∣ castQ (f j) → i = j

theorem factor (P : ℤ[X]) : Nonempty (Decomposition P) := by
  classical
  let b := normalizedFactors P.primPart
  let t := b.toFinset
  let J := range t.card
  let f := enumerate t
  have h : Set.BijOn f J t := enumeration t
  have hm (i : ℕ) (hi : i ∈ J) : f i ∈ b := Multiset.mem_toFinset.mp (h.mapsTo hi)
  have hp (i : ℕ) (hi : i ∈ J) : (f i).IsPrimitive :=
    isPrimitive_of_dvd (isPrimitive_primPart P) (dvd_of_mem_normalizedFactors (hm i hi))
  have nth : b.prod = ∏ i ∈ J, f i ^ b.count (f i) := by
    rw [prod_multiset_count]
    exact (prod_nbij _ (fun _ hi => h.mapsTo hi) h.injOn h.surjOn (fun _ _ => rfl)).symm
  obtain ⟨u,hu⟩ := prod_normalizedFactors (primPart_ne_zero P)
  obtain ⟨v,hv,hvu⟩ := Polynomial.isUnit_iff.mp u.isUnit
  refine ⟨⟨J,f,fun i => b.count (f i),P.content*v,?_,?_,?_,hp,?_,?_⟩⟩
  · rcases Int.isUnit_iff.mp hv with e|e <;> simp [e]
  · have he : b.prod * C v = P.primPart := by rw [hvu]; exact hu
    rw [← nth,map_mul,mul_assoc,mul_comm (C v),he]
    exact eq_C_content_mul_primPart _
  · exact fun i hi => Multiset.count_pos.mpr (hm i hi)
  · intro i hi
    exact (IsPrimitive.Int.irreducible_iff_irreducible_map_cast (hp i hi)).mp
      (irreducible_of_normalized_factor _ (hm i hi))
  · intro i hi j hj hh
    have hd : f i ∣ f j := (IsPrimitive.Int.dvd_iff_map_cast_dvd_map_cast _ _ (hp i hi)).mpr hh
    exact h.injOn hi hj (normalizedFactors_eq_of_dvd P.primPart _ (hm i hi) _ (hm j hj) hd)

end Kashihara.Integers
#print axioms Kashihara.Integers.factor
