import Seams
import Compression

/-!
# Integer positions and the nearest-integer rule

digitsThrough d m counts the digits contributed by [1,m] at the
first d widths, using the intersection of each width interval
[10^(i-1),10^i) with [1,m+1). The cut occurs after k, so that
the distances from the right are D(k)-Z_i modulo the total length.
-/

noncomputable section
namespace Kashihara.Decimal
open Kashihara.Lattice Widths
open scoped Matrix

def digitsThrough : ℕ → ℕ → ℕ
  | 0,_ => 0
  | d+1,m => digitsThrough d m + (d+1) * (min (10^(d+1)) (m+1)-10^d)

def seam (d : ℕ) := digitsThrough d (10^d-1)

variable {d m k H s z j N : ℕ}

lemma digits_mono (d : ℕ) : Monotone (digitsThrough d) := by
  induction d with
  | zero => exact fun _ _ _ => le_rfl
  | succ d ih =>
    intro x y h
    rw [digitsThrough,digitsThrough]
    exact Nat.add_le_add (ih h) (Nat.mul_le_mul_left _ (by omega))

lemma saturated (h : 10^d ≤ m+1) : digitsThrough d m = seam d := by
  induction d generalizing m with
  | zero => rfl
  | succ d ih =>
    have hp : 0 < (10:ℕ)^d := by positivity
    have hp' : 0 < (10:ℕ)^(d+1) := by positivity
    have ht : (10:ℕ)^d ≤ 10^(d+1) := by rw [pow_succ]; omega
    conv_rhs => unfold seam
    simp only [digitsThrough]
    rw [ih (ht.trans h),
      ih (m:=10^(d+1)-1) (by omega),min_eq_left h,
      Nat.sub_add_cancel hp', min_self]

theorem seam_eq (d : ℕ) : (seam d : ℝ) = Z d := by
  induction d with
  | zero => norm_num [seam,digitsThrough,Z]
  | succ d ih =>
    have h : 0 < (10:ℕ)^(d+1) := by positivity
    have ht : (10:ℕ)^d ≤ 10^(d+1) := by rw [pow_succ]; omega
    unfold seam
    rw [digitsThrough,saturated (by omega),Nat.sub_add_cancel h,min_self]
    rw [Nat.cast_add,ih,Nat.cast_mul,Nat.cast_sub ht]
    unfold Z
    push_cast
    rw [pow_succ]
    ring

lemma digit_bounds (hd : 0 < d) (hl : 10^(d-1) ≤ m) (hu : m < 10^d) (hk : k < m) :
    digitsThrough d k < digitsThrough d m ∧
    Z (d-1) < digitsThrough d m ∧ (digitsThrough d m:ℝ) ≤ d*10^d := by
  obtain ⟨d,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hd.ne'
  simp only [Nat.succ_sub_one, Nat.succ_eq_add_one] at hl hu ⊢
  have ht := Nat.mul_lt_mul_of_pos_left
    (by omega : min (10^(d+1)) (k+1)-10^d < min (10^(d+1)) (m+1)-10^d)
    (by omega : 0 < d+1)
  have e : digitsThrough (d+1) k < digitsThrough (d+1) m :=
    Nat.add_lt_add_of_le_of_lt (digits_mono d hk.le) ht
  have a : seam d < digitsThrough (d+1) m := by
    rw [digitsThrough,saturated (show 10^d ≤ m+1 by omega)]
    exact Nat.lt_add_of_pos_right (by omega)
  have b : digitsThrough (d+1) m ≤ seam (d+1) :=
    digits_mono (d+1) (show m ≤ 10^(d+1)-1 by omega)
  refine ⟨e,by rw [← seam_eq];exact_mod_cast a,(Nat.cast_le.mpr b).trans ?_⟩
  rw [seam_eq]
  have h : (1:ℝ) ≤ 10^(d+1) := one_le_pow₀ (by norm_num)
  unfold Z
  linarith

def slot (d H s : ℕ) : Index d → ℕ :=
  Sum.elim (fun i => (s+H-seam (d-1-i.val))%H) ![0,H]

lemma mod_eq (hs : s < H) (hz : z < H) :
    (((s+H-z)%H:ℕ):ℝ)/H = wrap ((s:ℝ)/H) ((z:ℝ)/H) := by
  have hp : (0:ℝ) < H := Nat.cast_pos.mpr (by omega)
  simp only [wrap,div_lt_div_iff_of_pos_right hp,Nat.cast_lt]
  by_cases h : s < z
  · rw [if_pos h,Nat.mod_eq_of_lt (by omega),Nat.cast_sub (by omega),Nat.cast_add]
    field_simp
    ring
  · rw [if_neg h,show s+H-z=s-z+H by omega,Nat.add_mod_right,
      Nat.mod_eq_of_lt (by omega),Nat.cast_sub (by omega),sub_div]

theorem slot_seams (hs : s < H) (hH : Z (d-1) < H) (i : Index d) :
    (slot d H s i:ℝ)/H = seams d H ((s:ℝ)/H) i := by
  cases i with
  | inr i =>
    have hp : (0:ℝ) < H := Nat.cast_pos.mpr (by omega)
    fin_cases i <;> simp [slot,seams,hp.ne']
  | inl i =>
    have he : (seam (d-1-i.val):ℝ) < H := by
      rw [seam_eq]
      exact (Z_inc.monotone (by omega)).trans_lt hH
    simp only [slot,seams,early,Sum.elim_inl,rat,mod_eq hs (Nat.cast_lt.mp he),seam_eq]

lemma rounding (hH : 0 < H) (hj : |(N:ℝ)*((z:ℝ)/H)-j| ≤ 0.2483) :
    Runs.label N H z = j := by
  have hp : (0:ℝ) < H := Nat.cast_pos.mpr hH
  rw [← mul_div_assoc,abs_le] at hj
  have h₀ := (le_div_iff₀ hp).mp (show (j:ℝ)-0.2483 ≤ (N:ℝ)*z/H by linarith)
  have h₁ := (div_lt_iff₀ hp).mp (show (N:ℝ)*z/H < j+0.5 by linarith)
  unfold Runs.label
  apply Nat.div_eq_of_lt_le
  · exact_mod_cast (show (j:ℝ)*(2*H) ≤ 2*N*z+H by linarith)
  · exact_mod_cast (show 2*(N:ℝ)*z+H < (j+1)*(2*H) by linarith)

end Kashihara.Decimal
#print axioms Kashihara.Decimal.slot_seams
#print axioms Kashihara.Decimal.rounding
