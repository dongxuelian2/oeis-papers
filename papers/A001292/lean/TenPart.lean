import Blocks

/-!
# A uniform bound for the 2- and 5-parts of actual rotations

The rational inequalities used for gap lengths are 2^4 ≥ 10 and
5^3 ≥ 10^2. For last blocks from 19 on, at most the preceding
width is needed. Only last blocks 2 and 6 require looking beyond
the return to 1. All assertions in this file are independent of
the spectral input.
-/
namespace Kashihara.Word
open Real Places
variable {u n w R q ℓ U z m k d : ℕ}

lemma previous_width (hw : 3 ≤ w) : 90 ≤ (10:ℕ)^(w-1) - 10^(w-2) := by
  have h : (10:ℕ)^1 ≤ 10^(w-2) := Nat.pow_le_pow_right (by decide) (by omega)
  rw [show w-1=w-2+1 by omega,pow_succ]
  omega

/-- U is a sufficient number of digits to read the last run alone.
For a shorter run, read the boundary before the previous width. -/
theorem adjacent (h : Occurs R u n q)
    (hw : 2 ≤ w) (hl : 10^(w-1) ≤ u+n) (ht : u+n ≤ 10^w) (hu : u ≤ 10^(w-1))
    (hR : R ≠ 0) (hp : ℓ.Prime) (hd : ℓ ∣ 10)
    (hgap : 10^(q+2*w+1) ≤ ℓ^U) (hU : U ≤ 4*(q+2*w+1))
    (short : q + w*(u+n-10^(w-1)) < U →
      3 ≤ w ∧ u ≤ 10^(w-2) ∧ 40*w+16*q+12 ≤ 90*(w-1)) :
    nu R ℓ ≤ ((U:ℝ)+2*w-1)*log 10 := by
  let a := 10^(w-2)
  let b := 10^(w-1)
  let r := u+n-b
  have hb : b+r = u+n := Nat.add_sub_of_le hl
  have ht' : b+r ≤ 10^w := hb.trans_le ht
  have hw' : 0 < w := by omega
  have hlog : 0 ≤ log 10 := log_nonneg (by norm_num)
  rcases le_or_gt U (q+w*r) with hx|hx
  · have h' : Occurs R b r q := h.last hu hl
    have he := valuation h' hw' le_rfl ht' hR hp hd
      (hgap.trans (Nat.pow_le_pow_right hp.pos hx))
    refine he.trans (mul_le_mul_of_nonneg_right ?_ hlog)
    have h₂ : ℓ ≤ 10 := Nat.le_of_dvd (by decide) hd
    have hy : 10^(q+2*w+1) ≤ (10:ℕ)^U := hgap.trans (Nat.pow_le_pow_left h₂ _)
    have hy' : q+2*w+1 ≤ U := (Nat.pow_le_pow_iff_right (by decide : 1 < 10)).mp hy
    have hy'' : (q:ℝ)+2*w+1 ≤ U := by exact_mod_cast hy'
    have hw'' : (2:ℝ) ≤ w := by exact_mod_cast hw
    linarith
  obtain ⟨h₃,hu',hc⟩ := short hx
  have hab : 90 ≤ b-a := previous_width h₃
  have h' : Occurs R a (b-a+r) q := by
    have he := h.last hu' (show a ≤ u+n by omega)
    rwa [show b-a+r=u+n-a by omega]
  have h'' := h'.split.1
  have hsize : countDigits b r = w*r := (fixed_width hw' le_rfl ht').2
  rw [show a+(b-a)=b by omega,hsize] at h''
  have hw₀ : 0 < w-1 := by omega
  have ha : 10^(w-1-1) ≤ a := by rw [show w-1-1=w-2 by omega]
  have ht₀ : a+(b-a) ≤ 10^(w-1) := by change a+(b-a) ≤ b;omega
  have hprec : 4*(q+w*r+2*(w-1)+1) ≤ q+w*r+(w-1)*(b-a) := by
    have hz := Nat.mul_le_mul_left (w-1) hab
    rw [Nat.mul_comm _ 90] at hz
    omega
  have hv := valuation h'' hw₀ ha ht₀ hR hp hd (gap_four hp hprec)
  apply hv.trans
  refine mul_le_mul_of_nonneg_right ?_ hlog
  have hi : ((q+w*r:ℕ):ℝ)+2*((w-1:ℕ):ℝ)+2 ≤ (U:ℝ)+2*w := by
    exact_mod_cast (show q+w*r+2*(w-1)+2 ≤ U+2*w by omega)
  linarith

