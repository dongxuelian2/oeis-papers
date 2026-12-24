import Changes

/-!
# From the list of integers to the d+2 slots

Positions are measured from the right. The return to 1 gets the
slot of the seam of width zero. If k is itself at a width change,
the corresponding internal contribution is zero. The endpoints
retain their separate places even in that case.
-/
namespace Kashihara.Word
open Decimal Runs Finset Kashihara.Lattice
open scoped Matrix

variable {m k i d z : ℕ}

lemma strict : StrictMono (countDigits 1) := by
  apply strictMono_nat_of_lt_succ
  intro i
  rw [countDigits]
  exact Nat.lt_add_of_pos_right (by simp [width])

lemma from_boundary (hz : 1 ≤ z) (hm : z ≤ m+1) :
    countDigits 1 (z-1) + countDigits z (m+1-z) = countDigits 1 m := by
  have h := join_size 1 (z-1) (m+1-z)
  rw [show z-1+(m+1-z)=m by omega,show 1+(z-1)=z by omega] at h
  exact h.symm

def addr (d m k : ℕ) := slot d (digitsThrough d m) (digitsThrough d k)

lemma addr_mod (hm : m < 10^d) (hk : k < m) (i : Fin d) :
    addr d m k (.inl i) =
      (countDigits 1 k + countDigits 1 m - countDigits 1 (changeAt i-1)) % countDigits 1 m := by
  have h : countDigits 1 (changeAt i-1) = seam (d-1-i.val) :=
    digits_eq (show changeAt i - 1 < 10^(d-1-i.val) from
      Nat.sub_lt (by unfold changeAt;positivity) (by decide))
  rw [h, digits_eq hm,digits_eq (hk.trans hm)]
  rfl

lemma addr_head (hm : m < 10^d) (hk : k < m) (i : Fin d)
    (hi : changeAt i ∈ Ioo (k+1) (m+1)) :
    addr d m k (.inl i) = countDigits (changeAt i) (m+1-changeAt i) + countDigits 1 k := by
  obtain ⟨ha,hb⟩ := mem_Ioo.mp hi
  have h := from_boundary (show 1 ≤ changeAt i by omega) hb.le
  have ht := strict (show k < changeAt i - 1 by omega)
  rw [addr_mod hm hk,Nat.mod_eq_of_lt (by omega)]
  omega

lemma addr_tail (hm : m < 10^d) (hk : k < m) (i : Fin d)
    (hi : changeAt i ∈ Ioo 1 (k+1)) :
    addr d m k (.inl i) = countDigits (changeAt i) (k+1-changeAt i) := by
  obtain ⟨ha,hb⟩ := mem_Ioo.mp hi
  have h := from_boundary ha.le hb.le
  have ht := strict hk
  rw [addr_mod hm hk,
    show countDigits 1 k+countDigits 1 m-countDigits 1 (changeAt i-1) =
      countDigits (changeAt i) (k+1-changeAt i)+countDigits 1 m by omega,
    Nat.add_mod_right,Nat.mod_eq_of_lt (by omega)]

def headJump (m k z : ℕ) := if z ∈ Ioo (k+1) (m+1) then jump z else 0
def tailJump (k z : ℕ) := if z ∈ Ioo 1 (k+1) then jump z else 0
def seamJump (m k z : ℕ) := if z = 1 ∧ 0 < k then start 1 - stop m else 0

def internal (m k z : ℕ) := headJump m k z + tailJump k z + seamJump m k z
def ending (m k : ℕ) := if k = 0 then m else k

def weights (d m k : ℕ) : Index d → ℚ :=
  Sum.elim (fun i => internal m k (changeAt i)) ![-stop (ending m k),start (k+1)]

