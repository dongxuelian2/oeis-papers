import Gauss
import Local
import Mathlib.NumberTheory.Padics.PadicVal.Basic

/-!
# Primitive factors evaluated at one

The Gauss norm cancels precisely the negative valuations in the local
factorization. The integer congruence for the retained orbits follows
from the actual product of the absolute values of the primitive factors.
The prime ℓ of the valuation can coincide with the exponent p.
-/
noncomputable section
namespace Kashihara.AtOne
open Polynomial Finset Real
variable {K : Type*} [Field K] {ι κ : Type*}

lemma gauss_product (v : AbsoluteValue K ℝ) (na : IsNonarchimedean v)
    (a : K) (f : ι → K) (s : Finset ι) :
    (C a * ∏ i ∈ s, (X - C (f i))).gaussNorm v 1 =
      v a * ∏ i ∈ s, max 1 (v (f i)) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [prod_insert hi,prod_insert hi,mul_left_comm,mul_comm _ (C a * _),
      gaussNorm_mul na one_pos,ih,Polygon.gauss_linear v na _ one_pos]
    ring

lemma truncated (v : AbsoluteValue K ℝ) (na : IsNonarchimedean v)
    (r : K) :
    log (max 1 (v r)) - log (v (1-r)) = max 0 (-log (v (1-r))) := by
  rcases lt_or_ge 1 (v r) with hv|hv
  · have e : v (1-r) = v r := by
      rw [v.map_sub, Local.dominant v na (by rwa [map_one])]
    rw [e, max_eq_right hv.le, sub_self, max_eq_left (neg_nonpos.mpr (log_nonneg hv.le))]
  · have h' := Local.ultra v na 1 r
    rw [map_one,max_eq_left hv] at h'
    rw [max_eq_left hv,log_one,zero_sub,
      max_eq_right (neg_nonneg.mpr (log_nonpos (v.nonneg _) h'))]

theorem gauss_at_one (v : AbsoluteValue K ℝ) (na : IsNonarchimedean v)
    (a : K) (f : ι → K) (s : Finset ι)
    (ha : a ≠ 0) (hf : ∀ i ∈ s, 1 - f i ≠ 0)
    (prim : (C a * ∏ i ∈ s, (X - C (f i))).gaussNorm v 1 = 1) :
    -log (v (eval 1 (C a * ∏ i ∈ s, (X - C (f i))))) =
      ∑ i ∈ s, max 0 (-log (v (1 - f i))) := by
  have hv : 0 < v a := v.pos ha
  have hp (i) (_ : i ∈ s) : 0 < max 1 (v (f i)) :=
    lt_of_lt_of_le zero_lt_one (le_max_left _ _)
  have hq (i) (hi : i ∈ s) : 0 < v (1 - f i) := v.pos (hf i hi)
  have h := congrArg Real.log prim
  rw [gauss_product v na,log_mul hv.ne' (prod_pos hp).ne',log_prod
    (fun i hi => (hp i hi).ne'),log_one] at h
  simp only [eval_mul,eval_C,eval_prod,eval_sub,eval_X,map_mul,map_prod]
  rw [log_mul hv.ne' (prod_pos hq).ne',log_prod (fun i hi => (hq i hi).ne'),
    ← sum_congr (rfl : s = s) (fun i _ => truncated v na (f i)), sum_sub_distrib]
  linarith

variable {ℓ p L c y : ℕ} [Fact ℓ.Prime]

lemma value_product (F : Finset κ) (vals m : κ → ℕ) (hv : ∀ j ∈ F, vals j ≠ 0) :
    padicValNat ℓ (∏ j ∈ F, vals j ^ m j) = ∑ j ∈ F, m j * padicValNat ℓ (vals j) := by
  classical
  induction F using Finset.induction_on with
  | empty => simp
  | @insert i F hi ih =>
    have h : ∀ j ∈ F, vals j ≠ 0 := fun j hj => hv j (mem_insert_of_mem hj)
    have h₁ : vals i ^ m i ≠ 0 := pow_ne_zero _ (hv i (mem_insert_self _ _))
    have h₂ : (∏ j ∈ F, vals j ^ m j) ≠ 0 :=
      prod_ne_zero_iff.mpr (fun j hj => pow_ne_zero _ (h j hj))
    rw [prod_insert hi,sum_insert hi,padicValNat.mul h₁ h₂,padicValNat.pow,ih h]

/-- A splitting grouped into inertia orbits. Here l is the integral
orbit total in units of log ℓ, and b is the absolute value at one. -/
theorem orbit_value {J : Type*} [DecidableEq J]
    (v : AbsoluteValue K ℝ) (na : IsNonarchimedean v)
    (s : Finset ι) (o : ι → Finset J) (disj : (s : Set ι).PairwiseDisjoint o)
    (a : K) (f : J → K) (l : ι → ℕ) (b : ℕ)
    (ha : a ≠ 0) (hf : ∀ j ∈ s.biUnion o, 1 - f j ≠ 0)
    (prim : (C a * ∏ j ∈ s.biUnion o, (X - C (f j))).gaussNorm v 1 = 1)
    (norm : v (eval 1 (C a * ∏ j ∈ s.biUnion o, (X - C (f j)))) =
      exp (-(padicValNat ℓ b:ℝ)*log ℓ))
    (total : ∀ i ∈ s, ∀ j ∈ o i, ((o i).card:ℝ) * max 0 (-log (v (1 - f j))) =
        (l i:ℝ) * log ℓ) (hne : ∀ i ∈ s, (o i).Nonempty)
    (constant : ∀ i ∈ s, ∀ j ∈ o i, ∀ k ∈ o i,
      v (1 - f j) = v (1 - f k)) :
    padicValNat ℓ b = ∑ i ∈ s, l i := by
  have hp : 0 < log (ℓ:ℝ) :=
    log_pos (Nat.one_lt_cast.mpr (Fact.out : ℓ.Prime).one_lt)
  have h := gauss_at_one v na a f _ ha hf prim
  rw [norm,log_exp,neg_mul,neg_neg,sum_biUnion disj] at h
  apply Nat.cast_injective (R:=ℝ)
  apply mul_right_cancel₀ hp.ne'
  rw [h,Nat.cast_sum,sum_mul]
  apply sum_congr rfl
  intro i hi
  obtain ⟨k,hk⟩ := hne i hi
  rw [← total i hi k hk,← nsmul_eq_mul,← sum_const]
  apply sum_congr rfl
  intro j hj
  rw [constant i hi j hj k hk]

variable [DecidableEq κ]

/-- The factors with multiplicities divisible by p contribute zero
modulo p, even when several factors share a prime divisor at one. -/
theorem congruence (F : Finset κ) (vals m : κ → ℕ)
    (s : Finset ι) (owner : ι → κ) (l : ι → ℕ)
    (hv : ∀ j ∈ F, vals j ≠ 0) (hc : c ≠ 0) (hL : L ≠ 0) (hy : y ≠ 0)
    (fac : c * ∏ j ∈ F, vals j ^ m j = L*y^p)
    (members : ∀ i ∈ s, owner i ∈ F ∧ ¬ p ∣ m (owner i))
    (weight : ∀ j ∈ F, ¬ p ∣ m j →
        padicValNat ℓ (vals j) = ∑ i ∈ s with owner i = j, l i) :
    ℓ ∣ L*c ∨ p ∣ ∑ i ∈ s, m (owner i) * l i := by
  by_cases h : ℓ ∣ L*c
  · exact Or.inl h
  right
  have h₁ : ¬ ℓ ∣ L := fun he => h (dvd_mul_of_dvd_left he c)
  have h₂ : ¬ ℓ ∣ c := fun he => h (dvd_mul_of_dvd_right he L)
  have hp : (∏ j ∈ F, vals j ^ m j) ≠ 0 :=
    prod_ne_zero_iff.mpr (fun j hj => pow_ne_zero _ (hv j hj))
  have he := congrArg (padicValNat ℓ) fac
  rw [padicValNat.mul hc hp,padicValNat.mul hL (pow_ne_zero p hy),padicValNat.pow,
    padicValNat.eq_zero_of_not_dvd h₁,padicValNat.eq_zero_of_not_dvd h₂,
    zero_add,zero_add,value_product _ _ _ hv] at he
  let R := F.filter (fun j => ¬ p ∣ m j)
  have hmap : ∀ i ∈ s, owner i ∈ R := fun i hi => mem_filter.mpr (members i hi)
  rw [← sum_fiberwise_of_maps_to hmap (fun i => m (owner i) * l i)]
  have iden (j) (hj : j ∈ R) :
      (∑ i ∈ s with owner i = j, m (owner i)*l i) = m j * padicValNat ℓ (vals j) := by
    obtain ⟨hj,hj'⟩ := mem_filter.mp hj
    rw [weight j hj hj',mul_sum]
    apply sum_congr rfl
    intro i hi
    rw [(mem_filter.mp hi).2]
  rw [sum_congr rfl iden]
  have hd : p ∣ ∑ j ∈ F \ R, m j * padicValNat ℓ (vals j) := by
    refine dvd_sum (fun j hj => dvd_mul_of_dvd_left ?_ _)
    obtain ⟨hj,hj'⟩ := mem_sdiff.mp hj
    exact by_contra fun hn => hj' (mem_filter.mpr ⟨hj,hn⟩)
  apply (Nat.dvd_add_right hd).mp
  rw [sum_sdiff (filter_subset _ _),he]
  exact dvd_mul_right _ _

end Kashihara.AtOne
#print axioms Kashihara.AtOne.gauss_at_one
#print axioms Kashihara.AtOne.congruence
