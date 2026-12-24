import Range

/-!
# Leading coefficient and all the complex roots

Only the upper bound on a label error is needed. Equal labels are
allowed, including N itself. The contribution from all smaller labels
is bounded before evaluating at one or at a root.
-/
noncomputable section
namespace Kashihara.Dominance
open Finset Real Polynomial Polygon
variable {ι : Type*} [Fintype ι] {d N : ℕ} {L Y : ℝ}
    {j t : ι → ℕ} {c : ι → ℤ}

def poly (j t : ι → ℕ) (c : ι → ℤ) : ℂ[X] :=
  ∑ i, monomial (j i) (term ℂ c t i)

lemma large_gap (hd : 5 ≤ d) (hY : 200*(d:ℝ) ≤ Y) :
    440*((d:ℝ)+2) < exp (Y/10) := by
  have hd' : (5:ℝ) ≤ d := by exact_mod_cast hd
  have h : (30:ℝ) ≤ exp (Y/30) := by linarith [add_one_le_exp (Y/30)]
  have he : 6*(d:ℝ) ≤ exp (Y/30) := by linarith [add_one_le_exp (Y/30)]
  have he' := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) h 2)
    (by positivity : 0 ≤ 6*(d:ℝ))
  have hz := mul_le_mul_of_nonneg_right he (sq_nonneg (exp (Y/30)))
  rw [show Y/10 = (3:ℕ)*(Y/30) by push_cast; ring,exp_nat_mul]
  linarith

omit [Fintype ι] in
lemma lower_term (hL : 0 < L) (hY : 0 ≤ Y)
    (hc : ∀ i, |(c i:ℝ)| ≤ 4*L)
    (ht : ∀ i, (t i:ℝ)*log 10 ≤ ((j i:ℝ)+2/5)*Y)
    (i : ι) (hi : j i < N) (z : ℂ) (hz : exp (-Y/2) ≤ ‖z‖) :
    ‖term ℂ c t i * z^(j i)‖ ≤ 4*L*exp ((N:ℝ)*Y-Y/10) * ‖z‖^N := by
  have hp := (exp_pos _).trans_le hz
  have hu : -Y/2 ≤ log ‖z‖ := (le_log_iff_exp_le hp).mpr hz
  have hj : (j i:ℝ)+1 ≤ N := by exact_mod_cast hi
  have h₁ := mul_le_mul_of_nonneg_left hu (show 0 ≤ (N:ℝ)-j i by linarith)
  have h₂ := mul_le_mul_of_nonneg_right hj hY
  have h₃ : (t i:ℝ)*log 10 + (j i:ℝ)*log ‖z‖ ≤
      (N:ℝ)*Y - Y/10 + (N:ℝ)*log ‖z‖ := by linarith [ht i]
  have hb := Real.exp_le_exp.mpr h₃
  rw [exp_add,exp_add,exp_nat_mul,exp_nat_mul,exp_nat_mul,exp_log hp,
    exp_log (by norm_num : (0:ℝ)<10)] at hb
  have hn : ‖(c i : ℂ)‖ = |(c i : ℝ)| := by norm_cast
  have hd : ‖(10:ℂ)‖ = 10 := by norm_num
  rw [term,norm_mul,norm_mul,norm_pow,norm_pow,hn,hd,mul_assoc,mul_assoc]
  exact mul_le_mul (hc i) hb (by positivity) (by positivity)

