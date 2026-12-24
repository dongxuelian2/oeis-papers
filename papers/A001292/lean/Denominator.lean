import Mathlib.NumberTheory.Multiplicity
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# A denominator obstruction

A second proof of the odd-prime part of the obstruction, using only
the 5-adic valuation plus a size inequality. The final theorem needs
only the reduced numerator modulo 3 and the reduced denominator.
-/
namespace Kashihara

private lemma odd_fifth (x : ZMod 5) (p : ℕ) (ho : Odd p)
    (h : x^p + 1 = 0) : x + 1 = 0 := by
  have aux (n : ℕ) : x^(2*n+1) = x ∨ x^(2*n+1) = x^3 := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [show 2*n.succ+1 = 2*n+1+2 by omega, pow_add]
      rcases ih with h|h
      · right
        rw [h]
        ring
      · left
        rw [h, ← pow_add]
        exact (by decide : ∀ z : ZMod 5, z^5=z) x
  obtain ⟨n,rfl⟩ := ho
  rcases aux n with he|he
  · rwa [he] at h
  · rw [he] at h
    exact (by decide : ∀ z : ZMod 5, z^3+1=0 → z+1=0) x h

theorem decimal_minus_one {i p : ℕ} (hi : 0 < i) (hp : p.Prime)
    (ho : Odd p) (a : ℕ) : a ^ p + 1 ≠ 10 ^ i := by
  intro he
  have : Fact (Nat.Prime 5) := ⟨by decide⟩
  have h5 : 5 ∣ a+1 := by
    rw [← ZMod.natCast_eq_zero_iff, Nat.cast_add, Nat.cast_one]
    apply odd_fifth _ p ho
    have h : 5 ∣ a^p+1 := by
      rw [he]
      exact dvd_trans (by norm_num : 5 ∣ (10:ℕ)) (dvd_pow_self _ hi.ne')
    rw [← ZMod.natCast_eq_zero_iff] at h
    push_cast at h
    exact h
  have ha : ¬5 ∣ a := by omega
  have h := padicValNat.pow_add_pow (x:=a) (y:=1)
    (by exact ⟨2,rfl⟩ : Odd (5:ℕ)) h5 ha ho
  have hf : padicValNat 5 10 = 1 := by
    have hh (k : ℕ) : 5^k ∣ 10 ↔ k ≤ padicValNat 5 10 :=
      padicValNat_dvd_iff_le (by norm_num)
    have lo := (hh 1).mp (by decide)
    have up := mt (hh 2).mpr (by decide)
    omega
  rw [one_pow, he, padicValNat.pow, hf, mul_one] at h
  let j := padicValNat 5 (a+1)
  have hj : 1 ≤ j := (padicValNat_dvd_iff_le (by omega : a+1 ≠ 0)).mp (by simpa)
  have ht : 2*i ≤ j*p := by
    by_cases hq : p=5
    · subst p
      rw [padicValNat.self (by norm_num : 1 < 5)] at h
      unfold j at *
      omega
    · have hd : ¬ 5 ∣ p := by
        intro hh
        have := (Nat.dvd_prime hp).mp hh
        omega
      have hz : padicValNat 5 p = 0 := by
        by_contra nz
        exact hd ((dvd_iff_padicValNat_ne_zero hp.ne_zero).mpr nz)
      rw [hz,add_zero] at h
      have htwo := hp.two_le
      rw [h, mul_comm]
      exact Nat.mul_le_mul_left _ htwo
  have hlead : 4^j ≤ a := by
    have hdiv : 5^j ∣ a+1 := (padicValNat_dvd_iff_le (by omega : a+1 ≠ 0)).mpr le_rfl
    have hlt := Nat.pow_lt_pow_left (by norm_num : 4 < 5) (by omega : j ≠ 0)
    exact Nat.le_of_lt_succ (lt_of_lt_of_le hlt (Nat.le_of_dvd (by omega) hdiv))
  have hbound : 10^i ≤ a^p := calc
    _ ≤ (4^2)^i := Nat.pow_le_pow_left (by norm_num) _
    _ = 4^(2*i) := (pow_mul _ _ _).symm
    _ ≤ 4^(j*p) := Nat.pow_le_pow_right (by norm_num) ht
    _ = (4^j)^p := pow_mul _ _ _
    _ ≤ a^p := Nat.pow_le_pow_left hlead _
  omega

theorem denominator_obstruction {i p : ℕ} (hi : 0 < i) (hp : p.Prime)
    (r : ℚ) (hd : r.den = (10^i - 1)^2) (hn : (r.num : ZMod 3) = -1)
    (u : ℚ) : r ≠ u^p := by
  intro h
  subst r
  by_cases h2 : p = 2
  · subst p
    rw [Rat.num_pow, Int.cast_pow] at hn
    exact (by decide : ∀ a : ZMod 3, a^2 ≠ -1) _ hn
  · have hodd := hp.odd_of_ne_two h2
    rw [Rat.den_pow] at hd
    have hg : Nat.gcd 2 p = 1 := by
      rw [Nat.gcd_comm]
      exact (Nat.coprime_two_right.mpr hodd).gcd_eq_one
    obtain ⟨a,he,_⟩ := Nat.exists_eq_pow_of_pow_eq_pow (Or.inl (by norm_num : (2:ℕ) ≠ 0)) hd.symm
    rw [hg,Nat.div_one] at he
    apply decimal_minus_one hi hp hodd a
    rw [← he, Nat.sub_add_cancel (Nat.one_le_pow i 10 (by norm_num))]


/-- The constant coefficient after dividing by the common denominator.
The parameter v denotes the successor of the preceding run endpoint. -/
def partialValue (i q : ℕ) (S v : ℤ) : ℚ :=
  let c := (10:ℤ)^i - 1
  ((S * c^2 - 10^q*(v*c+1) : ℤ) : ℚ) / ((c^2 : ℤ) : ℚ)

theorem partial_obstruction {i p : ℕ} (hi : 0 < i) (hp : p.Prime)
    (q : ℕ) (S v : ℤ) (u : ℚ) : partialValue i q S v ≠ u^p := by
  let c := (10:ℤ)^i - 1
  let z := S*c^2 - 10^q*(v*c+1)
  have hc : 0 < c := sub_pos.mpr (one_lt_pow₀ (by norm_num) hi.ne')
  have hpos : 0 < c^2 := by positivity
  have h10 : IsCoprime (10:ℤ) c := by
    have h01 : IsCoprime ((10:ℤ)^i) c := by
      exact ⟨1,-1,by unfold c; ring⟩
    exact h01.of_isCoprime_of_dvd_left (dvd_pow_self _ hi.ne')
  have h1 : IsCoprime (v*c+1) c := isCoprime_one_left.mul_add_right_left v
  have hcop : IsCoprime z (c^2) := by
    unfold z
    rw [sub_eq_add_neg]
    exact ((h10.pow_left.mul_left h1).neg_left.pow_right).mul_add_right_left _
  have hred : z.natAbs.Coprime (c^2).natAbs :=
    (Int.gcd_eq_natAbs.symm.trans (Int.isCoprime_iff_gcd_eq_one.mp hcop))
  apply denominator_obstruction hi hp
  · change ((z : ℚ) / ((c^2 : ℤ) : ℚ)).den = _
    apply Int.natCast_inj.mp
    rw [Rat.den_div_eq_of_coprime hpos hred, Int.natCast_pow,
        Int.natCast_sub (Nat.one_le_pow i 10 (by norm_num))]
    simp [c]
  · change (((z : ℚ) / ((c^2 : ℤ) : ℚ)).num : ZMod 3) = _
    rw [Rat.num_div_eq_of_coprime hpos hred]
    unfold z c
    push_cast
    rw [show (10:ZMod 3) = 1 by decide]
    simp

/-- When the normalized value at zero is a p-th power times a
product of powers of factor ratios, at least one multiplicity survives. -/
theorem surviving_factor {ι : Type*} {i p : ℕ} (hi : 0 < i) (hp : p.Prime)
    (q : ℕ) (S v : ℤ) (y : ℚ) (J : Finset ι) (ratio : ι → ℚ) (m : ι → ℕ)
    (h : partialValue i q S v = y^p * ∏ j ∈ J, ratio j ^ m j) :
    ∃ j ∈ J, p.Coprime (m j) := by
  by_contra! bad
  have div (j : ι) (hj : j ∈ J) : p ∣ m j := by
    by_contra hnd
    exact bad j hj (hp.coprime_iff_not_dvd.mpr hnd)
  apply partial_obstruction hi hp q S v (y * ∏ j ∈ J, ratio j ^ (m j / p))
  rw [h, mul_pow, ← Finset.prod_pow]
  congr 1
  refine Finset.prod_congr rfl ?_
  intro j hj
  rw [← pow_mul, Nat.div_mul_cancel (div j hj)]

end Kashihara
#print axioms Kashihara.surviving_factor
