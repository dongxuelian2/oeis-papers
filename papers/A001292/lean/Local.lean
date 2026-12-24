import Mathlib.Algebra.Polynomial.Derivative
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Criterion

noncomputable section
namespace Kashihara.Local
open Finset Polynomial
variable {K : Type*} [Field K] (f : AbsoluteValue K ℝ) (na : IsNonarchimedean f)

/-!
# Contact at a nearest root of unity

The field carries a nonarchimedean real absolute value. The splitting
identity over that field gives the nearest-root estimate even at
primes dividing the order.
-/
include na

lemma ultra (a b : K) : f (a-b) ≤ max (f a) (f b) := by
  rw [sub_eq_add_neg]
  exact (na a (-b)).trans_eq (by rw [f.map_neg])

lemma dominant {a b : K} (h : f b < f a) : f (a-b) = f a := by
  have e := na (a-b) b
  rw [sub_add_cancel] at e
  exact le_antisymm ((ultra f na a b).trans (max_eq_left h.le).le)
    ((le_max_iff.mp e).resolve_right (not_le.mpr h))

theorem nearest {S : Finset K} {M : ℕ} {u t c : K}
    (fac : (X:K[X])^M - C c = ∏ s ∈ S, (X - C s))
    (ht : t ∈ S) (ht' : f t = 1) (h : ∀ s ∈ S, f (u-t) ≤ f (u-s)) :
    f (u-t) * f (M:K) ≤ f (u^M-c) := by
  classical
  have split : (X:K[X])^M - C c =
      (X - C t) * ∏ s ∈ S.erase t, (X - C s) := by
    rw [fac, mul_prod_erase _ (fun s : K => X - C s) ht]
  have der := congrArg (fun P : K[X] => eval t (derivative P)) split
  simp [derivative_X_pow,derivative_mul,eval_prod] at der
  have value := congrArg (eval u) split
  simp [eval_prod] at value
  have derivative_value : f (M:K) = ∏ s ∈ S.erase t, f (t-s) := by
    have e := congrArg f der
    simpa only [map_mul, map_pow, map_prod, ht', one_pow, mul_one] using e
  rw [value, map_mul, map_prod, derivative_value]
  apply mul_le_mul_of_nonneg_left _ (f.nonneg _)
  refine prod_le_prod (fun i _ => f.nonneg _) ?_
  intro s hs
  have e := na (t-u) (u-s)
  rw [sub_add_sub_cancel, f.map_sub t u, sup_eq_right.mpr (h s (mem_of_mem_erase hs))] at e
  exact e

/-- Contact in logarithmic units. The first two inputs on the right
are the logarithms of the absolute values of 2 and M. -/
theorem log_contact {S : Finset K} {M : ℕ} {u t c : K} {z : ℝ}
    (fac : (X:K[X])^M - C c = ∏ s ∈ S, (X - C s))
    (ht : t ∈ S) (ht' : f t = 1) (hu : f u = 1)
    (h : ∀ s ∈ S, f (u-t) ≤ f (u-s))
    (hn : (M:K) ≠ 0) (hne : u ≠ t)
    (hv : Real.log (f (u^M-c)) = Real.log (f 2) - z/2) :
    max 0 (z/2 + Real.log (f (M:K)) - Real.log (f 2)) ≤ -Real.log (f (u-t)) := by
  have hp := f.pos (sub_ne_zero.mpr hne)
  have hM := f.pos hn
  have h₁ := Real.log_le_log (mul_pos hp hM) (nearest f na fac ht ht' h)
  rw [Real.log_mul hp.ne' hM.ne', hv] at h₁
  have h₂ := ultra f na u t
  rw [ht', hu, max_self] at h₂
  exact max_le (neg_nonneg.mpr (Real.log_nonpos hp.le h₂)) (by linarith)

variable [CharZero K]

omit na in
lemma power_unit {u : K} {M : ℕ} (hm : 0 < M) (he : f (u^M) = 1) : f u = 1 := by
  rw [map_pow] at he
  apply pow_left_inj₀ (f.nonneg _) (show (0:ℝ) ≤ 1 by norm_num) hm.ne' |>.mp
  simpa using he

/-- The two cases used to choose finite-place weights. -/
theorem cover_norms {M : ℕ} (hm : 0 < M) {u r a : K}
    (hr : r^2*(1-a)=1) (hu : u^M*(1-r)=1+r) :
    (1 < f a → f u = 1 ∧ u^M ≠ 1 ∧
      Real.log (f (u^M-1)) = Real.log (f 2) - Real.log (f a)/2) ∧
    (f (1-a) < 1 → f u = 1 ∧ u^M ≠ -1 ∧
      Real.log (f (u^M-(-1))) = Real.log (f 2) - (-Real.log (f (1-a)))/2) := by
  have h := congrArg f hr
  rw [map_mul, map_pow, map_one] at h
  have pr : 0 < f r := by
    refine lt_of_le_of_ne (f.nonneg _) ?_
    intro e
    rw [← e] at h
    norm_num at h
  have pc : 0 < f (1-a) := by
    refine lt_of_le_of_ne (f.nonneg _) ?_
    intro e
    rw [← e] at h
    norm_num at h
  have hlog : 2 * Real.log (f r) + Real.log (f (1-a)) = 0 := by
    have h' := congrArg Real.log h
    rw [Real.log_mul (by positivity) pc.ne', Real.log_pow, Real.log_one] at h'
    norm_num at h'
    exact h'
  have he := congrArg f hu
  rw [map_mul] at he
  have htwo := f.pos (by norm_num : (2:K) ≠ 0)
  constructor
  · intro ha
    have hv : f (1-a) = f a := by
      rw [f.map_sub, dominant f na (by rwa [map_one] : f 1 < f a)]
    rw [hv] at h hlog
    have small : f r < 1 := by
      by_contra! t
      nlinarith [mul_le_mul_of_nonneg_right (show 1 ≤ f r ^ 2 from one_le_pow₀ t) (f.nonneg a)]
    have hm₁ : f (1-r) = 1 := by rw [dominant f na (by rwa [map_one]), map_one]
    have hp₁ : f (1+r) = 1 := by
      rw [← sub_neg_eq_add, dominant f na (by rwa [map_one, f.map_neg]), map_one]
    rw [hm₁,hp₁,mul_one] at he
    have eq : (u^M-1)*(1-r) = 2*r := by linear_combination hu
    have hq := congrArg f eq
    rw [map_mul, hm₁, mul_one, map_mul] at hq
    refine ⟨power_unit f hm he, ?_, ?_⟩
    · intro e
      rw [e,sub_self,map_zero] at hq
      exact (mul_pos htwo pr).ne hq
    · rw [hq, Real.log_mul htwo.ne' pr.ne']
      linarith
  · intro ha
    have large : 1 < f r := by
      by_contra! t
      have hz := pow_le_pow_left₀ pr.le t 2
      nlinarith [mul_le_mul_of_nonneg_right hz pc.le]
    have hm₁ : f (1-r) = f r := by
      rw [f.map_sub, dominant f na (by rwa [map_one])]
    have hp₁ : f (1+r) = f r := by
      rw [add_comm, ← sub_neg_eq_add, dominant f na (by rwa [f.map_neg, map_one])]
    rw [hm₁,hp₁] at he
    have unit : f (u^M)=1 := (mul_right_cancel₀ pr.ne' (he.trans (one_mul _).symm))
    have eq : (u^M-(-1))*(1-r) = 2 := by linear_combination hu
    have hq := congrArg f eq
    rw [map_mul, hm₁] at hq
    have he' : u^M ≠ -1 := by
      intro e
      rw [e,sub_self,map_zero,zero_mul] at hq
      exact htwo.ne hq
    refine ⟨power_unit f hm unit, he', ?_⟩
    have hl := congrArg Real.log hq
    rw [Real.log_mul (f.pos (sub_ne_zero.mpr he')).ne' pr.ne'] at hl
    linarith


omit na in
theorem one_layer {x w r c L B j : ℝ} (hw : 0 ≤ w) (hb : 0 ≤ B)
    (hr : r ≤ B + L) (hd : j*w - L + r ≤ c) :
    min (x*w/2) (c - x*w/2) - r ≥
      min (x/2) (j-x/2) * w - B - L := by
  rw [ge_iff_le, le_sub_iff_add_le, le_min_iff]
  constructor
  · linarith [mul_le_mul_of_nonneg_right (min_le_left (x/2) (j-x/2)) hw]
  · linarith [mul_le_mul_of_nonneg_right (min_le_right (x/2) (j-x/2)) hw]

omit na in
/-- A weighted finite-place lower bound. The sign convention for m
here is the logarithm of |M|, so its sum is -log M. -/
theorem weight_sum {ι : Type*} (s : Finset ι) (v w m big near : ι → ℝ)
    {h b logM logn : ℝ} (hb : 1 ≤ b)
    (hv : ∀ i ∈ s, 0 ≤ v i)
    (hbig : ∑ i ∈ s, v i * big i = h)
    (hnear : h - Real.log 2 ≤ ∑ i ∈ s, v i * near i)
    (hm : ∑ i ∈ s, v i * m i = -logM)
    (hM : logM + (b-1)*Real.log 2/2 ≤ logn)
    (hw : ∀ i ∈ s, (big i + (b-1)*near i)/2 + m i ≤ w i) :
    b*h/2 - logn ≤ ∑ i ∈ s, v i * w i := by
  have e : (∑ i ∈ s, v i * big i)/2 +
      ((b-1)/2)*(∑ i ∈ s, v i * near i) + (∑ i ∈ s, v i * m i) ≤
      ∑ i ∈ s, v i * w i := by
    rw [div_eq_mul_inv, sum_mul, mul_sum, ← sum_add_distrib, ← sum_add_distrib]
    refine sum_le_sum (fun i hi => ?_)
    linarith [mul_le_mul_of_nonneg_left (hw i hi) (hv i hi)]
  rw [hbig,hm] at e
  linarith [mul_le_mul_of_nonneg_left hnear (sub_nonneg.mpr hb)]

omit na in
/-- In the absolute height of U, the finite negative valuations
and the archimedean log-plus terms are counted separately. -/
theorem flag_mass {ι : Type*} (s : Finset ι) (v w logU logD : ι → ℝ)
    {hU dinf pinf : ℝ}
    (hv : ∀ i ∈ s, 0 ≤ v i)
    (ht : ∀ i ∈ s, w i ≤ max 0 (logU i) - logD i)
    (pf : dinf + (∑ i ∈ s, v i * logD i) = 0)
    (ha : dinf ≤ Real.log 2 + pinf)
    (hh : hU = pinf + ∑ i ∈ s, v i * max 0 (logU i)) :
    (∑ i ∈ s, v i * w i) ≤ hU + Real.log 2 := by
  have e : (∑ i ∈ s, v i * w i) ≤
      ∑ i ∈ s, (v i * max 0 (logU i) - v i * logD i) := by
    refine sum_le_sum fun i hi => ?_
    rw [← mul_sub]
    exact mul_le_mul_of_nonneg_left (ht i hi) (hv i hi)
  rw [sum_sub_distrib] at e
  linarith

end Kashihara.Local
#print axioms Kashihara.Local.log_contact
#print axioms Kashihara.Local.cover_norms
#print axioms Kashihara.Local.weight_sum
#print axioms Kashihara.Local.flag_mass
#print axioms Kashihara.Local.one_layer
