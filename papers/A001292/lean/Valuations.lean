import Places
import Ramification
import Mathlib.Data.Nat.Factorization.Basic

/-!
# Integer product formulas and the decimal part of the content

The finite set off may contain extra primes. Its union with {2,5}
must contain the prime factors of the three nonzero integers in the
global calculation.
-/
noncomputable section
namespace Kashihara.Places
open Finset Real Decimal
variable {a c ℓ d R : ℕ} {off : Finset ℕ}

def nu (a ℓ : ℕ) : ℝ := (a.factorization ℓ:ℝ) * log ℓ

def finiteSet (off : Finset ℕ) := insert 2 (insert 5 off)

def part (c : ℕ) (off : Finset ℕ) : ℕ := ∏ ℓ ∈ off, ℓ ^ c.factorization ℓ

lemma part_pos (c : ℕ) (h : ∀ ℓ ∈ off, Nat.Prime ℓ) : 0 < part c off :=
  prod_pos (fun p hp => pow_pos (h p hp).pos _)

lemma part_dvd (hc : 0 < c) (h : ∀ ℓ ∈ off, Nat.Prime ℓ) (hℓ : ℓ ∈ off)
    (hd : ℓ ∣ c) : ℓ ∣ part c off := by
  have hn : c.factorization ℓ ≠ 0 := by
    rw [Ne,Nat.factorization_eq_zero_iff]
    simp [h ℓ hℓ,hd,hc.ne']
  exact (dvd_pow_self ℓ hn).trans (dvd_prod_of_mem _ hℓ)

lemma log_part (c : ℕ) (h : ∀ ℓ ∈ off, Nat.Prime ℓ) :
    log (part c off) = ∑ ℓ ∈ off, nu c ℓ := by
  rw [part,Nat.cast_prod,log_prod (fun p hp' =>
    (Nat.cast_pos.mpr (pow_pos (h p hp').pos (c.factorization p))).ne')]
  apply sum_congr rfl
  intro p _
  rw [Nat.cast_pow,log_pow,nu]

theorem sum_nu (ha : 0 < a) (hs : a.primeFactors ⊆ off) :
    ∑ ℓ ∈ off, nu a ℓ = log a := by
  have h : ∀ ℓ ∈ a.primeFactors, Nat.Prime ℓ :=
    fun _ hℓ => Nat.prime_of_mem_primeFactors hℓ
  have he : log (a:ℝ) = ∑ ℓ ∈ a.primeFactors, nu a ℓ := by
    have e := log_part a h
    rwa [show part a a.primeFactors = a from
      (Nat.prod_primeFactors_pow_factorization ha.ne').symm] at e
  rw [he]
  symm
  apply sum_subset hs
  intro ℓ _ hℓ
  rw [← Nat.support_factorization,Finsupp.notMem_support_iff] at hℓ
  simp [nu,hℓ]

lemma split_primes (h₂ : 2 ∉ off) (h₅ : 5 ∉ off) (f : ℕ → ℝ) :
    ∑ ℓ ∈ finiteSet off, f ℓ = f 2 + f 5 + ∑ ℓ ∈ off, f ℓ := by
  rw [finiteSet,sum_insert (by simp [h₂]),sum_insert h₅,add_assoc]

lemma split_nu (h₂ : 2 ∉ off) (h₅ : 5 ∉ off) (ha : 0 < a)
    (hs : a.primeFactors ⊆ finiteSet off) :
    log (a:ℝ) = nu a 2 + nu a 5 + ∑ ℓ ∈ off, nu a ℓ := by
  rw [← sum_nu ha hs,split_primes h₂ h₅]

lemma nu_ten : nu 10 2 = log 2 ∧ nu 10 5 = log 5 := by
  have h2 : (10:ℕ).factorization 2 = 1 := by
    rw [show (10:ℕ)=2*5 by decide,Nat.factorization_mul (by decide) (by decide),
      Finsupp.add_apply,Nat.Prime.factorization_self (by decide),
      (Nat.factorization_eq_zero_iff 5 2).mpr (Or.inr (Or.inl (by decide)))]
  have h5 : (10:ℕ).factorization 5 = 1 := by
    rw [show (10:ℕ)=5*2 by decide,Nat.factorization_mul (by decide) (by decide),
      Finsupp.add_apply,Nat.Prime.factorization_self (by decide),
      (Nat.factorization_eq_zero_iff 2 5).mpr (Or.inr (Or.inl (by decide)))]
  simp [nu,h2,h5]

lemma content_term (hR : 0 < R) (hc : 0 < c) (hdiv : c ∣ common d * R)
    (hp : ℓ.Prime) (hℓ : ℓ ∣ 10) : nu c ℓ ≤ nu R ℓ := by
  obtain ⟨hL,_,cop⟩ := common_properties d
  have h := (Nat.factorization_le_iff_dvd hc.ne' (mul_pos hL hR).ne').mpr hdiv ℓ
  have ht : ¬ ℓ ∣ common d := by
    rw [hp.dvd_iff_not_coprime,not_not]
    exact Nat.Coprime.coprime_dvd_left hℓ cop.symm
  rw [Nat.factorization_mul hL.ne' hR.ne',Finsupp.add_apply,
      (Nat.factorization_eq_zero_iff _ _).mpr (Or.inr (Or.inl ht)),zero_add] at h
  exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr h) (log_natCast_nonneg _)

def smallPart (R d : ℕ) : Prop := nu R 2 + nu R 5 ≤ (15*d+8)*log 10

theorem content_bound (hR : 0 < R) (hc : 0 < c) (hdiv : c ∣ common d * R)
    (hd : smallPart R d) (h₂ : 2 ∉ off) (h₅ : 5 ∉ off)
    (hp : ∀ ℓ ∈ off, Nat.Prime ℓ) (hs : c.primeFactors ⊆ finiteSet off) :
    log (c:ℝ) ≤ (15*d+8)*log 10 + log (part c off) := by
  rw [split_nu h₂ h₅ hc hs,log_part c hp]
  exact add_le_add_left ((add_le_add
    (content_term hR hc hdiv (by decide : Nat.Prime 2) (by decide))
    (content_term hR hc hdiv (by decide : Nat.Prime 5) (by decide))).trans hd) _

end Kashihara.Places
#print axioms Kashihara.Places.sum_nu
#print axioms Kashihara.Places.content_bound
