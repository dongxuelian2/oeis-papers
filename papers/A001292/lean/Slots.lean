import Densities

/-!
# Counting actual slots above a base frequency

Index slots by the first layer, a shift and one of 2d embeddings.
A double reading changes the order to two at the same index. The slot weights include 1/(2d u²).
-/
noncomputable section
namespace Kashihara.Spectral
open Finset Real Tests
open scoped Classical

def special : Layer := some (1,0)
lemma special_mem : special ∈ layers := by simp [special,layers,units]
lemma extra_subset : window none ⊆ window special := by
  apply Set.Ioc_subset_Ioc <;> norm_num [lo,hi,center,half,special]

def active (i : Layer) (z : ℝ) := i ≠ none ∧ z ∈ window i
def order (i : Layer) (z : ℝ) : ℝ := if i = special ∧ z ∈ window none then 2 else 1

abbrev Slot (d : ℕ) := (Layer × ℕ) × Fin (2*d)
variable {d p : ℕ}

def slots (d p : ℕ) (u : ℝ) : Finset (Slot d) :=
  ((layers ×ˢ range 33) ×ˢ univ).filter (fun a => active a.1.1 (step p a.1.2 * u))

def freqAt (p : ℕ) (u : ℝ) (a : Slot d) := step p a.1.2 * u
def orderAt (p : ℕ) (u : ℝ) (a : Slot d) := order a.1.1 (freqAt p u a)
def mult (p : ℕ) (u : ℝ) (a : Slot d) := density p a.1.2 u / (↑(2*d:ℕ):ℝ)

lemma order_pos (p : ℕ) (u : ℝ) (a : Slot d) :
    0 ≤ orderAt p u a ∧ orderAt p u a ≤ 2 := by
  unfold orderAt order
  split <;> norm_num

lemma location (p : ℕ) (u : ℝ) (a : Slot d) (ha : a ∈ slots d p u) :
    1/420 ≤ freqAt p u a ∧ freqAt p u a ≤ 10000000 ∧
    (1 < orderAt p u a → freqAt p u a ≤ 251/250) := by
  rw [slots,mem_filter,mem_product,mem_product] at ha
  have h := endpoints _ ha.1.1.1
  have hh : freqAt p u a ∈ window a.1.1 := ha.2.2
  refine ⟨h.1.trans hh.1.le,hh.2.trans h.2.2.1,?_⟩
  unfold orderAt order
  split
  · next h' =>
      exact fun _ => h'.2.2.trans ((endpoints none (by simp [layers])).2.2.2 rfl)
  · norm_num

lemma mult_pos (hp : p.Prime) (u : ℝ) (a : Slot d) : 0 ≤ mult p u a :=
  div_nonneg (density_nonneg hp _ _) (Nat.cast_nonneg _)

def valued (p q : ℕ) (u : ℝ) (i : Layer) (s : ℕ) :=
  if active i (step p s*u) then density p s u * (order i (step p s*u))^q else 0

lemma valued_eq (hp : p.Prime) (q : ℕ) (u : ℝ) (i : Layer) (s : ℕ) :
    valued p q u i s =
    (if i = none then 0 else slice p s i (fun _ => 1) u) +
    (if i = special then (2^q-1) * slice p s none (fun _ => 1) u else 0) := by
  rw [valued,active,order,slice_eq hp,slice_eq hp]
  by_cases h₀ : i = none
  · subst i
    simp [special]
  by_cases hh : i = special
  · subst i
    by_cases ht : step p s*u ∈ window none
    · rw [if_neg h₀,if_pos rfl,if_pos ht,if_pos (extra_subset ht),
        if_pos ⟨h₀,extra_subset ht⟩,if_pos ⟨rfl,ht⟩]
      ring
    · simp [ht,h₀]
  · simp [h₀,hh]

lemma valued_sum (hp : p.Prime) (q : ℕ) (u : ℝ) :
    ∑ i ∈ layers, ∑ s ∈ range 33, valued p q u i s = count p q u := by
  have hm (i : Layer) :
      (∑ s ∈ range 33, valued p q u i s) =
      factor q i * pack p i (fun _ => 1) u -
      (if i = none then (2^q-1)*pack p none (fun _ => 1) u else 0) +
      (if i = special then (2^q-1)*pack p none (fun _ => 1) u else 0) := by
    simp_rw [valued_eq hp]
    rw [sum_add_distrib,pack,pack,factor]
    by_cases h : i = none
    · subst i
      simp [special]
    by_cases he : i = special <;> simp [h,he,mul_sum,show special ≠ none by simp [special]]
  rw [sum_congr rfl (fun i _ => hm i),sum_add_distrib,sum_sub_distrib,
    sum_ite_eq',sum_ite_eq',if_pos special_mem,if_pos (by simp [layers] : none ∈ layers),count]
  ring

theorem slots_sum (hp : p.Prime) (hd : 0 < d) (q : ℕ) (u : ℝ) :
    ∑ a ∈ slots d p u, mult p u a * (orderAt p u a)^q = count p q u := by
  rw [← valued_sum hp,slots,sum_filter,sum_product]
  rw [sum_product]
  refine sum_congr rfl fun i _ => sum_congr rfl fun s _ => ?_
  have hn : (↑(2*d:ℕ):ℝ) ≠ 0 := by positivity
  unfold mult orderAt freqAt valued
  simp only [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul]
  split
  · field_simp
  · exact mul_zero _

end Kashihara.Spectral
#print axioms Kashihara.Spectral.slots_sum
