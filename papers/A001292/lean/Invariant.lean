import Applied
import Mathlib.FieldTheory.Galois.Infinite

/-!
# The invariant of the distinct selected roots

The normalized squared Vandermonde is invariant under permutation.
For the full set of distinct roots of a rational polynomial, Galois
descent puts it in the ground field.
-/
noncomputable section
namespace Kashihara.Places
open Finset Matrix Polynomial
variable {K : Type*} [Field K] {g : ℕ} (r : Fin g → K)

def invariant := (Matrix.vandermonde r).det ^ 2 / (∏ i, r i)^(g-1)

lemma invariant_nz (inj : Function.Injective r) (nz : ∀ i, r i ≠ 0) :
    invariant r ≠ 0 :=
  div_ne_zero (pow_ne_zero _ (det_vandermonde_ne_zero_iff.mpr inj))
    (pow_ne_zero _ (prod_ne_zero_iff.mpr (fun i _ => nz i)))

lemma invariant_reindex (b : Equiv.Perm (Fin g)) : invariant (r ∘ b) = invariant r := by
  have h : Matrix.vandermonde (r ∘ b) = (Matrix.vandermonde r).submatrix b id := by
    ext
    simp [vandermonde_apply]
  rw [invariant,invariant,h,det_permute,mul_pow]
  simp only [Function.comp_apply]
  rw [Equiv.prod_comp b r]
  rcases Int.units_eq_one_or (Equiv.Perm.sign b) with he|he <;> simp [he]

lemma invariant_map {L : Type*} [Field L] (f : K →+* L) :
    f (invariant r) = invariant (f ∘ r) := by
  rw [invariant,invariant,det_vandermonde,det_vandermonde]
  simp only [map_div₀,map_prod,map_pow,map_sub,Function.comp_apply]

variable [Algebra ℚ K] {G : ℚ[X]}

def DistinctSet (G : ℚ[X]) (r : Fin g → K) :=
  ∀ z, Polynomial.eval z (G.map (algebraMap ℚ K)) = 0 ↔ ∃ i, r i = z

lemma distinct_of_product {a : K} (hn : a ≠ 0)
    (fac : G.map (algebraMap ℚ K) = C a * ∏ i, (X-C (r i))) : DistinctSet G r := by
  intro z
  simp [fac,eval_prod,prod_eq_zero_iff,hn,sub_eq_zero]
  simp only [eq_comm]

theorem permuted (inj : Function.Injective r) (h : DistinctSet G r) (σ : Gal(K/ℚ)) :
    ∃ b : Equiv.Perm (Fin g), ∀ i, σ (r i) = r (b i) := by
  have hit (i) : ∃ j, r j = σ (r i) := by
    have hz := (h (r i)).mpr ⟨i,rfl⟩
    apply (h _).mp
    rw [Polynomial.eval_map] at hz ⊢
    have he := congrArg (σ : K →+* K) hz
    rw [hom_eval₂,map_zero] at he
    have e : (σ : K →+* K).comp (algebraMap ℚ K) = algebraMap ℚ K := by
      ext q
      exact σ.commutes q
    rwa [e] at he
  choose f hf using hit
  have hh : Function.Injective f := by
    intro i j h
    apply inj
    apply σ.injective
    rw [← hf,← hf,h]
  exact ⟨Equiv.ofBijective f ⟨hh,Finite.injective_iff_surjective.mp hh⟩,fun i => (hf i).symm⟩

theorem rational [IsGalois ℚ K] (inj : Function.Injective r) (h : DistinctSet G r) :
    ∃ q : ℚ, algebraMap ℚ K q = invariant r := by
  apply (InfiniteGalois.mem_range_algebraMap_iff_fixed (k:=ℚ) _).mpr
  intro σ
  obtain ⟨b,hb⟩ := permuted r inj h σ
  have he : (σ : K →+* K) ∘ r = r ∘ b := funext hb
  change (σ : K →+* K) _ = _
  rw [invariant_map,he,invariant_reindex]

end Kashihara.Places
#print axioms Kashihara.Places.rational