lemma width_range (hz : 0 < z) : 10^(width z-1) ≤ z ∧ z < 10^(width z) := by
  rw [width,Nat.add_sub_cancel]
  exact ⟨Nat.pow_log_le_self _ hz.ne',Nat.lt_pow_succ_log_self (by decide) _⟩

theorem regular (h : Occurs R 1 z 0) (hz : 19 ≤ z) (hzd : z < 10^d) (hR : R ≠ 0) :
    smallPart R d := by
  let w := width z
  obtain ⟨hl,hu⟩ := width_range (show 0 < z by omega)
  change 10^(w-1) ≤ z at hl
  change z < 10^w at hu
  have hw : 2 ≤ w := by
    by_contra! he
    have ht := Nat.pow_le_pow_right (by decide : 0 < 10) (show w ≤ 1 by omega)
    omega
  have hwd : w ≤ d := by
    unfold w width
    exact (Nat.log_lt_iff_lt_pow (by decide : 1 < 10) (by omega : z ≠ 0)).mpr hzd
  have h₀ (U) (hU : U ≤ 4*(2*w+1)) :
      0+w*(1+z-10^(w-1)) < U →
      3 ≤ w ∧ 1 ≤ 10^(w-2) ∧ 40*w+16*0+12 ≤ 90*(w-1) := by
    intro he
    have ht : 3 ≤ w := by
      by_contra! hx
      rw [show w=2 by omega] at he hU
      omega
    exact ⟨ht,Nat.one_le_pow _ _ (by decide),by omega⟩
  have h₂ := adjacent h hw (by omega) (by omega) (Nat.one_le_pow _ _ (by decide))
    hR (by decide : Nat.Prime 2) (by decide) (gap_four (by decide) (le_refl _))
    le_rfl (h₀ _ (by omega))
  have h₅ := adjacent h hw (by omega) (by omega) (Nat.one_le_pow _ _ (by decide))
    hR (by decide : Nat.Prime 5) (by decide)
    (gap_five (by omega : 3*(0+2*w+1) ≤ 2*(3*w+2))) (by omega) (h₀ _ (by omega))
  push_cast at h₂ h₅
  have hd : (w:ℝ) ≤ d := Nat.cast_le.mpr hwd
  have ht := log_nonneg (by norm_num : (1:ℝ) ≤ 10)
  unfold smallPart
  linarith [mul_le_mul_of_nonneg_right hd ht]


def early (z : ℕ) :=
  if z ≤ 9 then Runs.chunk 1 1 z else 10^(2*(z-9))*Runs.chunk 1 1 9 + Runs.chunk 2 10 (z-9)

lemma early_eq (hz : z ≤ 18) : block 1 z = early z ∧ z ≤ countDigits 1 z := by
  by_cases h : z ≤ 9
  · obtain ⟨ha,hb⟩ := fixed_width (u:=1) (n:=z) (w:=1) (by decide) (by decide) (by omega)
    simp [early,h,ha,hb]
  have h₁ := fixed_width (u:=1) (n:=9) (w:=1) (by decide) (by decide) (by decide)
  have h₂ := fixed_width (u:=10) (n:=z-9) (w:=2) (by decide) (by decide) (by omega)
  have h₃ := join 1 9 (z-9)
  have h₄ := join_size 1 9 (z-9)
  rw [show 9+(z-9)=z by omega,show 1+9=10 by decide,h₂.2,h₁.1,h₂.1] at h₃
  rw [show 9+(z-9)=z by omega,show 1+9=10 by decide,h₂.2,h₁.2] at h₄
  exact ⟨by rw [early,if_neg h,h₃], by omega⟩

/-- The complete exceptional table uses at most 18 terminal integers. -/
theorem early_table : ∀ i : Fin 19, i.val = 0 ∨ i.val = 2 ∨ i.val = 6 ∨
    (¬ (2:ℕ)^i.val ∣ early i.val) ∧ (¬ (5:ℕ)^i.val ∣ early i.val) := by
  decide +kernel

lemma tail_dvd (h : Occurs R 1 z 0) {M : ℕ} (hM : M ∣ R) (hd : M ∣ 10^countDigits 1 z) :
    M ∣ block 1 z := by
  obtain ⟨S,A,hS,he⟩ := h
  rw [pow_zero] at hS
  rw [he,pow_zero,one_mul,show S=0 by omega,add_zero] at hM
  exact (Nat.dvd_add_right (dvd_mul_of_dvd_left hd _)).mp hM

