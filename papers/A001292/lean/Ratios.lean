import Decimal

noncomputable section
namespace Kashihara.Short
open Kashihara.Lattice
open Widths (Z)

/-!
# Exact correction for the two non-leading decimal positions

We take θ = 9/(9d-10), using only d in the denominator. This gives a
common elementary error bound for the two non-leading positions,
sufficient even after multiplication by every N in the cover.
-/

def theta (d : ℕ) : ℝ := 9/(9*(d:ℝ)-10)

variable {d n i : ℕ} {H : ℝ}

lemma theta_range (hd : 39 ≤ d) : 0 ≤ theta d ∧ theta d ≤ 0.0264 := by
  have h : 39 ≤ (d:ℝ) := by exact_mod_cast hd
  have e : 0 < 9*(d:ℝ)-10 := by linarith
  exact ⟨div_nonneg (by norm_num) e.le,(div_le_iff₀ e).mpr (by linarith)⟩

theorem ratio_eq (hd : 39 ≤ d) (hH : Z (d-1) < H) (hi : i ≤ 2) :
    rat d H i - rat d H 0 * (1-(i:ℝ)*theta d)/10^i =
    (1 - (1-(i:ℝ)*theta d)/10^i) / (9*H) := by
  have h₀ : 0 < H := (Z_nn _).trans_lt hH
  have h₁ : 39 ≤ (d:ℝ) := by exact_mod_cast hd
  have h₂ : 0 < 9*(d:ℝ)-10 := by linarith
  have hpow : (10:ℝ)^(d-1) = 10^(d-1-i)*10^i := by
    rw [← pow_add, Nat.sub_add_cancel (by omega)]
  unfold rat Z theta
  rw [Nat.sub_zero,hpow,Nat.cast_sub (show i ≤ d-1 by omega),
    Nat.cast_sub (show 1 ≤ d by omega), Nat.cast_one]
  field_simp
  ring

lemma error (hd : 39 ≤ d) (hH : Z (d-1) < H) (hi : i ≤ 2) (hn : n ≤ 180) :
    |(n:ℝ) * (rat d H i - rat d H 0 * (1-(i:ℝ)*theta d)/10^i)| ≤ 0.00005 := by
  rw [ratio_eq hd hH hi]
  have h₀ : 0 < H := (Z_nn _).trans_lt hH
  have h₁ := (Z_inc.monotone (by omega : 8 ≤ d-1)).trans_lt hH
  norm_num [Z] at h₁
  obtain ⟨ht,hu⟩ := theta_range hd
  have hi' : (i:ℝ) ≤ 2 := by exact_mod_cast hi
  have hz := mul_le_mul hi' hu ht (by norm_num : (0:ℝ) ≤ 2)
  have hpow : 1 ≤ (10:ℝ)^i := one_le_pow₀ (by norm_num)
  have hdiv : 0 ≤ (1-(i:ℝ)*theta d)/10^i ∧ (1-(i:ℝ)*theta d)/10^i ≤ 1 :=
    ⟨div_nonneg (by linarith) (by positivity), (div_le_one (by positivity)).mpr
      (by linarith [show 0 ≤ (i:ℝ)*theta d by positivity])⟩
  have he : (n:ℝ) ≤ 180 := by exact_mod_cast hn
  have e : 0 ≤ 1-(1-(i:ℝ)*theta d)/10^i := sub_nonneg.mpr hdiv.2
  rw [abs_of_nonneg (by positivity), ← mul_div_assoc, div_le_iff₀ (by positivity)]
  linarith [mul_nonneg (Nat.cast_nonneg (α:=ℝ) n) hdiv.1]

lemma first_tail (hd : 39 ≤ d) (hH : Z (d-1) < H) :
    rat d H 3 ≤ rat d H 0 / 1000 := by
  have h := Z_leap (d-1-3) 3
  rw [show d-1-3+3=d-1 by omega] at h
  have hh := (Z_nn _).trans_lt hH
  have g : 10^3 * rat d H 3 ≤ rat d H 0 := by
    rw [rat, rat, Nat.sub_zero, ← mul_div_assoc]
    exact div_le_div_of_nonneg_right h hh.le
  linarith

lemma short_scale (hd : 39 ≤ d) (hH : Z (d-1) < H) (hn : 0 < n) (hn' : n ≤ 180) :
    4*Z (max 9 (d-36)) ≤ H/n := by
  have h := (Z_leap (max 9 (d-36)) 3).trans (Z_inc.monotone (by omega :
    max 9 (d-36) + 3 ≤ d-1))
  have he : (n:ℝ) ≤ 180 := by exact_mod_cast hn'
  apply (le_div_iff₀ (Nat.cast_pos.mpr hn)).mpr
  linarith [mul_le_mul_of_nonneg_left he (Z_nn (max 9 (d-36))),Z_nn (max 9 (d-36))]

end Kashihara.Short
#print axioms Kashihara.Short.ratio_eq