theorem remainder (hL : 0 < L) (hd : 5 ≤ d) (hY : 200*(d:ℝ) ≤ Y)
    (hcard : Fintype.card ι ≤ d+2) (hj : ∀ i, j i ≤ N)
    (hc : ∀ i, |(c i:ℝ)| ≤ 4*L)
    (ht : ∀ i, (t i:ℝ)*log 10 ≤ ((j i:ℝ)+2/5)*Y)
    (z : ℂ) (hz : exp (-Y/2) ≤ ‖z‖) :
    ‖eval z (poly j t c) - (poly j t c).coeff N * z^N‖ <
       L * exp ((N:ℝ)*Y)/110 * ‖z‖^N := by
  have hp := (exp_pos _).trans_le hz
  have hr : 0 ≤ Y := le_trans (by positivity) hY
  let a := 4*L*exp ((N:ℝ)*Y-Y/10) * ‖z‖^N
  have ha : 0 < a := by unfold a; positivity
  have he : ‖eval z (poly j t c) - (poly j t c).coeff N * z^N‖ ≤ ∑ _i : ι, a := by
    rw [poly,eval_finsetSum,finsetSum_coeff,sum_mul,← sum_sub_distrib]
    apply norm_sum_le_of_le
    intro i _
    rw [eval_monomial,coeff_monomial]
    rcases (hj i).eq_or_lt with h|h
    · rw [h,if_pos rfl,sub_self,norm_zero]
      exact ha.le
    · rw [if_neg h.ne,zero_mul,sub_zero]
      exact lower_term hL hr hc ht i h z hz
  rw [sum_const,nsmul_eq_mul,card_univ] at he
  have h₀ : (Fintype.card ι:ℝ) ≤ (d:ℝ)+2 := by exact_mod_cast hcard
  refine lt_of_le_of_lt (he.trans (mul_le_mul_of_nonneg_right h₀ ha.le)) ?_
  have h₁ := large_gap hd hY
  apply lt_of_mul_lt_mul_right _ (exp_pos (Y/10)).le
  have h₂ := mul_lt_mul_of_pos_right h₁
    (by positivity : 0 < L*exp ((N:ℝ)*Y)*‖z‖^N/110)
  dsimp only [a]
  rw [exp_sub]
  field_simp
  linarith

theorem leading_and_roots (hL : 0 < L) (hd : 5 ≤ d) (hY : 200*(d:ℝ) ≤ Y)
    (hcard : Fintype.card ι ≤ d+2) (hj : ∀ i, j i ≤ N)
    (hc : ∀ i, |(c i:ℝ)| ≤ 4*L)
    (ht : ∀ i, (t i:ℝ)*log 10 ≤ ((j i:ℝ)+2/5)*Y)
    (hm : L * exp ((N:ℝ)*Y)/10 ≤ ‖eval 1 (poly j t c)‖) :
    L * exp ((N:ℝ)*Y)/11 < ‖(poly j t c).coeff N‖ ∧
    ∀ z, eval z (poly j t c) = 0 → ‖z‖ < exp (-Y/2) := by
  have h₀ : exp (-Y/2) ≤ ‖(1:ℂ)‖ := by
    rw [norm_one,exp_le_one_iff]
    linarith [(Nat.cast_nonneg (α:=ℝ) d)]
  have h₁ := remainder hL hd hY hcard hj hc ht 1 h₀
  rw [one_pow,mul_one,norm_one,one_pow,mul_one,norm_sub_rev] at h₁
  have he : L * exp ((N:ℝ)*Y)/11 < ‖(poly j t c).coeff N‖ :=
    by linarith [norm_le_norm_add_norm_sub ((poly j t c).coeff N) (eval 1 (poly j t c))]
  refine ⟨he,fun z hz => ?_⟩
  by_contra! h
  have e := remainder hL hd hY hcard hj hc ht z h
  rw [hz,zero_sub,norm_neg,norm_mul,norm_pow] at e
  have hp := (exp_pos _).trans_le h
  have hb : L * exp ((N:ℝ)*Y)/110 < ‖(poly j t c).coeff N‖ :=
    by linarith [show 0 < L * exp ((N:ℝ)*Y) by positivity]
  exact not_lt.mpr (mul_le_mul_of_nonneg_right hb.le (by positivity)) e

variable {x : ℕ → ℝ} {w : ℝ}