lemma small_value (h : Occurs R 1 z 0) (hz : z ≤ 18) (hR : R ≠ 0)
    (hp : ℓ.Prime) (hd : ℓ ∣ 10) (he : ¬ℓ^z ∣ early z) : nu R ℓ ≤ (18:ℝ)*log 10 := by
  obtain ⟨hb,hz'⟩ := early_eq hz
  have ht : ¬ℓ^z ∣ R := by
    intro hx
    rw [← hb] at he
    exact he (tail_dvd h hx ((pow_dvd_pow_of_dvd hd _).trans (Nat.pow_dvd_pow _ hz')))
  have hn : (R.factorization ℓ:ℝ) ≤ 18 := by
    rw [hp.pow_dvd_iff_le_factorization hR] at ht
    exact_mod_cast (show R.factorization ℓ ≤ 18 by omega)
  exact mul_le_mul hn (log_le_log (Nat.cast_pos.mpr hp.pos)
    (by exact_mod_cast Nat.le_of_dvd (by decide : 0 < 10) hd))
    (log_natCast_nonneg _) (by norm_num)


lemma exceptional (hd : 5 ≤ d) (hm : 10^(d-1) ≤ m) (hm' : m < 10^d)
    (hk : k < m) (he : k = 2 ∨ k = 6) (hR : rotation m k ≠ 0) : smallPart (rotation m k) d := by
  have hw : 2 ≤ d := by omega
  have h₀ : k+1+(m-k)=m+1 := by omega
  have h₁ : 10^1 ≤ (10:ℕ)^(d-2) := Nat.pow_le_pow_right (by decide) (by omega)
  have h₂ : 10^1 ≤ (10:ℕ)^(d-1) := Nat.pow_le_pow_right (by decide) (by omega)
  have hsize := (fixed_width (u:=1) (n:=k) (w:=1) (by decide) (by decide) (by omega)).2
  rw [one_mul] at hsize
  have hshort : countDigits 1 k ≤ 6 := by omega
  have hx := adjacent (initial m k) hw (by omega) (by omega) (by omega) hR
    (by decide : Nat.Prime 2) (by decide) (gap_four (by decide) (le_refl _)) le_rfl
    (fun _ => ⟨by omega,by omega,by omega⟩)
  have hfive : ¬5 ∣ rotation m k := by
    intro he'
    have h₅ := tail_dvd (final m k) he'
      ((by decide : 5 ∣ 10).trans (dvd_pow_self _ (by omega)))
    rw [(early_eq (by omega : k ≤ 18)).1] at h₅
    rcases he with rfl|rfl <;> revert h₅ <;> decide
  have hz : nu (rotation m k) 5 = 0 := by simp [nu,Nat.factorization_eq_zero_of_not_dvd hfive]
  have hk' : (countDigits 1 k:ℝ) ≤ 6 := by exact_mod_cast hshort
  have hd' : (5:ℝ) ≤ d := by exact_mod_cast hd
  unfold smallPart
  rw [hz,add_zero]
  push_cast at hx
  exact hx.trans (mul_le_mul_of_nonneg_right (by linarith) (log_nonneg (by norm_num)))

theorem ten_part (hd : 5 ≤ d) (hm : 10^(d-1) ≤ m) (hm' : m < 10^d) (hk : k < m) :
    smallPart (rotation m k) d := by
  have hR : rotation m k ≠ 0 :=
    (lt_of_lt_of_le (by positivity) (length hm' hk).1).ne'
  by_cases hz : k = 0
  · subst k
    have ht : (10:ℕ)^2 ≤ 10^(d-1) := Nat.pow_le_pow_right (by decide) (by omega)
    exact regular (uncut m) (by omega) hm' hR
  rcases le_or_gt 19 k with h|h
  · exact regular (final m k) h (hk.trans hm') hR
  have ht : k = 0 ∨ k = 2 ∨ k = 6 ∨
      (¬(2:ℕ)^k ∣ early k) ∧ (¬(5:ℕ)^k ∣ early k) := early_table ⟨k,h⟩
  rcases ht with h₀|h₂|h₆|⟨ha,hb⟩
  · contradiction
  · exact exceptional hd hm hm' hk (Or.inl h₂) hR
  · exact exceptional hd hm hm' hk (Or.inr h₆) hR
  · have hv := small_value (final m k) (by omega) hR (by decide : Nat.Prime 2) (by decide) ha
    have hw := small_value (final m k) (by omega) hR (by decide : Nat.Prime 5) (by decide) hb
    have hd' : (5:ℝ) ≤ d := by exact_mod_cast hd
    unfold smallPart
    refine (add_le_add hv hw).trans ?_
    rw [← add_mul]
    exact mul_le_mul_of_nonneg_right (by linarith) (log_nonneg (by norm_num))

end Kashihara.Word
#print axioms Kashihara.Word.early_table
#print axioms Kashihara.Word.ten_part
