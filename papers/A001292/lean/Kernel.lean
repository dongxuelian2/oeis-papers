import Entropy

/-!
# A uniform upper bound for the archimedean form

This estimate allows any ordered disjoint family of at most ten
million reciprocal intervals in [0,H]. The orders may be anywhere
between zero and two. It leaves the sign of each cross term free.
-/
noncomputable section
namespace Kashihara.Kernel
open Finset Real

structure Bands (H : ℝ) where
  I : Finset ℕ
  L : ℕ → ℝ
  U : ℕ → ℝ
  A : ℕ → ℝ
  sign : ℕ → ℕ → ℝ
  size : I.card ≤ 10000000
  start : ∀ i ∈ I, 0 ≤ L i
  stop : ∀ i ∈ I, U i ≤ H
  length : ∀ i ∈ I, L i < U i
  ordered : ∀ i ∈ I, ∀ j ∈ I, i < j → U i ≤ L j
  orders : ∀ i ∈ I, 0 ≤ A i ∧ A i ≤ 2
  signs : ∀ i ∈ I, ∀ j ∈ I, i < j → sign i j ≤ 1

namespace Bands
variable {H : ℝ} (b : Bands H)

def len (i : ℕ) := b.U i - b.L i

def row (i : ℕ) := b.I.filter (fun j => i < j)

def diagonal (i : ℕ) := b.A i ^ 2 * (mix (b.len i) (b.L i) - Γ * b.len i)

def diff (i : ℕ) := ∑ j ∈ b.row i, b.sign i j * b.A i * b.A j *
  (mix (b.len i) (b.U j - b.U i) - mix (b.len i) (b.L j - b.U i))

def plus (i : ℕ) := ∑ j ∈ b.I, b.A i * b.A j *
  (mix (b.len i) (b.U j + b.L i) - mix (b.len i) (b.L j + b.L i))

def C := (∑ i ∈ b.I, (b.diagonal i + b.diff i))/2

def D := (∑ i ∈ b.I, b.plus i)/4

lemma len_pos {i : ℕ} (hi : i ∈ b.I) : 0 < b.len i := sub_pos.mpr (b.length i hi)

lemma total (h : 0 ≤ H) : ∑ i ∈ b.I, b.len i ≤ H :=
  gaps b.I b.L b.U b.len H id (fun _ _ _ _ h => h) rfl b.start
    (fun i hi => (b.length i hi).le) b.ordered (fun _ _ => le_rfl) h b.stop

lemma sum_major (h : 0 ≤ H) : ∑ i ∈ b.I, major H (b.len i) ≤ 26*H := by
  simp only [major,sum_add_distrib,← mul_sum,sum_const,nsmul_eq_mul]
  have t : (b.I.card:ℝ) ≤ 10000000 := by exact_mod_cast b.size
  linarith [b.total h,mul_le_mul_of_nonneg_right t h]

lemma order_two {i j : ℕ} (hi : i ∈ b.I) (hj : j ∈ b.I) :
    0 ≤ b.A i * b.A j ∧ b.A i * b.A j ≤ 4 := by
  have u := b.orders i hi
  have v := b.orders j hj
  exact ⟨mul_nonneg u.1 v.1,(mul_le_mul u.2 v.2 v.1 (by norm_num)).trans (by norm_num)⟩

lemma diag_le (i : ℕ) (hi : i ∈ b.I) : b.diagonal i ≤ 4*major H (b.len i) := by
  have h := b.len_pos hi
  have t := b.start i hi
  have s := b.stop i hi
  have u := majorize h t (by unfold len at *; linarith : b.len i + b.L i ≤ 2*H)
  have v : 0 ≤ mix (b.len i) (b.L i) := by
    rw [← mix_zero (b.len i)]
    exact mono h.le (Set.mem_Ici.mpr le_rfl) t t
  rw [diagonal,sq]
  have k := b.order_two hi hi
  exact (mul_le_mul_of_nonneg_left (sub_le_self _ (mul_nonneg gamma_nonneg h.le)) k.1).trans
    (mul_le_mul k.2 u v (by norm_num))

