import Invariant
import Ratio
import Factors
import Local

/-!
# A selected list in one Galois extension

Use the same embedding at infinity and the same finite absolute
values as for the full root list. The rational polynomial is the
product of the selected factors. Its root list may be checked by
a splitting or by testing equality of the root sets.
-/
noncomputable section
namespace Kashihara.Places
open Finset Real Polynomial Applied
variable {K : Type*} [Field K] {g : ℕ}

lemma ordered_sum (f : Fin g → Fin g → ℝ) :
    ∑ j, ∑ i ∈ Ioi j, f i j = Vandermonde.pairs f := by
  have he (j : Fin g) : ∑ i ∈ Ioi j, f i j = ∑ i, if j < i then f i j else 0 := by
    rw [← sum_filter,show univ.filter (fun i => j < i) = Ioi j by ext; simp]
  simp_rw [he]
  rw [sum_comm,Vandermonde.pairs]
  refine sum_congr rfl fun i _ => ?_
  rw [← sum_filter,show univ.filter (fun j => j < i) = Iio i by ext; simp]

lemma logdet (f : AbsoluteValue K ℝ) (r : Fin g → K) (inj : Function.Injective r) :
    log (f (Matrix.vandermonde r).det) =
      Vandermonde.pairs (fun i j => log (f (r i - r j))) := by
  have hn (j i : Fin g) (hi : i ∈ Ioi j) : f (r i - r j) ≠ 0 :=
    (f.pos (sub_ne_zero.mpr (inj.ne (mem_Ioi.mp hi).ne'))).ne'
  rw [Matrix.det_vandermonde,map_prod,← ordered_sum]
  simp_rw [map_prod]
  rw [log_prod (fun j _ => prod_ne_zero_iff.mpr (hn j))]
  exact sum_congr rfl (fun j _ => log_prod (hn j))

lemma inv_log (f : AbsoluteValue K ℝ) (r : Fin g → K) (hg : 0 < g)
    (inj : Function.Injective r) (nz : ∀ i, r i ≠ 0) :
    log (f (invariant r)) = Vandermonde.value (fun i => log (f (r i)))
      (fun i j => log (f (r i - r j))) := by
  have hi := (f.pos (Matrix.det_vandermonde_ne_zero_iff.mpr inj)).ne'
  have hj (i : Fin g) (_ : i ∈ (univ : Finset (Fin g))) : f (r i) ≠ 0 := (f.pos (nz i)).ne'
  rw [invariant,map_div₀,map_pow,map_pow,map_prod,log_div (pow_ne_zero _ hi)
    (pow_ne_zero _ (prod_ne_zero_iff.mpr hj)),log_pow,log_pow,log_prod hj,Nat.cast_sub hg,
    Nat.cast_one,Nat.cast_ofNat,logdet f r inj,Vandermonde.value]

lemma inv_arch (v : Fin g → ℂ) (hg : 0 < g) (inj : Function.Injective v)
    (nz : ∀ i, v i ≠ 0) :
    log ‖invariant v‖ = 2 * log ‖(Matrix.vandermonde v).det‖ -
      ((g:ℝ)-1) * ∑ i, log ‖v i‖ := by
  have hi := norm_ne_zero_iff.mpr (Matrix.det_vandermonde_ne_zero_iff.mpr inj)
  have hj (i : Fin g) (_ : i ∈ (univ : Finset (Fin g))) : ‖v i‖ ≠ 0 := norm_ne_zero_iff.mpr (nz i)
  rw [invariant,norm_div,norm_pow,norm_pow,norm_prod,log_div (pow_ne_zero _ hi)
    (pow_ne_zero _ (prod_ne_zero_iff.mpr hj)),log_pow,log_pow,log_prod hj,Nat.cast_sub hg,
    Nat.cast_one,Nat.cast_ofNat]

variable {ι : Type*} [Fintype ι] {j t : ι → ℕ} {coef : ι → ℤ}
  {N A B c : ℕ} {x : Logs} {off : Finset ℕ} [Algebra ℚ K]

structure Roots (F : Forms K j t coef N A B c off x) (G : ℚ[X]) (y : Gaps g) where
  r : Fin g → K
  toC : K →+* ℂ
  inj : Function.Injective r
  nz : ∀ i, r i ≠ 0
  roots : DistinctSet G r
  order : Monotone (clip g (x none))
  arch : ∀ i, log ‖toC (r i)‖ = x none i
  norm : ∀ ℓ, ∀ h : ℓ ∈ finiteSet off, Normalized (F.fin ℓ h).v ℓ
  logs : ∀ ℓ, ∀ h : ℓ ∈ finiteSet off, ∀ i, log ((F.fin ℓ h).v (r i)) = x (some ℓ) i
  diff : ∀ ℓ, ∀ h : ℓ ∈ finiteSet off, ∀ i k, k < i →
    log ((F.fin ℓ h).v (r i-r k)) = y ℓ i k
  complete : ∀ q : ℚ, algebraMap ℚ K q = invariant r → support q ⊆ finiteSet off


namespace Roots
variable {F : Forms K j t coef N A B c off x} {G : ℚ[X]} {y : Gaps g}
    (a : Roots F G y) {ℓ : ℕ}

theorem finite (h : ℓ ∈ finiteSet off) (hg : 0 < g) :
    log ((F.fin ℓ h).v (invariant a.r)) = finiteValue x y ℓ := by
  rw [inv_log _ a.r hg a.inj a.nz,finiteValue,Vandermonde.value,Vandermonde.value]
  have he : (fun i => log ((F.fin ℓ h).v (a.r i))) = clip g (x (some ℓ)) :=
    funext (a.logs ℓ h)
  rw [he]
  congr 2
  exact sum_congr rfl fun i _ => sum_congr rfl fun k hk => a.diff ℓ h i k (mem_Iio.mp hk)

include a in
theorem ultra (h : ℓ ∈ finiteSet off) (i k : Fin g) (hi : k < i) :
    y ℓ i k ≤ max (x (some ℓ) i) (x (some ℓ) k) := by
  let f := (F.fin ℓ h).v
  have hp := f.pos (sub_ne_zero.mpr (a.inj.ne hi.ne'))
  have ht := log_le_log hp (Local.ultra f (F.fin ℓ h).na (a.r i) (a.r k))
  rcases le_total (f (a.r i)) (f (a.r k)) with he|he
  · rw [max_eq_right he] at ht
    dsimp only [f] at ht
    rw [a.diff ℓ h i k hi,a.logs ℓ h k] at ht
    exact ht.trans (le_max_right _ _)
  · rw [max_eq_left he] at ht
    dsimp only [f] at ht
    rw [a.diff ℓ h i k hi,a.logs ℓ h i] at ht
    exact ht.trans (le_max_left _ _)

def v : Fin g → ℂ := a.toC ∘ a.r

lemma distinct : Function.Injective a.v := a.toC.injective.comp a.inj

lemma nonzero (i : Fin g) : a.v i ≠ 0 := (map_ne_zero a.toC).mpr (a.nz i)

theorem product [IsGalois ℚ K] (hg : 0 < g) :
    2 * log ‖(Matrix.vandermonde a.v).det‖ - ((g:ℝ)-1) * (∑ i : Fin g, x none i) +
      (finiteValue x y 2 + finiteValue x y 5) + (∑ ℓ ∈ off, finiteValue x y ℓ) = 0 := by
  obtain ⟨q,hq⟩ := rational a.r a.inj a.roots
  have hn : q ≠ 0 := by
    intro he
    rw [he,map_zero] at hq
    exact invariant_nz _ a.inj a.nz hq.symm
  have hc : (q:K) = invariant a.r := by
    rw [← hq]
    simpa only [Rat.cast_id] using (map_ratCast (algebraMap ℚ K) q).symm
  have hi : (q:ℂ) = invariant a.v := by
    rw [v,← invariant_map,← hc,map_ratCast]
  have he : ∀ ℓ ∈ finiteSet off, finiteValue x y ℓ = nu q.den ℓ - nu q.num.natAbs ℓ := by
    intro ℓ hℓ
    rw [← a.finite hℓ hg,← hc,rat_local (a.norm ℓ hℓ) hn]
  have h := rat_product hn (a.complete q hq) F.h₂ F.h₅ _ he
  rw [hi,inv_arch a.v hg a.distinct a.nonzero,
    sum_congr rfl (fun i _ => show log ‖a.v i‖ = x none i from a.arch i)] at h
  exact h

def selected [IsGalois ℚ K] (hg : 0 < g) : Selected g off x y :=
  ⟨a.v,a.distinct,a.nonzero,a.order,a.arch,fun _ h => a.ultra h,a.product hg⟩

end Roots
end Kashihara.Places

namespace Kashihara.Word
open Finset Polynomial Decimal Kashihara.Lattice
variable {d m k N : ℕ} {coef : Index d → ℤ}

def Factors.kept (F : Factors d m k N coef) (p : ℕ) :=
  ∏ i ∈ F.J with ¬ p ∣ F.mult i, F.f i

end Kashihara.Word
#print axioms Kashihara.Places.Roots.product
#print axioms Kashihara.Places.Roots.selected
