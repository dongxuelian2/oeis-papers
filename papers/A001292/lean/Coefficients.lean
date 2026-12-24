import Convert
import Global

/-!
# Clearing all denominators and identifying the compressed polynomial

Both the evaluation identity and the polynomial identity are established.
The bound is on each slot separately, before adding equal powers of X.
-/
noncomputable section
namespace Kashihara.Word
open Finset Runs Decimal Places Polygon Kashihara.Lattice Polynomial
open scoped Matrix
variable {m k d w u z N : ℕ}

def Integral (d : ℕ) (x : ℚ) := ∃ a : ℤ, (a:ℚ) = (common d:ℚ)*x
def Small (d : ℕ) (x : ℚ) := |x| ≤ 2 ∧ Integral d x
def Fits (d : ℕ) (x : ℚ) := |x| ≤ 4 ∧ Integral d x

lemma small_endpoint (hw : 0 < w) (hd : w ≤ d) (hu : u ≤ 10^w) :
    Small d (endpoint w u) := by
  have ht : (10:ℕ)^1 ≤ 10^w := Nat.pow_le_pow_right (by decide) hw
  let c := (10:ℚ)^w-1
  have hc : 9 ≤ c := by
    have h : (10:ℚ)^1 ≤ 10^w := by exact_mod_cast ht
    dsimp [c]
    linarith
  have hp : 0 < c := by linarith
  have hu' : (u:ℚ) ≤ c+1 := by
    rw [show c+1=(10:ℚ)^w by unfold c;ring]
    exact_mod_cast hu
  change Small d (((u:ℚ)*c+1)/c^2)
  constructor
  · rw [abs_of_pos (by positivity)]
    apply (div_le_iff₀ (by positivity : 0 < c^2)).mpr
    nlinarith [mul_le_mul_of_nonneg_right hu' hp.le]
  · obtain ⟨a,ha⟩ := clears hw hd
    refine ⟨((a:ℤ)*(u*((10:ℤ)^w-1)+1)),?_⟩
    rw [ha,Decimal.denominator,Nat.cast_mul,Nat.cast_pow,
      Nat.cast_sub (Nat.one_le_pow w 10 (by decide))]
    push_cast
    change (a:ℚ)*((u:ℚ)*c+1) = c^2*a*(((u:ℚ)*c+1)/c^2)
    field_simp

lemma limits (hz : 0 < z) (hd : z < 10^d) : Small d (start z) ∧ Small d (stop z) := by
  have h : 0 < width z := by simp [width]
  have h' : width z ≤ d := (Nat.log_lt_iff_lt_pow (by decide : 1 < 10) hz.ne').mpr hd
  have e : z < 10^width z := Nat.lt_pow_succ_log_self (by decide) _
  exact ⟨small_endpoint h h' e.le,small_endpoint h h' e⟩

lemma sub_fit {a b : ℚ} (ha : Small d a) (hb : Small d b) : Fits d (a-b) := by
  obtain ⟨h₁,A,hA⟩ := ha
  obtain ⟨h₂,B,hB⟩ := hb
  exact ⟨(abs_sub _ _).trans (by linarith),A-B,by rw [Int.cast_sub,hA,hB,mul_sub]⟩

lemma small_zero (d : ℕ) : Small d 0 := ⟨by norm_num,0,by simp⟩

lemma fits_zero (d : ℕ) : Fits d 0 := ⟨by norm_num,0,by simp⟩

lemma step_fit (hz : 1 < z) (hd : z < 10^d) : Fits d (jump z) :=
  sub_fit (limits (by omega : 0 < z) hd).1 (limits (by omega : 0 < z-1) (by omega)).2

lemma internal_fit (hm : m < 10^d) (hk : k < m) (z : ℕ) : Fits d (internal m k z) := by
  rw [internal,headJump,tailJump,seamJump]
  simp only [mem_Ioo]
  by_cases h₁ : k+1 < z ∧ z < m+1
  · rw [if_pos h₁,if_neg (by omega : ¬(1 < z ∧ z < k+1)),if_neg (by omega),add_zero,add_zero]
    exact step_fit (by omega) (by omega)
  rw [if_neg h₁,zero_add]
  by_cases h₂ : 1 < z ∧ z < k+1
  · rw [if_pos h₂,if_neg (by omega),add_zero]
    exact step_fit (by omega) (by omega)
  rw [if_neg h₂,zero_add]
  by_cases h₃ : z = 1 ∧ 0 < k
  · rw [if_pos h₃]
    exact sub_fit (limits (by decide : 0 < 1) (by omega : 1 < 10^d)).1 (limits (by omega) hm).2
  · rw [if_neg h₃]
    exact fits_zero _

