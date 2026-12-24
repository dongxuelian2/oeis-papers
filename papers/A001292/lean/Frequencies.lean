import Budget

/-!
# Explicit reciprocal intervals for the large-width proof

The original intervals are listed in descending frequency order. Only
the final interval at k=1 splits, into three pieces of orders 1,2,1.
For distinct pieces we always take the upper sign in the interaction.
-/
noncomputable section
namespace Kashihara.Tests
open Finset Real Kernel

private def slots (m k : ℕ) := if k = 1 then m+3 else m+1

private def mid (m i : ℕ) := 2*((m-i:ℕ):ℝ)+1

/-- Two denominators, larger first. -/
def interval (b : ℝ) (m k i : ℕ) : ℝ × ℝ :=
  if i < m then (mid m i + b,mid m i - b)
  else if k = 1 then
    if i = m then (1+b,1+1/250)
    else if i = m+1 then (1+1/250,1-1/250)
    else (1-1/250,1-b)
  else (1+b,1-b)

variable {b : ℝ} {m k i j : ℕ}

private lemma head_pos (h : 0 < b) (h₁ : k = 1 → 1/250 < b)
    (hi : m ≤ i) :
    1-b ≤ (interval b m k i).2 ∧ (interval b m k i).2 < (interval b m k i).1 ∧
    (interval b m k i).1 ≤ 1+b := by
  unfold interval
  rw [if_neg (not_lt.mpr hi)]
  by_cases hk : k = 1
  · specialize h₁ hk
    rw [if_pos hk]
    split_ifs <;> constructor <;> first | linarith | (constructor <;> linarith)
  · rw [if_neg hk]
    constructor <;> first | linarith | (constructor <;> linarith)

private lemma good (h : 0 < b) (h₁ : k = 1 → 1/250 < b) (i : ℕ) :
    1-b ≤ (interval b m k i).2 ∧ (interval b m k i).2 < (interval b m k i).1 := by
  rcases lt_or_ge i m with hi|hi
  · have t : 0 ≤ ((m-i:ℕ):ℝ) := by positivity
    simp only [interval,hi,if_true,mid]
    constructor <;> linarith
  · have t := head_pos h h₁ hi
    exact ⟨t.1,t.2.1⟩

private lemma ordered (h : 0 < b) (h' : b < 1) (h₁ : k = 1 → 1/250 < b)
    (hij : i < j) (hj : j < slots m k) :
    (interval b m k j).1 ≤ (interval b m k i).2 := by
  rcases lt_or_ge i m with hi|hi
  · rcases lt_or_ge j m with hu|hu
    · have e : (↑(m-j:ℕ):ℝ)+1 ≤ ↑(m-i:ℕ) := by
        exact_mod_cast (show m-j+1 ≤ m-i by omega)
      simp only [interval,hi,hu,if_true,mid]
      linarith
    · have e : (1:ℝ) ≤ ↑(m-i:ℕ) := by exact_mod_cast (show 1 ≤ m-i by omega)
      apply (head_pos h h₁ hu).2.2.trans
      simp only [interval,hi,if_true,mid]
      linarith
  · have hk : k = 1 := by unfold slots at hj; split_ifs at hj <;> omega
    rw [slots,if_pos hk] at hj
    simp only [interval,if_neg (not_lt.mpr hi),if_neg (not_lt.mpr (hi.trans hij.le)),hk,
      if_true]
    split_ifs <;> first | omega | norm_num

def partition (k : ℕ) (hk : k ∈ units) : Bands (H k) := by
  let m := 4999999
  let b : ℝ := 1-2*(k:ℝ)/840
  have h : 0 < b ∧ b < 1 := row_valid k 0 hk
  have h₁ : k = 1 → 1/250 < b := by
    intro ht
    unfold b
    rw [ht]
    norm_num
  have h₂ : H k = 1/(1-b) := by
    rw [H,show 1-b = (k:ℝ)/420 by unfold b; ring,div_div_eq_mul_div,one_mul]
  have ht (i : ℕ) := good (m:=m) h.1 h₁ i
  have hp (i : ℕ) : 0 < (interval b m k i).2 :=
    (sub_pos.mpr h.2).trans_le (ht i).1
  refine ⟨range (slots m k),fun i => 1/(interval b m k i).1,
    fun i => 1/(interval b m k i).2,fun i => if i = m+1 then 2 else 1,
    fun _ _ => 1,?_,?_,?_,?_,?_,?_,fun _ _ _ _ _ => le_rfl⟩
  · rw [card_range,slots]
    split <;> decide
  · intro i _
    exact (one_div_pos.mpr ((hp i).trans (ht i).2)).le
  · intro i _
    rw [h₂]
    exact one_div_le_one_div_of_le (sub_pos.mpr h.2) (ht i).1
  · intro i _
    exact one_div_lt_one_div_of_lt (hp i) (ht i).2
  · intro i _ j hj hij
    exact one_div_le_one_div_of_le ((hp j).trans (ht j).2)
      (ordered h.1 h.2 h₁ hij (mem_range.mp hj))
  · intro i _
    split <;> norm_num

def empty (H : ℝ) : Bands H where
  I := ∅
  L _ := 0
  U _ := 0
  A _ := 0
  sign _ _ := 1
  size := by simp
  start := by simp
  stop := by simp
  length := by simp
  ordered := by simp
  orders := by simp
  signs := by simp

def chosen : Partitions := fun k => if hk : k ∈ units then partition k hk else empty (H k)

@[irreducible] def C := charge chosen

theorem parameter_bounds : 0.2488 ≤ S/X ∧ cost C/X ≤ 30000000 := by
  rw [C]
  exact ⟨slope,budget chosen⟩

end Kashihara.Tests
#print axioms Kashihara.Tests.partition
#print axioms Kashihara.Tests.parameter_bounds
