import Widths
import Mathlib.Analysis.SpecialFunctions.Log.Basic

noncomputable section
namespace Kashihara.Widths
open Real Finset

/-!
# The n = 840 profile for the infinite range

The main text uses V/X ≤ 2700000; the alternative lattice proof
allows a much larger budget. The estimate below applies to both.
-/

lemma decimal_log : 2 ≤ log 10 ∧ log 10 ≤ 3 := by
  have hl := log_le_log (by norm_num : (0:ℝ) < (5/4)^10)
    (by norm_num : (5/4:ℝ)^10 ≤ 10)
  have hu := log_le_log (by norm_num : (0:ℝ) < 10)
    (by norm_num : (10:ℝ) ≤ (3/2)^6)
  rw [log_pow] at hl hu
  have he := log_le_sub_one_of_pos (show 0 < (5/4:ℝ)⁻¹ by norm_num)
  rw [log_inv] at he
  have hu' := log_le_sub_one_of_pos (show 0 < (3/2:ℝ) by norm_num)
  norm_num only [Nat.cast_ofNat] at hl hu
  constructor <;> linarith

def bad (N : ℝ) : ℝ :=
  ∑ p ∈ ({2,3,5,7} : Finset ℕ), log (2 * (p:ℝ) * 840^2 * N)

def cost (d : ℕ) (N L V : ℝ) : ℝ :=
  2*log (4 * ((d:ℝ)+2) * L) + log N + log L/2 + log 2 +
    bad N + V + (0.2488/N) * ((15*d+8)*log 10 + log 11)

lemma bad_bound {N d : ℝ} (hN : 0 < N) (hlog : log N ≤ 4*d) :
    bad N ≤ 4 * (24+4*d) := by
  have h₀ : log (10^8) ≤ 24 := by
    rw [log_pow, Nat.cast_ofNat]
    linarith [decimal_log.2]
  have hp (p : ℕ) (hp : p ∈ ({2,3,5,7} : Finset ℕ)) :
      log (2 * (p:ℝ) * 840^2 * N) ≤ 24 + 4*d := by
    have h : 0 < 2 * (p:ℝ) * 840^2 ∧ 2 * (p:ℝ) * 840^2 ≤ 10^8 := by
      simp only [mem_insert, mem_singleton] at hp
      rcases hp with rfl | rfl | rfl | rfl <;> norm_num
    rw [log_mul h.1.ne' hN.ne']
    exact add_le_add ((log_le_log h.1 h.2).trans h₀) hlog
  unfold bad
  apply (sum_le_sum hp).trans
  rw [sum_const, nsmul_eq_mul]
  norm_num

set_option maxHeartbeats 600000 in
theorem cost_bound {d : ℕ} {N L V cap : ℝ}
    (hd : 29 ≤ d) (hN : 1 ≤ N) (hN' : N ≤ (d:ℝ)*10^d)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ cap) :
    cost d N L V ≤ cap + 30*(d:ℝ)^2 := by
  have hd' : 29 ≤ (d:ℝ) := by exact_mod_cast hd
  have hd₀ : 0 < (d:ℝ) := by linarith
  have hg : 0 < N := by linarith
  have lN : log N ≤ 4*(d:ℝ) := by
    have e := log_le_log hg hN'
    rw [log_mul hd₀.ne' (by positivity),log_pow] at e
    linarith [log_le_sub_one_of_pos hd₀, mul_le_mul_of_nonneg_left decimal_log.2 hd₀.le]
  have lL : log L ≤ 3*(d:ℝ)*(d+1) := by
    have e := log_le_log hl hl'
    rw [log_pow, Nat.cast_mul, Nat.cast_add, Nat.cast_one] at e
    linarith [mul_le_mul_of_nonneg_left decimal_log.2
      (by positivity : 0 ≤ (d:ℝ)*(d+1))]
  have ht : (0.2488/N) * ((15*(d:ℝ)+8)*log 10 + log 11) ≤ 45*d+34 := by
    have h : 0.2488/N ≤ 1 := (div_le_iff₀ hg).mpr (by linarith)
    have h₁ : (15*(d:ℝ)+8)*log 10 + log 11 ≤ 45*d+34 := by
      linarith [log_le_sub_one_of_pos (show 0 < (11:ℝ) by norm_num),
        mul_le_mul_of_nonneg_left decimal_log.2 (by positivity : 0 ≤ 15*(d:ℝ)+8)]
    exact (mul_le_mul_of_nonneg_left h₁ (by positivity)).trans
      ((mul_le_mul_of_nonneg_right h (by positivity : 0 ≤ 45*(d:ℝ)+34)).trans_eq (one_mul _))
  have h₀ : 0 < 4*((d:ℝ)+2) := by positivity
  rw [cost,log_mul h₀.ne' hl.ne']
  linarith [bad_bound hg lN,log_le_sub_one_of_pos h₀,
    log_le_sub_one_of_pos (show (0:ℝ) < 2 by norm_num),
    mul_le_mul_of_nonneg_left hd' hd₀.le]

theorem large_width {d : ℕ} {N L V scale A : ℝ}
    (hd : 29 ≤ d) (hN : 1 ≤ N) (hN' : N ≤ (d:ℝ)*10^d)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 2700000)
    (hscale : 4 * Z (max 8 (d-29)) ≤ scale) (ha : A ≤ 0.2483) :
    100*d ≤ scale ∧ 16*840 + 100 ≤ scale*log 10 ∧
    ¬ 0.2488*(scale*log 10) ≤ A*(scale*log 10) + cost d N L V := by
  have hm := margin d
  have h : 100*(d:ℝ) ≤ scale := by linarith [sq_nonneg ((d:ℝ)-1)]
  have hs : 0 ≤ scale := by linarith [(show (0:ℝ) ≤ 100*d by positivity)]
  have hy := mul_le_mul_of_nonneg_left decimal_log.1 hs
  exact ⟨h,by linarith [sq_nonneg (d:ℝ)],contradiction (d:=d) le_rfl ha
    (by linarith) (cost_bound hd hN hN' hl hl' hv)⟩

end Kashihara.Widths
#print axioms Kashihara.Widths.large_width
