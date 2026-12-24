import Transfer

/-!
# Mass of a repeated layer

Integrating the q-th power of the orders from the archimedean
partition amounts to counting the extra layer 2^q-1 times.
In particular the coefficients 1 and 3 in the quadratic mass
match twice the two different corrections 1/2 and 3/2.
-/
noncomputable section
namespace Kashihara.Spectral
open Finset Tests Profile Real

def factor (q : ℕ) (i : Layer) : ℝ := if i = none then 2^q-1 else 1

lemma width_formula {j b : ℝ} (hb : 0 < b) (hj : b < j) :
    width j b = 1/(j-b) - 1/(j+b) := by
  have hp : 0 < j-b := sub_pos.mpr hj
  have hq : 0 < j+b := by linarith
  rw [width,show j^2-b^2=(j-b)*(j+b) by ring]
  field_simp
  ring

def piece (b : ℝ) (q m k i : ℕ) : ℝ :=
  (if i = m+1 then (2:ℝ) else 1)^q *
    (1/(interval b m k i).2-1/(interval b m k i).1)

lemma whole (k l : ℕ) (hk : k ∈ units) :
    length (some (k,l)) = 1/(2*l+1-(1-2*(k:ℝ)/840))-1/(2*l+1+(1-2*(k:ℝ)/840)) := by
  rw [length_value k l hk]
  have hb := row_valid k l hk
  exact width_formula hb.1 (hb.2.trans_le (by simp))

lemma split_piece (q m k : ℕ) (hk : k ∈ units) :
    (∑ i ∈ range (if k = 1 then m+3 else m+1), piece (1-2*(k:ℝ)/840) q m k i) =
      (∑ l ∈ range (m+1), length (some (k,l))) +
        if k = 1 then (2^q-1) * length none else 0 := by
  let b := (1:ℝ)-2*(k:ℝ)/840
  have h₀ : (∑ i ∈ range m, piece b q m k i) =
      ∑ i ∈ range m, length (some (k,m-i)) := by
    apply sum_congr rfl
    intro i hi
    have hl := mem_range.mp hi
    rw [piece,if_neg (by omega : i ≠ m+1),one_pow,one_mul,interval,if_pos hl,whole _ _ hk]
    rfl
  have h₁ : (∑ l ∈ range (m+1), length (some (k,l))) =
      (∑ i ∈ range m, piece b q m k i) + length (some (k,0)) := by
    rw [← sum_range_reflect (fun l => length (some (k,l))),sum_range_succ,h₀]
    simp only [Nat.add_sub_cancel,Nat.sub_self]
  rw [h₁]
  change (∑ i ∈ range (if k = 1 then m+3 else m+1), piece b q m k i) = _
  rw [whole k 0 hk]
  have hn : length none = 1/(1-1/250)-1/(1+1/250) := by
    have h := valid none (by simp [layers])
    rw [length,mass_eval h.1 h.2.1,width_formula h.1 h.2.1]
    rfl
  have en : m ≠ m+1 := by omega
  by_cases e : k = 1
  · rw [if_pos e,if_pos e,sum_range_succ,sum_range_succ,sum_range_succ,hn]
    have e₁ : m+1 ≠ m := by omega
    have e₂ : m+2 ≠ m := by omega
    have e₃ : m+2 ≠ m+1 := by omega
    generalize (∑ i ∈ range m, piece b q m k i) = t
    simp only [piece,b,interval,e₁,e₂,e₃,en,e,if_true,if_false,not_lt.mpr (Nat.le_refl m),
      not_lt.mpr (show m ≤ m+1 by omega),not_lt.mpr (show m ≤ m+2 by omega),
      Nat.cast_zero,Nat.cast_one,mul_zero,zero_add,one_pow,one_mul]
    ring
  · rw [if_neg e,if_neg e,add_zero,sum_range_succ]
    congr 1
    simp [piece,b,interval,e]

lemma split_mass (q k : ℕ) (hk : k ∈ units) :
    (chosen k).R q = (∑ l ∈ range 5000000, length (some (k,l))) +
      if k = 1 then (2^q-1) * length none else 0 := by
  rw [chosen,dif_pos hk]
  exact split_piece q 4999999 k hk

theorem factor_sum (q : ℕ) : R q = ∑ i ∈ layers, factor q i * length i := by
  rw [R,sum_over]
  have h₁ : 1 ∈ units := by simp [units]
  rw [sum_congr rfl (fun k hk => split_mass q k hk),sum_add_distrib,sum_ite_eq',
    if_pos h₁]
  simp only [factor,if_true,reduceCtorEq,if_false,one_mul]
  ring

end Kashihara.Spectral
#print axioms Kashihara.Spectral.factor_sum
