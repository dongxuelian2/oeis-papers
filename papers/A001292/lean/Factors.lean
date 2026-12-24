import Coefficients
import Losses

/-!
# The selected subproduct for the actual word

The positivity argument works for every factorization into factors
of positive degree. Their absolute values at one are natural numbers.
-/
noncomputable section
namespace Kashihara.Word
open Polynomial Finset Decimal Runs Losses Places Kashihara.Lattice
variable {d m k p y N : ℕ} {coef : Index d → ℤ} {V : ℝ}

structure Factors (d m k N : ℕ) (coef : Index d → ℤ) where
  J : Finset ℕ
  f : ℕ → ℚ[X]
  mult : ℕ → ℕ
  val : ℕ → ℕ
  c : ℕ
  scalar : ℚ
  sign : |scalar| = (c:ℚ)
  hc : 0 < c
  positive : ∀ i ∈ J, 0 < (f i).natDegree
  used : ∀ i ∈ J, 0 < mult i
  values : ∀ i ∈ J, |eval 1 (f i)| = (val i:ℚ)
  fac : compressed m k d N coef = C scalar * ∏ i ∈ J, (f i)^mult i

def Factors.size (F : Factors d m k N coef) (p : ℕ) :=
  ∑ i ∈ F.J with ¬ p ∣ F.mult i, (F.f i).natDegree

theorem Factors.eval (F : Factors d m k N coef) (hd : 0 < d)
    (hm : m < 10^d) (hk : k < m) (hc : Cleared m k coef) :
    F.c * ∏ j ∈ F.J, F.val j ^ F.mult j = common d * rotation m k := by
  have h := eval_one hd hm hk hc N
  rw [F.fac,eval_mul,eval_C,eval_prod] at h
  have he := congrArg (fun r : ℚ => |r|) h
  rw [abs_mul,abs_prod,F.sign,abs_mul,
    abs_of_nonneg (Nat.cast_nonneg _),abs_of_nonneg (Nat.cast_nonneg _)] at he
  have h₁ (j) (hj : j ∈ F.J) :
      |Polynomial.eval (1:ℚ) ((F.f j)^F.mult j)| = ((F.val j:ℚ)^F.mult j) := by
    rw [eval_pow,abs_pow,F.values j hj]
  rw [prod_congr rfl h₁] at he
  apply Nat.cast_injective (R:=ℚ)
  simp only [Nat.cast_mul,Nat.cast_prod,Nat.cast_pow,he]

theorem Factors.nonzero (F : Factors d m k N coef) (hd : 0 < d)
    (hm : m < 10^d) (hk : k < m) (hc : Cleared m k coef) :
    ∀ i ∈ F.J, F.val i ≠ 0 := by
  have hr : 0 < rotation m k := lt_of_lt_of_le (by positivity) (length hm hk).1
  have he : F.c * (∏ j ∈ F.J, F.val j ^ F.mult j) ≠ 0 := by
    rw [F.eval hd hm hk hc]
    exact (mul_pos (common_properties d).1 hr).ne'
  intro i hi h
  have hx := prod_ne_zero_iff.mp (mul_ne_zero_iff.mp he).2 i hi
  exact hx (by rw [h,zero_pow (F.used i hi).ne'])

def Factors.data (F : Factors d m k N coef) (hd : 0 < d)
    (hm : m < 10^d) (hk : k < m) (hc : Cleared m k coef) (p : ℕ) :
    FactorData d F.c (rotation m k) p :=
  ⟨F.J,F.val,F.mult,F.nonzero hd hm hk hc,F.eval hd hm hk hc⟩

theorem Factors.size_le (F : Factors d m k N coef) (p : ℕ)
    (cert : Certificate d (digitsThrough d m) (digitsThrough d k) N (common d) V) :
    F.size p ≤ N := by
  have ht : (compressed m k d N coef).natDegree ≤ N := by
    unfold compressed reading
    apply natDegree_sum_le_of_forall_le
    exact fun i _ => (natDegree_monomial_le _).trans (cert.within i)
  have hn (i) (hi : i ∈ F.J) : (F.f i)^F.mult i ≠ 0 := by
    apply pow_ne_zero
    intro h
    have hp := F.positive i hi
    rw [h,natDegree_zero] at hp
    omega
  have hs : F.scalar ≠ 0 := by
    intro h
    have he := F.sign
    rw [h,abs_zero] at he
    exact (Nat.cast_pos.mpr F.hc : (0:ℚ) < F.c).ne he
  rw [F.fac,natDegree_C_mul hs,natDegree_prod _ _ hn] at ht
  unfold size
  refine (sum_le_sum_of_subset (filter_subset _ _)).trans (le_trans ?_ ht)
  apply sum_le_sum
  intro i hi
  rw [natDegree_pow]
  exact Nat.le_mul_of_pos_left _ (F.used _ hi)

theorem Factors.size_pos (F : Factors d m k N coef) (hd : 0 < d)
    (hm : m < 10^d) (hk : k < m) (hc : Cleared m k coef)
    (hn : 0 < N) (hp : p.Prime) (hy : 0 < y) (hyp : rotation m k = y^p) :
    0 < F.size p := by
  have hH : 0 < digits (runs m k) := by
    rw [(actual hk).2]
    exact size_positive _ (by omega)
  have h : (word (runs m k):ℚ) = (y:ℚ)^p := by
    rw [(actual hk).1,hyp,Nat.cast_pow]
  have hL := (common_properties d).1
  obtain ⟨i,hi,hp'⟩ := polynomial_survives hp hn _ hH (common d) y F.scalar
    (by positivity) (by positivity) F.J F.f F.mult h (by rw [← identify hd hm hk hc,F.fac])
  apply sum_pos' (fun _ _ => Nat.zero_le _)
  exact ⟨i,mem_filter.mpr ⟨hi,hp.coprime_iff_not_dvd.mp hp'⟩,F.positive i hi⟩

end Kashihara.Word
#print axioms Kashihara.Word.Factors.eval
#print axioms Kashihara.Word.Factors.size_le
#print axioms Kashihara.Word.Factors.size_pos
