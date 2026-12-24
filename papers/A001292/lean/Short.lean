import Slab
import Ratios
import Seams

noncomputable section
namespace Kashihara.Short
open Kashihara.Lattice Kashihara.Polygon
open Widths (Z cost)
open Real (log)
open scoped Matrix

/-!
# Short cuts at every width ≥ 39

The first three positions wrap around. For the remaining ones, the
true residuals are between the endpoints of the vertical segments.
-/

def labels (d : ℕ) (H x : ℝ) (n i j k : ℕ) : Index d → ℕ :=
  Sum.elim (fun u => if u.val = 0 then n-i else if u.val = 1 then n-j else
    if u.val = 2 then n-k else if x < rat d H u.val then n else 0) ![0,n]

variable {d n i j k : ℕ} {H x : ℝ}

lemma lab_le (z : Index d) : labels d H x n i j k z ≤ n := by
  cases z with
  | inl z => simp only [labels,Sum.elim_inl]; split_ifs <;> omega
  | inr z => fin_cases z <;> simp [labels]

lemma fit (hd : 39 ≤ d) (hH : Z (d-1) < H)
    (hx : 0 ≤ x) (he : x < rat d H 3)
    (h : 0 < n ∧ n ≤ 180 ∧ i ≤ n ∧ j ≤ i ∧ k ≤ j) :
    let X := coord (labels d H x n i j k)
    let Y := fun z => (n:ℝ)*seams d H x z - X z
    let q := rat d H 0
    Inside X Y (n-i) (n-j) (n-k) n (n*x) (n*q/1000)
      (n*x+i-n*q) (n*x+j-n*(q*(1-theta d)/10)) (n*x+k-n*(q*(1-2*theta d)/100)) := by
  have hh := (Z_nn _).trans_lt hH
  have hq := first_tail hd hH
  have h₀ := mul_nonneg (Nat.cast_nonneg (α:=ℝ) n) hx
  have h₁ := mul_le_mul_of_nonneg_left (he.le.trans hq) (Nat.cast_nonneg (α:=ℝ) n)
  have hi : i ≤ n := by omega
  have hj : j ≤ n := by omega
  have hk : k ≤ n := by omega
  intro X Y q z
  cases z with
  | inr z =>
    fin_cases z
    · left
      simp [X,Y,coord,seams,labels,h₀]
    · right; right; right; right
      simp [X,Y,coord,seams,labels,q]
      linarith
  | inl z =>
    by_cases hz : z.val ≤ 2
    · have hw := he.trans_le (rat_anti d hh (by omega : z.val ≤ 3))
      simp only [X,Y,q,coord,seams,early,wrap,labels,Sum.elim_inl,if_pos hw]
      rcases (by omega : z.val = 0 ∨ z.val = 1 ∨ z.val = 2) with h'|h'|h'
      · right; left
        norm_num [h',Nat.cast_sub hi,abs_le]
        constructor <;> linarith
      · right; right; left
        have e := abs_le.mp (error hd hH (i:=1) (by omega) h.2.1)
        norm_num at e
        norm_num [h',Nat.cast_sub hj,abs_le]
        constructor <;> linarith
      · right; right; right; left
        have e := abs_le.mp (error hd hH (i:=2) (by omega) h.2.1)
        norm_num at e
        norm_num [h',Nat.cast_sub hk,abs_le]
        constructor <;> linarith
    · have hm := (rat_anti d hh (by omega : 3 ≤ z.val)).trans hq
      have hn := rat_nonneg d hh z.val
      have hn' := Nat.cast_nonneg (α:=ℝ) n
      have hhead : z.val ≠ 0 ∧ z.val ≠ 1 ∧ z.val ≠ 2 := by omega
      simp only [X,Y,q,coord,seams,early,wrap,labels,Sum.elim_inl,if_neg hhead.1,
        if_neg hhead.2.1,if_neg hhead.2.2]
      by_cases hw : x < rat d H z.val
      · right; right; right; right
        simp only [if_pos hw,true_and]
        constructor <;> linarith [mul_le_mul_of_nonneg_left hm hn',
          mul_le_mul_of_nonneg_left hw.le hn']
      · left
        simp only [if_neg hw,Nat.cast_zero,sub_zero,true_and]
        exact ⟨mul_nonneg hn' (sub_nonneg.mpr (le_of_not_gt hw)),
          mul_le_mul_of_nonneg_left (sub_le_self _ hn) hn'⟩

theorem short_seams {L V : ℝ} (hd : 39 ≤ d)
    (hH : Z (d-1) < H) (hH' : H ≤ (d:ℝ)*10^d)
    (hx : 0 ≤ x) (he : x < rat d H 3)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000) :
    ∃ N : ℕ, ∃ label : Index d → ℕ,
      0 < N ∧ label (.inr 0) = 0 ∧ label (.inr 1) = N ∧ (∀ i, label i ≤ N) ∧
      (let err := fun i => (N:ℝ)*seams d H x i - coord label i
       Valid (coord label) err (.inr 0) (.inr 1) (N*0.2483)) ∧
      100*d ≤ H/N ∧ 16*840 + 100 ≤ H/N*log 10 ∧
      ¬ 0.2488*(H/N*log 10) ≤ 0.2483*(H/N*log 10) + cost d N L V := by
  obtain ⟨ht,ht'⟩ := theta_range hd
  obtain ⟨n,i,j,k,h,hm⟩ := models (rat_pos hH (by omega : 0+1 < d)) (rat_lt hH 0).le
    ht ht' hx (he.le.trans (first_tail hd hH))
  have hi : (i:ℝ) ≤ n := Nat.cast_le.mpr h.2.2.1
  have hj : (j:ℝ) ≤ i := Nat.cast_le.mpr h.2.2.2.1
  have hk : (k:ℝ) ≤ j := Nat.cast_le.mpr h.2.2.2.2
  refine ⟨n,labels d H x n i j k,h.1,rfl,rfl,lab_le,?_,
    cost36 hd hH' hl hl' hv h.1 (short_scale hd hH h.1 h.2.1)⟩
  exact slab (sub_nonneg.mpr hi) (sub_le_sub_left hj _) (sub_le_sub_left hk _)
    (sub_le_self _ (Nat.cast_nonneg _)) (by simp [coord,labels]) (by simp [coord,labels])
    (fit hd hH hx he h) hm

end Kashihara.Short
#print axioms Kashihara.Short.short_seams
