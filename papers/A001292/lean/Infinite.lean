import Decimal
import Cost

/-!
# Covering every long cut at widths d ≥ 39

Z_{d-1} < H, x ∈ [Z_{d-4}/H, 1). The volume estimate and Minkowski's theorem
give the degree N and its integer labels.
-/

noncomputable section
namespace Kashihara.Lattice
open MeasureTheory Kashihara.Polygon
open scoped ENNReal
open Widths (tent two_tents Z)

variable {r d : ℕ} {x H : ℝ}

def early (r d : ℕ) (H x : ℝ) : Fin r → ℝ :=
  fun i => wrap x (rat d H i.val)

def late (r d : ℕ) (H x : ℝ) : Fin (d-r) → ℝ :=
  fun i => x - rat d H (r+i.val)

def positions (r d : ℕ) (H x : ℝ) : Full r (Fin (d-r)) → ℝ :=
  pos (early r d H x) x (rat d H r) (late r d H x)

lemma first_three {a b g : Index r} {W : ℝ} {lam : Index r → ℝ}
    (hba : b ≠ a) (hga : g ≠ a) (hbg : b ≠ g)
    (hW : 0 ≤ W) (hx : ∀ i, 0 ≤ lam i) (h : W ≤ max (lam g) (lam b))
    (ho : ∀ i, i ≠ a → i ≠ b → i ≠ g → 1 ≤ lam i) :
    ENNReal.ofReal (4*0.007*W*0.241^(r+1)) ≤ volume (body {a,b,g} lam 0.248) := by
  rw [show (0.248:ℝ) = 0.241 + 0.007 by norm_num]
  rcases le_max_iff.mp h with hg|hb
  · exact swept_volume (by simp) (by simp) hba hga hbg (by norm_num) (by norm_num)
      hW hx hg ho
  · exact swept_volume (by simp) (by simp) hga hba hbg.symm (by norm_num) (by norm_num)
      hW hx hb (fun i ia ig ib => ho i ia ib ig)

lemma enough_volume (hd : admissible d r) (hH : Z (d-1) < H)
    (he : rat d H 3 ≤ x) (hx : x < 1) :
    ∃ F : Finset (Index r), (∀ i, Sum.inr i ∉ F) ∧
      ENNReal.ofReal (rat d H r * 2^(r+2)) <
        volume (body F (levels (early r d H x) x (rat d H r) (rat d H 3)) 0.248) := by
  have hs := sizes hd
  let a : Index r := .inl ⟨2,by omega⟩
  let b : Index r := .inl ⟨1,by omega⟩
  let g : Index r := .inl ⟨0,by omega⟩
  have ha : b ≠ a := by simp [b,a]
  have hg : g ≠ a := by simp [g,a]
  have hb : b ≠ g := by simp [b,g]
  refine ⟨{a,b,g}, by simp [a,b,g], (decimal_threshold hd hH).trans_le ?_⟩
  have h := (Z_nn _).trans_lt hH
  have hv := rat_nonneg d h 3
  have h₀ := hv.trans he
  have h₁ := rat_anti d h hs.1
  have h₂ := rat_nonneg d h r
  obtain ⟨_,hv₁,h₁₀,h₉⟩ := ratios hd hH
  refine first_three ha hg hb (mul_nonneg (by norm_num) (rat_nonneg d h 0)) ?_ ?_ ?_
  · intro i
    apply roof_nonneg (sub_nonneg.mpr he) (by linarith) hx.le
    all_goals
      cases i with
      | inl j =>
        have hh := wrap_unit h₀ hx (rat_nonneg d h j.val) (rat_lt hH j.val).le
        first | exact hh.1 | exact hh.2
      | inr j => fin_cases j <;> simp [core] <;> linarith
  · change 0.9 * rat d H 0 ≤ max
      (roof (x-rat d H 3) x (wrap x (rat d H 0)))
      (roof (x-rat d H 3) x (wrap x (rat d H 1)))
    rw [wrap_height hv he hx (hv₁.trans h₁₀) (rat_lt hH 0).le,
      wrap_height hv he hx hv₁ (rat_lt hH 1).le]
    exact h₉.trans (two_tents hv he hx (hv₁.trans h₁₀) hv₁)
  · intro i ia ib ig
    apply le_of_eq
    symm
    cases i with
    | inl j =>
      have hj : 3 ≤ j.val := by
        simp only [a,b,g,ne_eq, Sum.inl.injEq, Fin.ext_iff] at ia ib ig
        omega
      have hr := rat_anti d h hj
      simp only [levels,core,early,Sum.elim_inl,wrap,if_neg (not_lt.mpr (hr.trans he))]
      exact plateau (by linarith) (by linarith [rat_nonneg d h j.val])
    | inr j =>
      fin_cases j <;> simp [levels,core] <;> exact plateau (by linarith) (by linarith)

