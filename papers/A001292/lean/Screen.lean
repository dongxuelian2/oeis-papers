import Mathlib.FieldTheory.Finite.Basic
import Suffix
import Mathlib.Tactic.Positivity

/-!
# Exact arithmetic underlying the finite checks

The ring identities include the transition between consecutive cyclic
shifts and the subgroup test in a prime field. For a large exponent
the bit-length bound follows from integer arithmetic.
-/
namespace Kashihara.Screen

/-- A word with initial part A, last part B, and the two decimal
multipliers T and U. This identity works modulo any modulus. -/
theorem rotation {R : Type*} [CommRing R] (A B T U : R) :
    B*T + A = (A*U+B)*T + (1-T*U)*A := by ring

theorem moving_cut {R : Type*} [CommRing R] (a b d u t w : R) :
    a*(t*d)+b*(w*d+u) = (a*t+b*w)*d+b*u := by ring

theorem prime_reduction {z e y : ℕ} (he : 2 ≤ e) (hy : 2 ≤ y) (h : z = y^e) :
    ∃ p r : ℕ, p.Prime ∧ 2 ≤ r ∧ z = r^p := by
  obtain ⟨p,hp,hd⟩ := Nat.exists_prime_and_dvd (by omega : e ≠ 1)
  have h₁ : 1 ≤ e/p := Nat.div_pos (Nat.le_of_dvd (by omega) hd) hp.pos
  refine ⟨p,y^(e/p),hp,?_,?_⟩
  · refine hy.trans ?_
    simpa using Nat.pow_le_pow_right (by omega : 0 < y) h₁
  · rw [← pow_mul,Nat.div_mul_cancel hd,h]

theorem subgroup {q p c : ℕ} (hq : q.Prime) (he : p*c+1=q) (r : ZMod q) :
    r^p = 0 ∨ (r^p)^c = 1 := by
  have : Fact q.Prime := ⟨hq⟩
  by_cases hr : r = 0
  · have hp : p ≠ 0 := by
      intro h
      rw [h,zero_mul,zero_add] at he
      exact hq.ne_one he.symm
    exact Or.inl (by rw [hr,zero_pow hp])
  · right
    rw [← pow_mul, show p*c=q-1 by omega]
    exact ZMod.pow_card_sub_one_eq_one hr

theorem grouped {q p c : ℕ} (hq : q.Prime) (he : p*c+1=q) (z v r : ZMod q)
    (hz : z ≠ 0) (hit : z*v = r^p) :
    v = 0 ∨ v^c = (z⁻¹)^c := by
  have : Fact q.Prime := ⟨hq⟩
  rcases subgroup hq he r with h|h
  · rw [← hit] at h
    exact Or.inl ((mul_eq_zero.mp h).resolve_left hz)
  · right
    rw [← hit, mul_pow] at h
    calc
      v^c = (z⁻¹)^c * (z^c * v^c) := by rw [← mul_assoc, ← mul_pow, inv_mul_cancel₀ hz, one_pow, one_mul]
      _ = (z⁻¹)^c := by rw [h,mul_one]

/-- Uniform upper bound on the length of a possible integer root. -/
theorem size {H B p y : ℕ}
    (hb : 10*H ≤ 3*p*B) (hsize : y^p < 10^H) : y < 2^B := by
  by_contra! bad
  have h := Nat.pow_le_pow_left bad (3*p)
  have h₁ : (y^p)^3 < (10^H)^3 := Nat.pow_lt_pow_left hsize (by decide)
  have h₂ : ((10:ℕ)^3)^H ≤ (2^10)^H := Nat.pow_le_pow_left (by decide) H
  rw [← pow_mul,Nat.mul_comm p 3,← pow_mul,Nat.mul_comm H 3] at h₁
  rw [← pow_mul,← pow_mul] at h₂
  rw [← pow_mul,Nat.mul_comm B] at h
  exact (Nat.not_le_of_lt (h₁.trans_le h₂)) ((Nat.pow_le_pow_right (by decide) hb).trans h)

/-- The proposed residue is rejected if it lies outside the interval
or fails the second congruence. The true root would lie inside it. -/
theorem binary_exclusion {A W D n k p x y B H : ℕ} (hn : n ≤ D) (hk : k ≤ D)
    (hp : Odd p) (hx : Odd x) (hy : Odd y) (h₁ : x < 2^n)
    (hlo : 1000 ≤ y) (hb : 10*H ≤ 3*p*B) (hprec : B ≤ n)
    (wordSize : A*10^D+W < 10^H)
    (verified : x^p ≡ W [MOD 2^n])
    (test : 1000 ≤ x → x < 2^B → ¬ x^p ≡ W [MOD 5^k]) :
    A * 10^D + W ≠ y^p := by
  intro h
  have hsize := size hb (show y^p < 10^H from h ▸ wordSize)
  exact suffix_rejection hn hk hp hx hy h₁ hlo hsize
    (Nat.pow_le_pow_right (by decide) hprec) verified test h

end Kashihara.Screen
#print axioms Kashihara.Screen.grouped
#print axioms Kashihara.Screen.binary_exclusion
