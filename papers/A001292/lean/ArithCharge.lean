import Entropy
import Tests

/-!
# Prime powers and the costs of the marks

The function Ψ is the weighted prime-power sum. It is indexed by
prime factors of n! and exponents from one through the base-p
logarithm of n. In this range twice the floor bounds the real
quotient. This gives Ψ(n) ≤ 2 log n by Legendre's formula.
-/
noncomputable section
namespace Kashihara.Charge
open Finset Real Kernel

@[irreducible] def psi (n : ℕ) : ℝ :=
  ∑ p ∈ n.factorial.primeFactors, ∑ i ∈ Ico 1 (Nat.log p n+1), log p / ((p^i:ℕ):ℝ)

lemma factorial_log (n : ℕ) :
    ∑ p ∈ n.factorial.primeFactors, (n.factorial.factorization p : ℝ) * log p =
      log n.factorial := by
  have h : ∏ p ∈ n.factorial.primeFactors, p^(n.factorial.factorization p) = n.factorial := by
    rw [← Nat.support_factorization]
    exact Nat.prod_factorization_pow_eq_self (Nat.factorial_pos n).ne'
  have t := congrArg (fun z : ℕ => log (z:ℝ)) h
  simp only [Nat.cast_prod,Nat.cast_pow] at t
  rw [log_prod] at t
  · simpa only [log_pow] using t
  · exact fun p hp =>
      pow_ne_zero _ (Nat.cast_ne_zero.mpr (Nat.prime_of_mem_primeFactors hp).ne_zero)

lemma twice_floor (n p : ℕ) (h : p ≤ n) (hp : 0 < p) :
    (n:ℝ)/p ≤ 2*(↑(n/p):ℝ) := by
  rw [div_le_iff₀ (Nat.cast_pos.mpr hp)]
  have h₁ := Nat.div_pos h hp
  have h₂ := Nat.div_add_mod n p
  have h₃ := Nat.mod_lt n hp
  have h₄ := Nat.mul_le_mul_left p (show 1 ≤ n/p from h₁)
  exact_mod_cast (show n ≤ 2*(n/p)*p by nlinarith)

theorem psi_le (n : ℕ) (hn : 0 < n) : psi n ≤ 2*log n := by
  have h : (n:ℝ)*psi n ≤ 2*log n.factorial := by
    rw [psi,mul_sum,← factorial_log,mul_sum]
    refine sum_le_sum fun p hp => ?_
    have hp' := Nat.prime_of_mem_primeFactors hp
    rw [Nat.factorization_factorial (n:=n) hp' (Nat.lt_succ_self _),Nat.cast_sum,
      mul_sum,sum_mul,mul_sum]
    apply sum_le_sum
    intro i hi
    have hle := Nat.pow_le_of_le_log hn.ne' (Nat.lt_succ_iff.mp (mem_Ico.mp hi).2)
    have t := mul_le_mul_of_nonneg_right (twice_floor n _ hle (pow_pos hp'.pos _))
      (log_natCast_nonneg p)
    convert t using 1 <;> ring
  have h' : log n.factorial ≤ n*log n := by
    have t := log_le_log (Nat.cast_pos.mpr (Nat.factorial_pos n))
      (Nat.cast_le.mpr (Nat.factorial_le_pow n))
    rwa [Nat.cast_pow,log_pow] at t
  exact le_of_mul_le_mul_left (by linarith : (n:ℝ)*psi n ≤ n*(2*log n)) (Nat.cast_pos.mpr hn)

lemma small_log : log 2 ≤ 1 ∧ log 840 ≤ 10 := by
  constructor
  · linarith [log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2)]
  · simpa using log_base (by norm_num : (0:ℝ) < 840) (m:=10) (by norm_num)

lemma psi_row : psi 4200000000 + psi 421 ≤ 82 := by
  have h := psi_le 4200000000 (by decide)
  have h' := psi_le 421 (by decide)
  have t := log_base (by norm_num : (0:ℝ) < 4200000000) (m:=32) (by norm_num)
  have t' := log_base (by norm_num : (0:ℝ) < 421) (m:=9) (by norm_num)
  norm_num only [Nat.cast_ofNat] at *
  linarith

def primes : Finset ℕ := {2,3,5,7}

def disc := log 840 - ∑ p ∈ primes, log p / ((p:ℝ)-1)

lemma disc_le : disc ≤ 10 := by
  refine (sub_le_self _ (sum_nonneg fun p hp => div_nonneg (log_natCast_nonneg p) ?_)).trans
    small_log.2
  simp only [primes,mem_insert,mem_singleton] at hp
  rcases hp with rfl|rfl|rfl|rfl <;> norm_num

def K (l : ℕ) := log 2/2 + log ((2*l).choose l) + (l:ℝ)*log 840 +
  ∑ p ∈ primes, (l.factorial.factorization p:ℝ)*log p

lemma factorial_part (l p : ℕ) (hp : p.Prime) :
    (l.factorial.factorization p:ℝ) * log p ≤ l := by
  have t := Nat.factorization_factorial_le_div_pred hp l
  have u : l.factorial.factorization p * (p-1) ≤ l :=
    (Nat.le_div_iff_mul_le (by have := hp.two_le; omega)).mp t
  have b : (l.factorial.factorization p:ℝ) * ((p:ℝ)-1) ≤ l := by
    have v := Nat.cast_le (α:=ℝ) |>.mpr u
    rwa [Nat.cast_mul,Nat.cast_sub hp.one_le,Nat.cast_one] at v
  exact (mul_le_mul_of_nonneg_left (log_le_sub_one_of_pos (Nat.cast_pos.mpr hp.pos))
    (Nat.cast_nonneg _)).trans b

lemma K_le (l : ℕ) : K l ≤ 1/2 + 16*l := by
  have h := log_base (Nat.cast_pos.mpr (Nat.choose_pos (by omega : l ≤ 2*l))) (m:=2*l)
    (by exact_mod_cast Nat.choose_le_two_pow (2*l) l)
  have h' : (∑ p ∈ primes, (l.factorial.factorization p:ℝ)*log p) ≤ 4*l := by
    have t : ∀ p ∈ primes, p.Prime := by decide
    apply (sum_le_sum (fun p hp => factorial_part l p (t p hp))).trans
    rw [sum_const,nsmul_eq_mul,show primes.card = 4 by decide,Nat.cast_ofNat]
  push_cast at h
  unfold K
  linarith [small_log.1,mul_le_mul_of_nonneg_left small_log.2 (Nat.cast_nonneg (α:=ℝ) l)]

end Kashihara.Charge
#print axioms Kashihara.Charge.psi_le
#print axioms Kashihara.Charge.K_le