lemma increments (i : ℕ) (hi : i ∈ b.I) (s : Finset ℕ) (sub : s ⊆ b.I)
    (t : ℝ) (h₀ : ∀ j ∈ s, 0 ≤ b.L j + t)
    (h₁ : 0 ≤ H+t) (h₂ : b.len i + (H+t) ≤ 2*H)
    (w : ℕ → ℝ) (hw : ∀ j ∈ s, w j ≤ 4) :
    ∑ j ∈ s, w j * (mix (b.len i) (b.U j+t) - mix (b.len i) (b.L j+t)) ≤
    4*major H (b.len i) := by
  have h := b.len_pos hi
  let f := fun j => mix (b.len i) (b.U j+t) - mix (b.len i) (b.L j+t)
  have inc (j) (hj : j ∈ s) : b.L j+t ≤ b.U j+t :=
    add_le_add_left (b.length j (sub hj)).le t
  have hle := gaps s (fun j => b.L j+t) (fun j => b.U j+t) f (H+t) (mix (b.len i))
    (mono h.le) (mix_zero _) h₀ inc
    (fun j hj k hk h => add_le_add_left (b.ordered j (sub hj) k (sub hk) h) t)
    (fun _ _ => le_rfl) h₁ (fun j hj => add_le_add_left (b.stop j (sub hj)) t)
  apply le_trans _ (mul_le_mul_of_nonneg_left (hle.trans (majorize h h₁ h₂))
    (by norm_num : (0:ℝ) ≤ 4))
  rw [mul_sum]
  exact sum_le_sum fun j hj => mul_le_mul_of_nonneg_right (hw j hj)
    (sub_nonneg.mpr (mono h.le (h₀ j hj) ((h₀ j hj).trans (inc j hj)) (inc j hj)))

lemma diff_le (i : ℕ) (hi : i ∈ b.I) : b.diff i ≤ 4 * major H (b.len i) := by
  have sub : b.row i ⊆ b.I := filter_subset _ _
  have h₀ (j : ℕ) (hj : j ∈ b.row i) : 0 ≤ b.L j + -b.U i := by
    rw [← sub_eq_add_neg]
    exact sub_nonneg.mpr (b.ordered i hi j (sub hj) (mem_filter.mp hj).2)
  have h₁ : 0 ≤ H + -b.U i := by linarith [b.stop i hi]
  have h₂ : b.len i + (H + -b.U i) ≤ 2*H := by
    unfold len
    linarith [b.start i hi,b.stop i hi,b.length i hi]
  unfold diff
  simp_rw [show ∀ x : ℝ, x - b.U i = x + -b.U i from fun x => sub_eq_add_neg x _]
  apply b.increments i hi (b.row i) sub (-b.U i) h₀ h₁ h₂
    (fun j => b.sign i j * b.A i * b.A j)
  intro j hj
  rw [mul_assoc]
  have h := b.order_two hi (sub hj)
  exact (mul_le_mul_of_nonneg_right (b.signs i hi j (sub hj) (mem_filter.mp hj).2)
    h.1).trans (by simpa using h.2)

lemma plus_le (i : ℕ) (hi : i ∈ b.I) : b.plus i ≤ 4 * major H (b.len i) := by
  exact b.increments i hi b.I (by exact Subset.rfl) (b.L i)
    (fun j hj => add_nonneg (b.start j hj) (b.start i hi))
    (by linarith [b.start i hi,b.stop i hi,b.length i hi])
    (by unfold len; linarith [b.stop i hi])
    (fun j => b.A i * b.A j) (fun j hj => (b.order_two hi hj).2)

theorem arch (h : 0 ≤ H) : (b.C + b.D)/2 ≤ 65*H := by
  have u := sum_le_sum (s:=b.I) (fun i hi => b.diag_le i hi)
  have v := sum_le_sum (s:=b.I) (fun i hi => b.diff_le i hi)
  have w := sum_le_sum (s:=b.I) (fun i hi => b.plus_le i hi)
  rw [C,D,sum_add_distrib]
  rw [← mul_sum] at u v w
  linarith [b.sum_major h]

end Bands
end Kashihara.Kernel
#print axioms Kashihara.Kernel.Bands.arch
