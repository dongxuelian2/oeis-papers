import Denominator

/-!
# The long-suffix test for large exponents

All statements here apply to any odd exponent and arbitrary lengths.
The input root only needs to be checked by a direct powering operation.
-/
namespace Kashihara
open Finset

private lemma odd_cast {a : ℕ} (ha : Odd a) : (a : ZMod 2) = 1 := by
  obtain ⟨k,hk⟩ := ha
  rw [hk]
  push_cast
  simp [show (2 : ZMod 2) = 0 by decide]

theorem odd_root_unique {x y p n : ℕ} (hx : Odd x) (hy : Odd y) (hp : Odd p)
    (h : x^p ≡ y^p [MOD 2^n]) (h₁ : x < 2^n) (h₂ : y < 2^n) : x = y := by
  let a : ℤ := ∑ i ∈ range p, (y:ℤ)^i * (x:ℤ)^(p-1-i)
  have ha : (a : ZMod 2) = 1 := by
    simp [a, odd_cast hx, odd_cast hy, odd_cast hp]
  have he : (2 : ℤ) ∣ a - 1 := by
    have e := (ZMod.intCast_zmod_eq_zero_iff_dvd (a-1) 2).mp (by simp [ha])
    simpa using e
  obtain ⟨k,hk⟩ := he
  have cp : IsCoprime (2:ℤ) a := ⟨-k,1,by linarith⟩
  apply Nat.ModEq.eq_of_lt_of_lt _ h₁ h₂
  rw [Nat.modEq_iff_dvd]
  push_cast
  apply cp.pow_left.dvd_of_dvd_mul_left
  change (2:ℤ)^n ∣ (∑ i ∈ range p, (y:ℤ)^i * (x:ℤ)^(p-1-i)) * (y-x)
  rw [geom_sum₂_mul]
  have e := h.dvd
  push_cast at e
  exact e

/-- A word ending in D decimal digits W gives both exact congruences. -/
theorem suffix_congruences (headWord W D n k : ℕ) (hn : n ≤ D) (hk : k ≤ D) :
    headWord * 10^D + W ≡ W [MOD 2^n] ∧ headWord * 10^D + W ≡ W [MOD 5^k] := by
  have h2 : (2:ℕ)^n ∣ 10^D :=
    dvd_trans (pow_dvd_pow 2 hn) (pow_dvd_pow_of_dvd (by decide : (2:ℕ) ∣ 10) D)
  have h5 : (5:ℕ)^k ∣ 10^D :=
    dvd_trans (pow_dvd_pow 5 hk) (pow_dvd_pow_of_dvd (by decide : (5:ℕ) ∣ 10) D)
  constructor
  · simpa using (dvd_mul_of_dvd_right h2 headWord).modEq_zero_nat.add (Nat.ModEq.refl W)
  · simpa using (dvd_mul_of_dvd_right h5 headWord).modEq_zero_nat.add (Nat.ModEq.refl W)

/-- Rejection by length, or by a second congruence if the root is short. -/
theorem suffix_rejection {headWord W D n k p x y lo hi : ℕ} (hn : n ≤ D) (hk : k ≤ D)
    (hp : Odd p) (hx : Odd x) (hy : Odd y) (h₁ : x < 2^n)
    (hlo : lo ≤ y) (hhi : y < hi) (hs : hi ≤ 2^n)
    (verified : x^p ≡ W [MOD 2^n])
    (test : lo ≤ x → x < hi → ¬ x^p ≡ W [MOD 5^k]) :
    headWord * 10^D + W ≠ y^p := by
  intro h
  obtain ⟨h2,h5⟩ := suffix_congruences headWord W D n k hn hk
  rw [h] at h2 h5
  have he := odd_root_unique hx hy hp (verified.trans h2.symm) h₁ (lt_of_lt_of_le hhi hs)
  subst x
  exact test hlo hhi h5

end Kashihara
#print axioms Kashihara.suffix_rejection
