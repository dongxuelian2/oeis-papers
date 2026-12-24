import Gauss
import Mahler

noncomputable section
namespace Kashihara.Polygon
open Polynomial Finset Real Newton

/-!
# The three-place estimate for an actual sparse decimal polynomial

The three presentations may order the roots independently. The product
formula together with the content calculation outside 2 and 5 is an
input. The certificate bounds the difference of two path integrals.
-/

variable {ι : Type*} [Fintype ι] {n : ℕ} {j t : ι → ℕ} {c : ι → ℤ} {y : ι → ℝ}

def term (F : Type*) [Field F] (c : ι → ℤ) (t : ι → ℕ) (i : ι) : F :=
  (c i : F) * 10^(t i)

structure Splitting (F : Type*) [Field F] (v : F → ℝ) (j t : ι → ℕ)
    (c : ι → ℤ) (n : ℕ) (x : ℕ → ℝ) (w : ℝ) where
  a : F
  r : ℕ → F
  fac : (∑ i, monomial (j i) (term F c t i)) =
    C a * ∏ i ∈ range n, (X - C (r i))
  hn : v a = exp w
  hr : ∀ i < n, v (r i) = exp (x i)
  sorted : Monotone x

omit [Fintype ι] in
theorem term_finite {F : Type*} [Field F] (v : AbsoluteValue F ℝ)
    (na : IsNonarchimedean v) {p scale : ℝ} (v10 : v 10 = exp (-log p))
    (h : ∀ i, (coord j i + y i)*scale = (t i:ℝ)) (c : ι → ℤ) (i : ι) :
    v (term F c t i) ≤ exp (readings j y (-(scale * log p)) 0 i) := by
  have e : readings j y (-(scale * log p)) 0 i = (t i : ℝ)*(-log p) := by
    rw [readings,← h i]
    ring
  rw [e,term,map_mul,map_pow,v10,exp_nat_mul]
  exact mul_le_of_le_one_left (by positivity) (na.apply_intCast_le_one)

theorem term_real {scale K : ℝ}
    (h : ∀ i, (coord j i + y i)*scale = (t i:ℝ))
    (hc : ∀ i, (Fintype.card ι:ℝ)*|(c i : ℝ)| ≤ exp K) (i : ι) :
    (Fintype.card ι:ℝ)*‖term ℂ c t i‖ ≤
      exp (readings j y (scale * log 10) K i) := by
  rw [readings,← mul_assoc,h,exp_add,exp_nat_mul,exp_log (by norm_num : (0:ℝ)<10)]
  rw [term,norm_mul,norm_pow,← mul_assoc]
  have hn : ‖(c i : ℂ)‖ = |(c i : ℝ)| := by norm_cast
  have hd : ‖(10:ℂ)‖ = 10 := by norm_num
  rw [hn,hd,mul_comm _ (exp K)]
  exact mul_le_mul_of_nonneg_right (hc i) (by positivity)

omit [Fintype ι] in
theorem residual_bound {s r : ι} {A : ℝ} (hn : 0 < (n:ℝ))
    (hs : j s = 0) (hr : j r = n) (hj : ∀ i, j i ≤ n)
    (hs' : y s = 0) (hr' : y r = 0)
    (ok : Valid (coord j) y s r (n*A)) (i : ι) : |y i| ≤ A := by
  have a : Walk (coord j) s r [(s,r)] :=
    Walk.step Walk.start (by simp [coord,hs])
  have b : Walk (coord j) s r [(i,r),(s,i)] :=
    Walk.step (Walk.step Walk.start (by simp [coord,hs])) (by simpa [coord,hr] using hj i)
  have e := ok a b
  have f := ok b a
  simp [score,edge,coord,hs,hr,hs',hr'] at e f
  apply le_of_mul_le_mul_left _ hn
  rw [← abs_of_pos hn,← abs_mul,abs_of_pos hn,abs_le]
  constructor <;> linarith

set_option maxHeartbeats 600000 in
theorem three_places {F G : Type*} [Field F] [Field G]
    {s r : ι} {A scale K C₀ c₀ a b d : ℝ} {x u v : ℕ → ℝ}
    (hn : 0 < (n:ℝ)) (hs : j s = 0) (hr : j r = n) (hj : ∀ i, j i ≤ n)
    (ok : Valid (coord j) y s r (n*A))
    (hscale : 0 < scale) (h : ∀ i, (coord j i + y i)*scale = (t i:ℝ))
    (hc : ∀ i, (Fintype.card ι:ℝ)*|(c i : ℝ)| ≤ exp K)
    (v₂ : AbsoluteValue F ℝ) (v₅ : AbsoluteValue G ℝ)
    (na₂ : IsNonarchimedean v₂) (na₅ : IsNonarchimedean v₅)
    (h₂ : v₂ 10 = exp (-log 2)) (h₅ : v₅ 10 = exp (-log 5))
    (p : Splitting ℂ norm j t c n x a)
    (q : Splitting F v₂ j t c n u b) (w : Splitting G v₅ j t c n v d)
    (off : C₀ = profile x a n 0 + profile x a n n +
               profile u b n 0 + profile u b n n +
               profile v d n 0 + profile v d n n - 2*c₀) :
    C₀ + (pairs x n + pairs u n + pairs v n) / n ≤
      A*(scale*log 10) + 2*K - 2*c₀ := by
  let : Nonempty ι := ⟨s⟩
  have hv₂ := mul_nonneg hscale.le (log_nonneg (by norm_num : (1:ℝ) ≤ 2))
  have hv₅ := mul_nonneg hscale.le (log_nonneg (by norm_num : (1:ℝ) ≤ 5))
  have e : scale*log 10 = scale*log 2 + scale*log 5 := by
    rw [← mul_add,← log_mul (by norm_num) (by norm_num)]
    norm_num
  exact path_area hn hs hr hj ok p.sorted q.sorted w.sorted hv₂ hv₅ e
    (arch_bound p.a p.r _ p.fac p.hn p.hr (term_real h hc))
    (finite_bound v₂ na₂ q.a q.r _ q.fac q.hn q.hr (term_finite v₂ na₂ h₂ h c))
    (finite_bound v₅ na₅ w.a w.r _ w.fac w.hn w.hr (term_finite v₅ na₅ h₅ h c)) off

end Kashihara.Polygon
#print axioms Kashihara.Polygon.residual_bound
#print axioms Kashihara.Polygon.three_places
