import Mathlib.Analysis.Real.Sqrt
import Mathlib.Data.Nat.Digits.Lemmas
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
A265432, A272684, A272685 and A273369.
The variable k is a suffix. The conclusion constructs arbitrarily large
prefixes at which k is the least admissible suffix.
-/

namespace LeastSuffix

def scale (k : ℕ) := 10 ^ (Nat.log 10 k + 1)
def cat (m k : ℕ) := m * scale k + k
def Square (x : ℕ) := ∃ z : ℕ, z ^ 2 = x
def Eligible (k : ℕ) := 0 < k ∧ Square (cat 1 k)
def Primitive (k : ℕ) := Eligible k ∧
  ¬ ∃ j r : ℕ, Eligible j ∧ 0 < r ∧ k = 100 ^ r * j
def LeastAt (m k : ℕ) := Eligible k ∧ Square (cat m k) ∧
  ∀ j : ℕ, Eligible j → Square (cat m j) → k ≤ j

lemma decimal_scale {k : ℕ} (hk : 0 < k) :
    scale k = 10 ^ (Nat.digits 10 k).length := by
  rw [Nat.length_digits 10 k (by decide) hk.ne']
  rfl

lemma scale_gt (k : ℕ) : k < scale k :=
  Nat.lt_pow_succ_log_self (by decide) k

lemma ten_dvd_scale (k : ℕ) : 10 ∣ scale k := by
  rw [scale, pow_succ]
  exact Nat.dvd_mul_left _ _

lemma remove_pair {j : ℕ} (hj : 0 < j) (m : ℕ) :
    cat m (100 * j) = 100 * cat m j := by
  have h : Nat.log 10 (100 * j) = Nat.log 10 j + 2 := by
    rw [show 100 * j = j * 10 * 10 by ring,
        Nat.log_mul_base (by decide) (by positivity),
        Nat.log_mul_base (by decide) hj.ne']
  unfold cat scale
  rw [h, show Nat.log 10 j + 2 + 1 = Nat.log 10 j + 1 + 2 by omega, pow_add]
  ring

lemma square_drop {x : ℕ} (h : Square (100 * x)) : Square x := by
  obtain ⟨z, hz⟩ := h
  have hd : 10 ^ 2 ∣ z ^ 2 := by rw [hz]; exact ⟨x, rfl⟩
  obtain ⟨a, ha⟩ := (Nat.pow_dvd_pow_iff (by decide : 2 ≠ 0)).mp hd
  rw [ha, mul_pow] at hz
  exact ⟨a, Nat.mul_left_cancel (by decide : 0 < 100) hz⟩

lemma drop_zero {k : ℕ} (h : Eligible k) (h0 : 10 ∣ k) :
    ∃ j, 0 < j ∧ k = 100 * j := by
  obtain ⟨hk, x, hx⟩ := h
  simp only [cat, one_mul] at hx
  have h10 := Nat.le_of_dvd hk h0
  have hd : 100 ∣ scale k := by
    have ht : 1 ≤ Nat.log 10 k :=
      Nat.le_log_of_pow_le (by decide) (by simpa using h10)
    exact Nat.pow_dvd_pow 10 (show 2 ≤ Nat.log 10 k + 1 by omega)
  have he : 10 ∣ x ^ 2 := by rw [hx]; exact dvd_add (ten_dvd_scale k) h0
  have hx10 : 10 ∣ x := by
    have hm := Nat.mod_eq_zero_of_dvd he
    rw [Nat.pow_mod] at hm
    have hu : x % 10 < 10 := Nat.mod_lt _ (by decide)
    apply Nat.dvd_of_mod_eq_zero
    interval_cases x % 10 <;> norm_num at *
  have hx100 : 100 ∣ x ^ 2 := pow_dvd_pow_of_dvd hx10 2
  rw [hx] at hx100
  obtain ⟨j, hj⟩ := (Nat.dvd_add_iff_right hd).mpr hx100
  exact ⟨j, by omega, hj⟩

lemma last_digit {k : ℕ} (h : Primitive k) : ¬ 10 ∣ k := by
  intro h0
  obtain ⟨j, hj, he⟩ := drop_zero h.1 h0
  have hs := h.1.2
  rw [he, remove_pair hj] at hs
  exact h.2 ⟨j, 1, ⟨hj, square_drop hs⟩, by decide, by simpa using he⟩

lemma least_digit {m k : ℕ} (h : LeastAt m k) : ¬ 10 ∣ k := by
  intro h0
  obtain ⟨j, hj, he⟩ := drop_zero h.1 h0
  have hs := h.1.2
  have ht := h.2.1
  rw [he, remove_pair hj] at hs ht
  have := h.2.2 j ⟨hj, square_drop hs⟩ (square_drop ht)
  omega

lemma primitive_iff (k : ℕ) : Primitive k ↔ Eligible k ∧ ¬ 10 ∣ k := by
  refine ⟨fun h => ⟨h.1, last_digit h⟩, ?_⟩
  rintro ⟨hk, hn⟩
  refine ⟨hk, ?_⟩
  rintro ⟨j, _ | r, _, hr, he⟩
  · omega
  rw [pow_succ] at he
  apply hn
  exact ⟨100 ^ r * 10 * j, by rw [he]; ring⟩

/-- A shorter suffix is compared at the same scale by a power of ten. -/
lemma aligned {j k m w z : ℕ} (hj : j < k)
    (hw : w ^ 2 = cat m k) (hz : z ^ 2 = cat m j) :
    ∃ g : ℕ, scale k = 10 ^ g * scale j ∧
      w ^ 2 + 10 ^ g * j = 10 ^ g * z ^ 2 + k ∧ 10 ^ g * j < scale k := by
  obtain ⟨g, hg⟩ := Nat.exists_eq_add_of_le (Nat.log_monotone (b := 10) hj.le)
  have e : scale k = 10 ^ g * scale j := by
    unfold scale
    rw [hg, show Nat.log 10 j + g + 1 = g + (Nat.log 10 j + 1) by omega, pow_add]
  refine ⟨g, e, ?_, ?_⟩
  · rw [hw, hz]
    unfold cat
    rw [e]
    ring
  · rw [e]
    exact Nat.mul_lt_mul_of_pos_left (scale_gt j) (by positivity)

lemma real_gap {w y a b D t : ℝ} (hD : 0 < D) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (ha' : a < D) (hb' : b < D) (hw : t * D ≤ w) (hy : 0 ≤ y)
    (hw0 : 0 ≤ w) (eq : w ^ 2 + a = y ^ 2 + b) :
    |w - y| * t < 1 := by
  have h : |w ^ 2 - y ^ 2| < D := abs_lt.mpr ⟨by linarith, by linarith⟩
  rw [sq_sub_sq, abs_mul, abs_of_nonneg (add_nonneg hw0 hy)] at h
  apply lt_of_mul_lt_mul_right _ hD.le
  rw [one_mul, mul_assoc, mul_comm]
  exact lt_of_le_of_lt (mul_le_mul_of_nonneg_right (by linarith : t * D ≤ w + y)
    (abs_nonneg _)) h

lemma close_root {w y a b D t : ℕ} (hD : 0 < D) (ha : a < D) (hb : b < D)
    (hw : t * D ≤ w) (eq : w ^ 2 + a = 10 * y ^ 2 + b) :
    |(w : ℝ) - Real.sqrt 10 * y| * t < 1 := by
  refine real_gap (D := (D : ℝ)) (a := a) (b := b) (by exact_mod_cast hD)
    (by positivity) (by positivity) (by exact_mod_cast ha) (by exact_mod_cast hb)
    (by exact_mod_cast hw) (by positivity) (by positivity) ?_
  rw [mul_pow, Real.sq_sqrt (by norm_num)]
  exact_mod_cast eq

lemma integral_gap {w y a b D : ℕ} (ha : a < D) (hb : b < D)
    (hw : D ≤ w) (eq : w ^ 2 + a = y ^ 2 + b) : a = b := by
  rcases lt_trichotomy w y with h | h | h
  · have h1 := Nat.pow_le_pow_left (show w+1 ≤ y by omega) 2
    nlinarith
  · rw [h] at eq; omega
  · have h1 := Nat.pow_le_pow_left (show y+1 ≤ w by omega) 2
    nlinarith

lemma competitor {k m t w : ℕ} (h : Primitive k)
    (hw : w ^ 2 = cat m k) (ht : 1 ≤ t) (hl : t * scale k ≤ w)
    (bad : ¬ LeastAt m k) :
    ∃ z : ℕ, |(w : ℝ) - Real.sqrt 10 * z| * t < 1 := by
  have hbad : ¬ ∀ j, Eligible j → Square (cat m j) → k ≤ j :=
    fun ok => bad ⟨h.1, ⟨w, hw⟩, ok⟩
  push Not at hbad
  obtain ⟨j, _, ⟨z, hz⟩, hj⟩ := hbad
  obtain ⟨g, _, eq, ha⟩ := aligned hj hw hz
  rcases Nat.even_or_odd g with ⟨r, er⟩ | ⟨r, er⟩
  · have eq' : w ^ 2 + 10 ^ g * j = (10 ^ r * z) ^ 2 + k := by
      rw [eq, mul_pow, ← pow_mul, er, mul_two]
    have hle : scale k ≤ t * scale k := by
      simpa using Nat.mul_le_mul_right (scale k) ht
    have he := integral_gap ha (scale_gt k) (hle.trans hl) eq'
    cases g with
    | zero => simp at he; omega
    | succ g =>
      exfalso
      apply last_digit h
      exact ⟨10 ^ g * j, by rw [← he, pow_succ]; ring⟩
  · refine ⟨10 ^ r * z, close_root (by exact Nat.lt_of_le_of_lt (Nat.zero_le _) (scale_gt k))
        ha (scale_gt k) hl ?_⟩
    rw [eq, er, pow_succ, mul_comm 2 r, pow_mul, mul_pow]
    ring

/-- Cancellation of two decimal scales leaves an integer norm. -/
lemma separation {v t : ℝ} (hv : 1 ≤ v) (ht : 10 * v ≤ t)
    (x y a b : ℝ) (he : 2 * x - y = v)
    (h1 : |x - a| * t < 1) (h2 : |y - b| * (2 * t) < 1) :
    |v ^ 2 - (2 * a - b) ^ 2| < 1 := by
  have ht0 : 0 ≤ t := by linarith
  have h3 : |v - (2 * a - b)| * t < 3 := by
    have h := abs_sub_le (2 * (x - a)) 0 (y - b)
    rw [sub_zero, zero_sub, abs_neg, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)] at h
    rw [show v - (2 * a - b) = 2 * (x - a) - (y - b) by linarith]
    apply lt_of_le_of_lt (mul_le_mul_of_nonneg_right h ht0)
    linarith
  have h0 := abs_nonneg (v - (2 * a - b))
  have h4 := mul_le_mul_of_nonneg_left ht h0
  have h5 : |v - (2 * a - b)| < 1 := by
    have := mul_le_mul_of_nonneg_left hv h0
    linarith
  obtain ⟨lo, hi⟩ := abs_lt.mp h5
  have h6 : |v + (2 * a - b)| ≤ 3 * v :=
    (abs_lt.mpr ⟨by linarith, by linarith⟩).le
  rw [sq_sub_sq, abs_mul]
  apply lt_of_le_of_lt (mul_le_mul_of_nonneg_right h6 h0)
  linarith

lemma norm_gap {v : ℕ} (hn : ¬ 10 ∣ v ^ 2) (a b : ℕ) :
    1 ≤ |(v : ℝ) ^ 2 - (2 * (Real.sqrt 10 * a) - Real.sqrt 10 * b) ^ 2| := by
  have hne : (v : ℤ) ^ 2 - 10 * (2 * (a : ℤ) - b) ^ 2 ≠ 0 := by
    intro h
    apply hn
    have he : (10 : ℤ) ∣ (v : ℤ) ^ 2 := ⟨_, sub_eq_zero.mp h⟩
    exact_mod_cast he
  rw [show 2 * (Real.sqrt 10 * a) - Real.sqrt 10 * b =
      Real.sqrt 10 * (2 * a - b) by ring, mul_pow, Real.sq_sqrt (by norm_num)]
  exact_mod_cast Int.one_le_abs hne

def index (k v t : ℕ) := 1 + 2 * v * t + scale k * t ^ 2

lemma lift_root {k v : ℕ} (hv : v ^ 2 = cat 1 k) (t : ℕ) :
    (v + t * scale k) ^ 2 = cat (index k v t) k := by
  unfold cat at *
  unfold index
  rw [add_sq, hv]
  ring

theorem two_indices {k v t : ℕ} (h : Primitive k) (hv : v ^ 2 = cat 1 k)
    (ht : 10 * v ≤ t) :
    LeastAt (index k v t) k ∨ LeastAt (index k v (2 * t)) k := by
  have hk := h.1.1
  have hv1 : 1 ≤ v := by
    have hh := hv
    simp only [cat, one_mul] at hh
    by_contra! hn
    have : v = 0 := by omega
    simp [this] at hh
    omega
  have hn : ¬ 10 ∣ v ^ 2 := by
    rw [hv, cat, one_mul, ← Nat.dvd_add_iff_right (ten_dvd_scale k)]
    exact last_digit h
  by_contra! bad
  obtain ⟨a, h1⟩ := competitor (t := t) h (lift_root hv t) (by omega) (by omega) bad.1
  obtain ⟨b, h2⟩ := competitor (t := 2*t) h (lift_root hv (2*t)) (by omega) (by omega) bad.2
  push_cast at h1 h2
  exact (norm_gap hn a b).not_gt
    (separation (v := v) (t := t) (by exact_mod_cast hv1) (by exact_mod_cast ht)
      (v + (t : ℝ) * scale k) (v + 2 * (t : ℝ) * scale k) _ _ (by ring) h1 h2)

theorem arbitrarily_large {k : ℕ} (h : Primitive k) (N : ℕ) :
    ∃ m : ℕ, N < m ∧ LeastAt m k := by
  obtain ⟨v, hv⟩ := h.1.2
  let t := 10 * v + N + 1
  have hi (u : ℕ) (hu : t ≤ u) : N < index k v u := by
    have hD : 1 ≤ scale k := by have := scale_gt k; omega
    have h1 := Nat.mul_le_mul_right (u^2) hD
    have h2 : N + 1 ≤ u := by unfold t at hu; omega
    unfold index
    nlinarith
  rcases two_indices h hv (t := t) (by unfold t; omega) with h1 | h2
  · exact ⟨_, hi _ le_rfl, h1⟩
  · exact ⟨_, hi (2*t) (by omega), h2⟩

theorem range_iff (k : ℕ) : (∃ m, LeastAt m k) ↔ Primitive k := by
  constructor
  · rintro ⟨m, hm⟩
    exact (primitive_iff k).mpr ⟨hm.1, least_digit hm⟩
  · intro hk
    obtain ⟨m, _, hm⟩ := arbitrarily_large hk 0
    exact ⟨m, hm⟩

#print axioms two_indices
#print axioms arbitrarily_large
#print axioms range_iff

end LeastSuffix
