import Long
import Swept
import Tent

noncomputable section
namespace Kashihara.Lattice
open Kashihara.Polygon
open MeasureTheory
open scoped ENNReal
open Widths (tent two_tents Z)

/-!
# Parameters of the alternative bound

If d≥39 we can group coordinates after r=29 or r=35. The first
three heights may fall short of one. It suffices that one of the
first two heights is at least 0.9 Z_{d-1}/H.
-/

def wrap (x t : ℝ) := if x < t then 1+x-t else x-t

lemma wrap_unit {x t : ℝ} (hx₀ : 0 ≤ x) (hx₁ : x < 1) (ht₀ : 0 ≤ t) (ht₁ : t ≤ 1) :
    0 ≤ wrap x t ∧ wrap x t ≤ 1 := by
  unfold wrap
  split_ifs <;> constructor <;> linarith

lemma wrap_height {x t v : ℝ} (hv : 0 ≤ v) (_he : v ≤ x)
    (hx : x < 1) (ht : v < t) (ht' : t ≤ 1) :
    roof (x-v) x (wrap x t) = tent x v t := by
  unfold wrap roof tent
  split_ifs with h
  · rw [max_eq_right (by linarith : x-v-(1+x-t) ≤ 0),zero_div,sub_zero,
      max_eq_left (by linarith : 0 ≤ 1+x-t-x)]
    have h₀ : 0 < 1-x := by linarith
    field_simp
    ring
  · rw [max_eq_left (by linarith : 0 ≤ x-v-(x-t)),
      max_eq_right (by linarith : x-t-x ≤ 0),zero_div,sub_zero]
    have h₀ : 0 < x-v := by linarith
    field_simp
    ring

def admissible (d r : ℕ) : Prop :=
  (r = 29 ∧ 39 ≤ d ∧ d ≤ 44) ∨ (r = 35 ∧ 45 ≤ d)

variable {d r : ℕ} {H x : ℝ}

lemma sizes (h : admissible d r) :
    3 ≤ r ∧ r+10 ≤ d ∧ max 9 (d-36) ≤ d-1-r := by
  unfold admissible at h
  omega

lemma Z_nn (i : ℕ) : 0 ≤ Z i := by
  induction i with
  | zero => norm_num [Z]
  | succ i ih => linarith [Widths.Z_step i]

lemma Z_lt (i : ℕ) : 10*Z i < Z (i+1) := by
  have h : 1 ≤ (10:ℝ)^i := one_le_pow₀ (by norm_num)
  unfold Z
  rw [pow_succ]
  push_cast
  linarith

lemma Z_inc : StrictMono Z :=
  strictMono_nat_of_lt_succ (fun i => by linarith [Z_lt i, Z_nn i])

lemma Z_pos {i : ℕ} (hi : 0 < i) : 0 < Z i := lt_of_le_of_lt (Z_nn 0) (Z_inc hi)

lemma Z_leap (i n : ℕ) : 10^n*Z i ≤ Z (i+n) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, show i+n.succ = i+n+1 by omega]
    linarith [Z_lt (i+n)]

def rat (d : ℕ) (H : ℝ) (i : ℕ) := Z (d-1-i) / H

lemma rat_nonneg (d : ℕ) {H : ℝ} (hH : 0 < H) (i : ℕ) :
    0 ≤ rat d H i := div_nonneg (Z_nn _) hH.le

lemma rat_anti (d : ℕ) {H : ℝ} (hH : 0 < H) : Antitone (rat d H) := by
  intro i j hij
  exact div_le_div_of_nonneg_right (Z_inc.monotone (by omega)) hH.le

lemma rat_pos (hH : Z (d-1) < H) {i : ℕ} (hi : i+1 < d) :
    0 < rat d H i := div_pos (Z_pos (by omega)) ((Z_nn _).trans_lt hH)

lemma rat_lt (hH : Z (d-1) < H) (i : ℕ) :
    rat d H i < 1 := by
  have h := (Z_nn _).trans_lt hH
  apply (rat_anti d h (Nat.zero_le i)).trans_lt
  simpa [rat] using (div_lt_one h).mpr hH

lemma ratios (hd : admissible d r) (hH : Z (d-1) < H) :
    rat d H 3 ≤ 0.001 ∧ rat d H 3 < rat d H 1 ∧
    rat d H 1 < rat d H 0 ∧ 0.9*rat d H 0 ≤ rat d H 0 - rat d H 1 := by
  have h := (Z_nn _).trans_lt hH
  have hs := sizes hd
  have h₀ : 10^3 * rat d H 3 ≤ rat d H 0 := by
    rw [rat,rat, ← mul_div_assoc]
    apply div_le_div_of_nonneg_right _ h.le
    have hh := Z_leap (d-1-3) 3
    rw [show d-1-3+3=d-1 by omega] at hh
    simpa using hh
  have h₁ : 10 * rat d H 1 < rat d H 0 := by
    rw [rat,rat, ← mul_div_assoc]
    apply div_lt_div_of_pos_right _ h
    have hh := Z_lt (d-1-1)
    rw [show d-1-1+1=d-1 by omega] at hh
    simpa using hh
  exact ⟨by linarith [rat_lt hH 0],div_lt_div_of_pos_right (Z_inc (by omega)) h,
    by linarith [rat_nonneg d h 1],by linarith⟩

set_option maxRecDepth 4096 in
set_option maxHeartbeats 600000 in
theorem decimal_threshold (hd : admissible d r) (hH : Z (d-1) < H) :
    ENNReal.ofReal (rat d H r * 2^(r+2)) <
    ENNReal.ofReal (4*0.007*(0.9*rat d H 0)*0.241^(r+1)) := by
  have hs := sizes hd
  have hp := rat_pos hH (i:=0) (by omega)
  have h := (Z_nn _).trans_lt hH
  apply (ENNReal.ofReal_lt_ofReal_iff (by positivity)).mpr
  rcases hd with ⟨rfl,h₁,h₂⟩ | ⟨rfl,h₁⟩
  · have he : 3*10^29 * rat d H 29 ≤ rat d H 0 := by
      rw [rat, rat, ← mul_div_assoc]
      apply div_le_div_of_nonneg_right _ h.le
      interval_cases d <;> norm_num [Z]
    linarith
  · have he : 10^35 * rat d H 35 ≤ rat d H 0 := by
      rw [rat, rat, ← mul_div_assoc]
      apply div_le_div_of_nonneg_right _ h.le
      have hh := Z_leap (d-1-35) 35
      rw [show d-1-35+35=d-1 by omega] at hh
      simpa using hh
    linarith

end Kashihara.Lattice
#print axioms Kashihara.Lattice.decimal_threshold