theorem bounded (hm : m < 10^d) (hk : k < m) (i : Index d) : Fits d (weights d m k i) := by
  cases i with
  | inl j => exact internal_fit hm hk _
  | inr j =>
    fin_cases j
    · have he : 0 < ending m k ∧ ending m k < 10^d := by
        unfold ending
        split <;> omega
      simpa [weights] using sub_fit (small_zero d) (limits he.1 he.2).2
    · simpa [weights] using sub_fit (limits (by omega : 0 < k+1) (by omega : k+1 < 10^d)).1
        (small_zero d)

def Cleared (m k : ℕ) (coef : Index d → ℤ) :=
  ∀ i, (coef i:ℚ) = (common d:ℚ)*weights d m k i

theorem clear (hm : m < 10^d) (hk : k < m) :
    ∃ coef : Index d → ℤ, Cleared m k coef ∧ ∀ i, |(coef i:ℝ)| ≤ 4*(common d:ℝ) := by
  choose a ha using (show ∀ i : Index d, ∃ z : ℤ, (z:ℚ) = (common d:ℚ)*weights d m k i
      from fun i => (bounded hm hk i).2)
  refine ⟨a,ha,fun i => ?_⟩
  have h : |(a i:ℚ)| ≤ 4*(common d:ℚ) := by
    rw [ha,abs_mul,abs_of_nonneg (Nat.cast_nonneg _),mul_comm]
    exact mul_le_mul_of_nonneg_right (bounded hm hk i).1 (Nat.cast_nonneg _)
  exact_mod_cast h

def compressed (m k d N : ℕ) (coef : Index d → ℤ) : ℚ[X] :=
  reading ℚ (assign d (digitsThrough d m) (digitsThrough d k) N) (addr d m k) coef

variable {coef : Index d → ℤ}

theorem identify (hd : 0 < d) (hm : m < 10^d) (hk : k < m) (hc : Cleared m k coef) (N : ℕ) :
    compressed m k d N coef =
      C (common d:ℚ) * Runs.poly (label N (digits (runs m k))) (runs m k) := by
  apply Polynomial.funext
  intro a
  rw [eval_mul,eval_C,poly_eval,encode_eq,sparse_formula hd hm hk,mul_sum,
    compressed,reading,eval_finsetSum]
  apply sum_congr rfl
  intro i _
  rw [eval_monomial,term,hc,(actual hk).2,digits_eq hm]
  change (common d:ℚ)*weights d m k i*10^(addr d m k i)*
    a^label N (digitsThrough d m) (addr d m k i) = _
  ring

theorem eval_one (hd : 0 < d) (hm : m < 10^d) (hk : k < m) (hc : Cleared m k coef) (N : ℕ) :
    eval 1 (compressed m k d N coef) = (common d:ℚ) * rotation m k := by
  rw [identify hd hm hk hc,eval_mul,eval_C,poly_eval,full _ _ (fun _ _ => one_pow _),
    (actual hk).1]

theorem sparse_value (hd : 0 < d) (hm : m < 10^d) (hk : k < m)
    (hc : Cleared m k coef) (N : ℕ) :
    ‖eval 1 (sparse d (digitsThrough d m) (digitsThrough d k) N coef)‖ =
      (common d:ℝ) * rotation m k := by
  have h := congrArg (fun a : ℚ => (a:ℂ)) (eval_one hd hm hk hc N)
  simp only [compressed,reading,eval_finsetSum,eval_monomial,term,one_pow,mul_one] at h
  push_cast at h
  simp only [sparse,Dominance.poly,eval_finsetSum,eval_monomial,term,one_pow,mul_one]
  unfold addr at h
  rw [h,norm_mul,Complex.norm_natCast,Complex.norm_natCast]

end Kashihara.Word
#print axioms Kashihara.Word.clear
#print axioms Kashihara.Word.identify
#print axioms Kashihara.Word.sparse_value
