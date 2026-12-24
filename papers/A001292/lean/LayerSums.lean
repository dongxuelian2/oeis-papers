import Slope
import ArithCharge

/-!
# Moment bounds for the full set of layers

The first moment of the layer lengths only grows logarithmically with
the number of frequencies. Telescoping bounds valid for every positive
cutoff suffice. Round the 96 reciprocal endpoints upwards to integers.
-/
noncomputable section
namespace Kashihara.Tests
open Real Finset Profile SieveLog Charge

def H (k : ℕ) := 420 / (k:ℝ)

set_option maxRecDepth 20000 in
set_option maxHeartbeats 6000000 in
theorem integers : ∑ k ∈ units, 420/k = 785 := by
  rw [units]
  decide +kernel

lemma H_pos {k : ℕ} (hk : k ∈ units) : 0 < H k := by
  rw [units] at hk
  have h : 0 < k := (mem_filter.mp hk).2.1
  unfold H
  positivity

theorem H_sum : ∑ k ∈ units, H k ≤ 881 := by
  have le (k : ℕ) (hk : k ∈ units) : H k ≤ (↑(420/k):ℝ) + 1 := by
    simp only [units,mem_filter,mem_range] at hk
    rw [H,div_le_iff₀ (Nat.cast_pos.mpr hk.2.1)]
    exact_mod_cast (Nat.div_lt_iff_lt_mul hk.2.1).mp (Nat.lt_succ_self (420/k)) |>.le
  apply (sum_le_sum le).trans
  rw [sum_add_distrib,sum_const,nsmul_eq_mul,count,← Nat.cast_sum,integers]
  norm_num

def freq : Layer → ℕ
  | none => 0
  | some (_,l) => l

def length (i : Layer) := mass (center i) (half i)

lemma row_valid (k l : ℕ) (hk : k ∈ units) :
    0 < half (some (k,l)) ∧ half (some (k,l)) < 1 := by
  simp only [units,mem_filter,mem_range] at hk
  have h₀ := Nat.cast_pos (α:=ℝ) |>.mpr hk.2.1
  have h₁ : (k:ℝ) < 420 := by exact_mod_cast hk.1
  simp only [half]
  constructor <;> linarith

lemma length_value (k l : ℕ) (hk : k ∈ units) :
    length (some (k,l)) = width (2*l+1) (1-2*(k:ℝ)/840) := by
  have h := row_valid k l hk
  unfold length
  apply mass_eval h.1
  exact h.2.trans_le (by simp [center])

lemma head (k : ℕ) (hk : k ∈ units) : length (some (k,0)) ≤ H k := by
  let b : ℝ := 1-2*(k:ℝ)/840
  have h : 0 < b ∧ b < 1 := row_valid k 0 hk
  have h₀ : 0 < 1-b := by linarith
  have h₁ : 0 < 1+b := by linarith
  have h₂ : H k = 1/(1-b) := by
    rw [H,show 1-b = (k:ℝ)/420 by unfold b; ring,div_div_eq_mul_div,one_mul]
  rw [length_value k 0 hk,h₂,Nat.cast_zero,mul_zero,zero_add]
  change width 1 b ≤ _
  rw [width,sq,one_mul,show 1-b^2 = (1-b)*(1+b) by ring]
  field_simp
  linarith

lemma tail {a : ℝ} (h : 0 < a ∧ a < 1) (l : ℕ) (hl : 0 < l) :
    width (2*l+1) a ≤ 1/(2*l) - 1/(2*((l:ℝ)+1)) ∧
    (l:ℝ)*width (2*l+1) a ≤ (log ((l:ℝ)+1)-log l)/2 := by
  have h₀ : (0:ℝ) < l := Nat.cast_pos.mpr hl
  have h₁ : 0 < 4*(l:ℝ)*(l+1) := by positivity
  have h₂ : 4*(l:ℝ)*(l+1) ≤ (2*(l:ℝ)+1)^2 - a^2 := by nlinarith [h.1,h.2]
  have u : width (2*l+1) a ≤ 2/(4*(l:ℝ)*(l+1)) :=
    (div_le_div_iff₀ (h₁.trans_le h₂) h₁).mpr (by
      linarith [mul_le_mul_of_nonneg_right h.2.le h₁.le])
  constructor
  · exact u.trans_eq (by field_simp; ring)
  · have h := log_le_sub_one_of_pos (div_pos h₀ (by positivity : 0 < (l:ℝ)+1))
    rw [log_div h₀.ne' (by positivity)] at h
    apply (mul_le_mul_of_nonneg_left u h₀.le).trans
    have e : (l:ℝ)*(2/(4*l*(l+1))) = (1 - (l:ℝ)/(l+1))/2 := by field_simp; ring
    rw [e]
    linarith

theorem layer_sum (k m : ℕ) (hk : k ∈ units) (hm : 0 < m) :
    (∑ l ∈ range m, length (some (k,l))) ≤ H k + 1/2 - 1/(2*m) ∧
    (∑ l ∈ range m, (l:ℝ)*length (some (k,l))) ≤ log m / 2 := by
  induction m,hm using Nat.le_induction with
  | base =>
    simp only [range_one,sum_singleton,Nat.cast_one,Nat.cast_zero,zero_mul,log_one]
    exact ⟨by linarith [head k hk],by norm_num⟩
  | succ m hm ih =>
    have h := tail (row_valid k m hk) m hm
    rw [sum_range_succ,sum_range_succ,Nat.cast_succ,length_value k m hk]
    simp only [half] at h
    constructor <;> linarith [ih.1,ih.2,h.1,h.2]

end Kashihara.Tests
#print axioms Kashihara.Tests.integers
#print axioms Kashihara.Tests.layer_sum