theorem head (hm : m < 10^d) (hk : k < m) (f : ℕ → ℚ) :
    weighted (fun a => f (a+countDigits 1 k)) (items (k+1) (m-k)) =
      start (k+1) * f (digitsThrough d m) - stop m * f (countDigits 1 k) +
      ∑ i : Fin d, headJump m k (changeAt i) * f (addr d m k (.inl i)) := by
  have h₁ : countDigits (k+1) (m-k)+countDigits 1 k = digitsThrough d m := by
    rw [← digits_eq hm]
    have he := join_size 1 k (m-k)
    rw [Nat.add_sub_of_le hk.le,Nat.add_comm 1 k] at he
    omega
  have h := interval (fun a => f (a+countDigits 1 k)) (Nat.succ_lt_succ hk)
  rw [Nat.succ_sub_succ_eq_sub,Nat.succ_sub_one,zero_add,h₁,
    changes (by omega) (show m+1 ≤ 10^d by omega)
      (fun z => f (countDigits z (m+1-z)+countDigits 1 k))] at h
  rw [h]
  congr 1
  apply sum_congr rfl
  intro i _
  by_cases hi : changeAt i ∈ Ioo (k+1) (m+1)
  · rw [headJump,if_pos hi,if_pos hi,addr_head hm hk i hi]
  · rw [headJump,if_neg hi,if_neg hi,zero_mul]

theorem tail (hm : m < 10^d) (hk : k < m) (hk' : 0 < k) (f : ℕ → ℚ) :
    weighted f (items 1 k) =
      start 1 * f (countDigits 1 k) - stop k * f 0 +
      ∑ i : Fin d, tailJump k (changeAt i) * f (addr d m k (.inl i)) := by
  have h := interval f (show 1 < k+1 by omega)
  rw [Nat.add_sub_cancel,
    changes (by omega) (show k+1 ≤ 10^d by omega) (fun z => f (countDigits z (k+1-z)))] at h
  rw [h]
  congr 1
  apply sum_congr rfl
  intro i _
  by_cases hi : changeAt i ∈ Ioo 1 (k+1)
  · rw [tailJump,if_pos hi,if_pos hi,addr_tail hm hk i hi]
  · rw [tailJump,if_neg hi,if_neg hi,zero_mul]


lemma returning (hd : 0 < d) (hm : m < 10^d) (hk : k < m) (hk' : 0 < k) (f : ℕ → ℚ) :
    (∑ i : Fin d, seamJump m k (changeAt i) * f (addr d m k (.inl i))) =
      (start 1 - stop m) * f (countDigits 1 k) := by
  let a : Fin d := ⟨d-1,by omega⟩
  have ha : changeAt a = 1 := by simp [a,changeAt]
  have he : addr d m k (.inl a) = countDigits 1 k := by
    rw [addr_mod hm hk,ha,show 1-1=0 by decide,countDigits,Nat.sub_zero,Nat.add_mod_right,
      Nat.mod_eq_of_lt (strict hk)]
  rw [sum_eq_single_of_mem a (mem_univ _)]
  · rw [seamJump,if_pos ⟨ha,hk'⟩, he]
  · intro i _ hi
    have h : changeAt i ≠ 1 := fun e => hi (changeAt_injective d (e.trans ha.symm))
    simp [seamJump,h]

theorem sparse_formula (hd : 0 < d) (hm : m < 10^d) (hk : k < m) (f : ℕ → ℚ) :
    weighted f (runs m k) = ∑ i : Index d, weights d m k i * f (addr d m k i) := by
  rw [runs,weighted_append,items_digits,head hm hk,Fintype.sum_sum_type,Fin.sum_univ_two]
  have h₀ : addr d m k (.inr 0) = 0 := rfl
  have h₁ : addr d m k (.inr 1) = digitsThrough d m := rfl
  simp only [h₀,h₁,weights,Sum.elim_inr,Sum.elim_inl,Matrix.cons_val_zero,Matrix.cons_val_one,
    internal,add_mul,sum_add_distrib]
  by_cases h : k = 0
  · subst k
    simp [ending,tailJump,seamJump,items,weighted,countDigits]
    ring
  · have hk' : 0 < k := Nat.pos_of_ne_zero h
    rw [tail hm hk hk',returning hd hm hk hk',ending,if_neg h]
    ring

end Kashihara.Word
#print axioms Kashihara.Word.sparse_formula