theorem decimal_long (hd : admissible d r) (hH : Z (d-1) < H)
    (he : rat d H 3 ≤ x) (hx : x < 1) :
    ∃ N : ℕ, ∃ label : Full r (Fin (d-r)) → ℕ,
      0 < N ∧ 4 * Z (max 9 (d-36)) ≤ H/N ∧
      label (endpt 0) = 0 ∧ label (endpt 1) = N ∧ (∀ i, label i ≤ N) ∧
      (let err := fun i => (N:ℝ)*positions r d H x i - coord label i
       (∀ i, |err i| ≤ 0.248) ∧
       Valid (coord label) err (endpt 0) (endpt 1) (N*0.2483)) := by
  obtain ⟨F,hF,hvol⟩ := enough_volume hd hH he hx
  obtain ⟨hv,_⟩ := ratios hd hH
  obtain ⟨hr,hr',hm⟩ := sizes hd
  have h := (Z_nn _).trans_lt hH
  have h₀ := (rat_nonneg d h 3).trans he
  have hz (i : Fin (d-r)) : x-rat d H r ≤ late r d H x i ∧ late r d H x i ≤ x :=
    ⟨sub_le_sub_left (rat_anti d h (Nat.le_add_right r i.val)) _,
      sub_le_self _ (rat_nonneg d h _)⟩
  obtain ⟨N,label,hN,hNq,hrest⟩ := long_positions (early r d H x) x (rat d H r)
    (rat d H 3) F (late r d H x) (rat_pos hH (by omega)) (rat_anti d h hr)
    hv he hx.le hF (fun i => wrap_unit h₀ hx (rat_nonneg d h i.val) (rat_lt hH i.val).le)
    hz hvol
  refine ⟨N,label,hN,?_,hrest⟩
  have hn : 0 < (N:ℝ) := Nat.cast_pos.mpr hN
  rw [rat, ← mul_div_assoc, div_le_iff₀ h] at hNq
  apply (le_div_iff₀ hn).mpr
  linarith [mul_le_mul_of_nonneg_left (Z_inc.monotone hm) hn.le]

lemma margin_36 (d : ℕ) :
    30000000 + 30*(d:ℝ)^2 < 0.004 * Z (max 9 (d-36)) := by
  by_cases h : 45 ≤ d
  · rw [max_eq_right (by omega : 9 ≤ d-36)]
    induction d,h using Nat.le_induction with
    | base => norm_num [Z]
    | succ d hd ih =>
      rw [show d+1-36 = d-36+1 by omega]
      push_cast
      linarith [Z_lt (d-36),sq_nonneg ((d:ℝ)-1),sq_nonneg (d:ℝ)]
  · rw [max_eq_left (by omega : d-36 ≤ 9)]
    have hu : (d:ℝ)^2 ≤ 45^2 := by
      have h₀ : (d:ℝ) ≤ 45 := by exact_mod_cast (by omega : d ≤ 45)
      exact pow_le_pow_left₀ (by positivity) h₀ _
    unfold Z
    linarith

open Real (log)
open Widths (cost cost_bound decimal_log)

lemma cost36 {L V : ℝ} {N : ℕ} (hd : 39 ≤ d) (hH' : H ≤ (d:ℝ)*10^d)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000)
    (hN : 0 < N) (hscale : 4*Z (max 9 (d-36)) ≤ H/N) :
    100*d ≤ H/N ∧ 16*840 + 100 ≤ H/N*log 10 ∧
    ¬ 0.2488*(H/N*log 10) ≤ 0.2483*(H/N*log 10) + cost d N L V := by
  have hm := margin_36 d
  have hs : 1 ≤ H/N := by linarith [sq_nonneg (d:ℝ)]
  have hy := mul_le_mul_of_nonneg_left decimal_log.1 (zero_le_one.trans hs)
  have hn : 0 < (N:ℝ) := Nat.cast_pos.mpr hN
  have hNH : (N:ℝ) ≤ H := by simpa using (le_div_iff₀ hn).mp hs
  have hu := cost_bound (show 29 ≤ d by omega) (show 1 ≤ (N:ℝ) by
    exact_mod_cast (show 1 ≤ N by omega)) (hNH.trans hH') hl hl' hv
  exact ⟨by linarith [sq_nonneg ((d:ℝ)-1)],by linarith [sq_nonneg (d:ℝ)],by linarith⟩

/-- All long cuts for d≥39. Only V, L and the initial digit and cut bounds
are supplied. V here denotes the ratio V/X in the text. -/
theorem infinite_long {L V : ℝ} (hd : 39 ≤ d)
    (hH : Z (d-1) < H) (hH' : H ≤ (d:ℝ)*10^d)
    (he : rat d H 3 ≤ x) (hx : x < 1)
    (hl : 0 < L) (hl' : L ≤ 10^(d*(d+1))) (hv : V ≤ 30000000) :
    ∃ r N : ℕ, ∃ label : Full r (Fin (d-r)) → ℕ, admissible d r ∧
      0 < N ∧ label (endpt 0) = 0 ∧ label (endpt 1) = N ∧ (∀ i, label i ≤ N) ∧
      (let err := fun i => (N:ℝ)*positions r d H x i - coord label i
       (∀ i, |err i| ≤ 0.248) ∧
       Valid (coord label) err (endpt 0) (endpt 1) (N*0.2483)) ∧
      100*d ≤ H/N ∧ 16*840 + 100 ≤ H/N*log 10 ∧
      ¬ 0.2488*(H/N*log 10) ≤ 0.2483*(H/N*log 10) + cost d N L V := by
  obtain ⟨r,hr⟩ : ∃ r, admissible d r := by
    by_cases h : d ≤ 44
    · exact ⟨29,Or.inl ⟨rfl,hd,h⟩⟩
    · exact ⟨35,Or.inr ⟨rfl,by omega⟩⟩
  obtain ⟨N,label,hN,hscale,h₀,h₁,hb,herr⟩ := decimal_long hr hH he hx
  refine ⟨r,N,label,hr,hN,h₀,h₁,hb,herr,?_⟩
  exact cost36 hd hH' hl hl' hv hN hscale

end Kashihara.Lattice
#print axioms Kashihara.Lattice.decimal_long
#print axioms Kashihara.Lattice.infinite_long
