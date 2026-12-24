import Slots
import Offsets

/-!
# Contacts before integration

The equal-shift matrix c is given in local valuation units. Each
row has sum at most the valuation D of the different. For a positive
shift b we use the set of at most e later slots on the same
component, where e is the ramification index.
-/
noncomputable section
namespace Kashihara.Spectral
open Finset Real Joint

structure Contacts (d p : ℕ) (u D : ℝ) where
  e : ℕ
  pos : 0 < e
  c : Slot d → Slot d → ℝ
  same : ∀ i ∈ slots d p u, ∀ j ∈ slots d p u, c i j ≠ 0 → i.1.2 = j.1.2
  symm : ∀ i ∈ slots d p u, ∀ j ∈ slots d p u, c i j = c j i
  nonneg : ∀ i ∈ slots d p u, ∀ j ∈ slots d p u, 0 ≤ c i j
  different : ∀ i ∈ slots d p u, ∑ j ∈ slots d p u, c i j ≤ D
  set : ℕ → Slot d → Finset (Slot d)
  size : ∀ b ∈ offsets p, ∀ i ∈ slots d p u, (set b i).card ≤ e
  shift : ∀ b ∈ offsets p, ∀ i ∈ slots d p u, ∀ j ∈ set b i,
    j.1.2 = i.1.2 + b

namespace Contacts
variable {d p : ℕ} {u D : ℝ} (a : Contacts d p u D)

def align (i j : Slot d) := mult p u i * a.c i j
def disp (b : ℕ) (i j : Slot d) := if j ∈ a.set b i then
  mult p u i * shiftFee p b / a.e else 0

def equalSum := pairs (slots d p u) (orderAt p u) a.align

def laterSum := ∑ b ∈ offsets p, pairs (slots d p u) (orderAt p u) (a.disp b)

theorem equal_bound (hp : p.Prime) (hd : 0 < d) :
    a.equalSum ≤ D * count p 2 u := by
  rw [equalSum,← slots_sum hp hd]
  apply simultaneous _ _ (mult p u) _ _
  · exact fun i hi j hj => mul_nonneg (mult_pos hp u _) (a.nonneg i hi j hj)
  · intro i hi j hj
    rw [align,align,← a.symm i hi j hj]
    by_cases h : a.c i j = 0
    · simp [h]
    · rw [mult,mult,a.same i hi j hj h]
  · intro i hi
    unfold align
    rw [← mul_sum]
    exact mul_le_mul_of_nonneg_left (a.different i hi) (mult_pos hp u _)

lemma shift_bound (hp : p.Prime) (b : ℕ) (hb : b ∈ offsets p)
    (i : Slot d) (hi : i ∈ slots d p u) :
    ∑ j ∈ slots d p u, a.disp b i j ≤ mult p u i * shiftFee p b := by
  have hx : 0 ≤ mult p u i * shiftFee p b :=
    mul_nonneg (mult_pos hp u _) (div_nonneg (log_natCast_nonneg _) (by positivity))
  have h : (slots d p u).filter (fun j => j ∈ a.set b i) ⊆ a.set b i :=
    fun _ hj => (mem_filter.mp hj).2
  have h' : (((slots d p u).filter (fun j => j ∈ a.set b i)).card:ℝ) ≤ a.e := by
    exact_mod_cast (card_le_card h).trans (a.size b hb i hi)
  rw [show (∑ j ∈ slots d p u, a.disp b i j) =
    ∑ _j ∈ (slots d p u).filter (fun j => j ∈ a.set b i),
      mult p u i * shiftFee p b / a.e by rw [sum_filter]; rfl]
  rw [sum_const,nsmul_eq_mul,← mul_div_assoc,div_le_iff₀ (Nat.cast_pos.mpr a.pos)]
  exact (mul_le_mul_of_nonneg_right h' hx).trans_eq (mul_comm _ _)

theorem later_bound (hp : p.Prime) (hd : 0 < d) :
    a.laterSum ≤ count p 1 u * (Weights.component 4200000000 p + Weights.component 421 p) := by
  have he : linear (slots d p u) (orderAt p u) (mult p u) = count p 1 u := by
    rw [← slots_sum hp hd,linear]
    simp only [pow_one]
  rw [laterSum,← both_fees hp,← he]
  apply shifted _ _ _ _ _ _ _ _ _ (freqAt p u) (by norm_num) (location p u)
    (fun i _ => order_pos p u i) _ _ (a.shift_bound hp)
  · intro b hb i hi j hj
    unfold disp
    split
    · exact div_nonneg (mul_nonneg (mult_pos hp u _) (div_nonneg
        (log_natCast_nonneg _) (by positivity))) (by positivity)
    · exact le_rfl
  · intro b hb i hi j hj hg
    have t : j ∈ a.set b i := by
      by_contra h
      rw [disp,if_neg h] at hg
      contradiction
    rw [freqAt,freqAt,a.shift b hb i hi j t,step,step,pow_add]
    ring

end Contacts
end Kashihara.Spectral
#print axioms Kashihara.Spectral.Contacts.equal_bound
#print axioms Kashihara.Spectral.Contacts.later_bound