/-- Read the leading norm and the root estimates directly from
a local splitting of the sparse polynomial. -/
theorem splitting (hL : 0 < L) (hd : 5 ≤ d) (hY : 200*(d:ℝ) ≤ Y)
    (hcard : Fintype.card ι ≤ d+2) (hj : ∀ i, j i ≤ N)
    (hc : ∀ i, |(c i:ℝ)| ≤ 4*L)
    (ht : ∀ i, (t i:ℝ)*log 10 ≤ ((j i:ℝ)+2/5)*Y)
    (hm : L * exp ((N:ℝ)*Y)/10 ≤ ‖eval 1 (poly j t c)‖)
    (a : Splitting ℂ norm j t c N x w) :
    log L + (N:ℝ)*Y - log 11 < w ∧ ∀ i < N, x i < -Y/2 := by
  obtain ⟨hl,hr⟩ := leading_and_roots hL hd hY hcard hj hc ht hm
  let f := fun i => X - C (a.r i)
  have hmon (i) (_ : i ∈ range N) : (f i).Monic := monic_X_sub_C _
  have he : poly j t c = C a.a * ∏ i ∈ range N, f i := a.fac
  have hdeg : (∏ i ∈ range N, f i).natDegree = N := by
    rw [natDegree_prod_of_monic _ _ hmon]
    simp [f]
  have hl' : (poly j t c).coeff N = a.a := by
    rw [he,coeff_C_mul]
    have h := coeff_natDegree (p:=∏ i ∈ range N, f i)
    rw [hdeg,(monic_prod_of_monic _ _ hmon).leadingCoeff] at h
    rw [h,mul_one]
  rw [hl',a.hn] at hl
  constructor
  · have e := Real.log_lt_log (by positivity) hl
    rwa [log_div (by positivity) (by norm_num),log_mul hL.ne' (by positivity),
      log_exp,log_exp] at e
  intro i hi
  have e : eval (a.r i) (poly j t c) = 0 := by
    rw [he,eval_mul,eval_prod,prod_eq_zero (mem_range.mpr hi) (by simp [f]),mul_zero]
  have h := hr _ e
  rw [a.hr i hi,exp_lt_exp] at h
  exact h

end Kashihara.Dominance
#print axioms Kashihara.Dominance.splitting

namespace Kashihara.Decimal
noncomputable section
open Dominance Real Polygon Kashihara.Lattice Polynomial
variable {d H s N : ℕ} {L V : ℝ} {c : Index d → ℤ}

def scale (H N : ℕ) : ℝ := (H:ℝ)/N * log 10

lemma Certificate.position (h : Certificate d H s N L V) (hH : 0 < H) (i : Index d) :
    (coord (assign d H s N) i + residual d H s N i) * ((H:ℝ)/N) =
      (slot d H s i:ℝ) := by
  have hn : (0:ℝ) < N := Nat.cast_pos.mpr h.positive
  rw [residual,add_sub_cancel]
  field_simp

lemma Certificate.lower (h : Certificate d H s N L V) :
    200*(d:ℝ) ≤ scale H N := by
  have hl := Widths.decimal_log.1
  unfold scale
  linarith [h.spacing,mul_le_mul_of_nonneg_left hl
    (by positivity : (0:ℝ) ≤ (H:ℝ)/N)]

lemma Certificate.direction (h : Certificate d H s N L V) (hH : 0 < H) (i : Index d) :
    (slot d H s i:ℝ)*log 10 ≤ ((assign d H s N i:ℝ)+2/5)*scale H N := by
  rw [← h.position hH i,mul_assoc]
  have hu := (abs_le.mp (h.deviations i)).2
  apply mul_le_mul_of_nonneg_right _ (by unfold scale; linarith [h.size] : 0 ≤ scale H N)
  unfold coord
  linarith

def sparse (d H s N : ℕ) (c : Index d → ℤ) : ℂ[X] :=
  poly (assign d H s N) (slot d H s) c

lemma card_index (d : ℕ) : Fintype.card (Index d) = d+2 := by
  simp [Index]

theorem Certificate.arch {x : ℕ → ℝ} {w : ℝ} {R : ℕ}
    (h : Certificate d H s N L V) (hd : 5 ≤ d) (hH : 0 < H)
    (hL : 0 < L) (hc : ∀ i, |(c i:ℝ)| ≤ 4*L)
    (len : 10^(H-1) ≤ R)
    (val : ‖Polynomial.eval 1 (sparse d H s N c)‖ = L * R)
    (a : Splitting ℂ norm (assign d H s N) (slot d H s) c N x w) :
    log L + (N:ℝ)*scale H N - log 11 < w ∧ ∀ i < N, x i < -scale H N/2 := by
  apply Dominance.splitting hL hd h.lower (card_index d).le h.within hc (h.direction hH) _ a
  have hn : (0:ℝ) < N := Nat.cast_pos.mpr h.positive
  rw [← sparse,val,scale,← mul_assoc,mul_div_cancel₀ _ hn.ne',
    exp_nat_mul,exp_log (by norm_num : (0:ℝ) < 10)]
  have e : (10:ℝ)^H ≤ (R:ℝ)*10 := by
    rw [show H = H-1+1 by omega,pow_succ]
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast len) (by norm_num)
  apply (div_le_iff₀ (by norm_num : (0:ℝ) < 10)).mpr
  rw [mul_assoc L (R:ℝ)]
  exact mul_le_mul_of_nonneg_left e hL.le

end
end Kashihara.Decimal
#print axioms Kashihara.Decimal.Certificate.arch
