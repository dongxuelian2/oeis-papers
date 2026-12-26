import LeastExtension
import Mathlib.Data.Nat.Factorization.Basic

/-!
# Double exponential lower bound for OEIS A061110 and A051671

Qichao Wang and Daoyu Dong. This is a reduction to a special case of
Schlickewei's p-adic Subspace Theorem, stated as an explicit hypothesis.
The companion paper proves the sharper asymptotic by taking more roots.

For the hypothesis use coordinates at 2 and 5 and real forms
w, w - sqrt(c) u, w - sqrt(10) v. Their product in absolute value,
including both finite places, is at most R*S/(w*10^(p+q)).
The eighth-power inequality below makes this at most w^(-1/8).
The height is w. Finitely many rational hyperplanes give one bound K
for the squared coefficients after clearing denominators.
-/

namespace SquareGrowth

open LeastExtension LeastSuffix

def BoundedRelation (K x y z : ℕ) : Prop :=
  ∃ A B C : ℤ, A^2 ≤ K ∧ B^2 ≤ K ∧ C^2 ≤ K ∧ (A ≠ 0 ∨ B ≠ 0 ∨ C ≠ 0) ∧
    A*x+B*y+C*z = 0

def ThreePlaceBound (K : ℕ) : Prop :=
  ∀ c u v w p q R S : ℕ, (c = 1 ∨ c = 10) →
    0 < u → 0 < v → 0 < S → S < R → c*u^2+R = w^2 → 10*v^2+S = w^2 →
    10^p ∣ u → 10^q ∣ v → (R*S)^8 ≤ w^7*(10^(p+q))^8 →
    BoundedRelation K u v w

lemma nonsquare (a b : ℤ) (h : a^2 = 10*b^2) : a = 0 ∧ b = 0 := by
  have e := congrArg Int.natAbs h
  rw [Int.natAbs_pow, Int.natAbs_mul, Int.natAbs_pow] at e
  change a.natAbs^2 = 10*b.natAbs^2 at e
  by_cases hb : b = 0
  · simp [hb] at h
    exact ⟨h,hb⟩
  have hb' : b.natAbs ≠ 0 := Int.natAbs_ne_zero.mpr hb
  have hc := congrArg (fun n : ℕ => n.factorization 2) e
  have ht : (10:ℕ).factorization 2 = 1 := by decide +kernel
  rw [Nat.factorization_mul (by decide) (by positivity),
    Nat.factorization_pow, Nat.factorization_pow, Finsupp.add_apply, ht,
    Finsupp.smul_apply, Finsupp.smul_apply, smul_eq_mul, smul_eq_mul] at hc
  omega

-- Two coordinates are different but close. The third is close after
-- scaling by sqrt(10). A bounded integer relation would imply a square root of 10.
lemma exclude_int {A B C X Y Z K R M N : ℤ}
    (ak : A^2 ≤ K) (bk : B^2 ≤ K) (ck : C^2 ≤ K)
    (nz : A ≠ 0 ∨ B ≠ 0 ∨ C ≠ 0) (lin : A*X+B*Y+C*Z = 0)
    (xy : X < Y) (xp : 0 ≤ X) (xy2 : Y^2-X^2 ≤ R)
    (ratio : (M = 1 ∧ N = 10) ∨ (M = 10 ∧ N = 1))
    (near : |M*Y^2-N*Z^2| ≤ R) (big : 31*K*R < Y^2) : False := by
  have hk : 0 ≤ K := le_trans (sq_nonneg _) ak
  have rpos : 0 ≤ R := le_trans (abs_nonneg _) near
  have dif : |(A+B)^2*Y^2-C^2*Z^2| ≤ 3*K*R := by
    have d1 : |Y^2-X^2| ≤ R := by rw [abs_of_nonneg (by nlinarith)]; exact xy2
    have d2 : |Y^2-X*Y| ≤ R := by rw [abs_of_nonneg (by nlinarith)]; nlinarith
    have hab : |2*A*B| ≤ 2*K := abs_le.mpr ⟨by nlinarith [sq_nonneg (A+B)],
      by nlinarith [sq_nonneg (A-B)]⟩
    have hsq : (A*X+B*Y)^2 = (C*Z)^2 := by rw [show A*X+B*Y = -(C*Z) by omega, neg_sq]
    rw [show (A+B)^2*Y^2-C^2*Z^2 = A^2*(Y^2-X^2)+2*A*B*(Y^2-X*Y) by
      linarith only [hsq]]
    apply le_trans (abs_add_le _ _)
    rw [abs_mul,abs_mul,abs_of_nonneg (sq_nonneg A)]
    have h1 := mul_le_mul ak d1 (abs_nonneg _) hk
    have h2 := mul_le_mul hab d2 (abs_nonneg _) (by omega)
    linarith only [h1,h2]
  have small : |M*C^2-N*(A+B)^2| * Y^2 < Y^2 := by
    apply lt_of_le_of_lt _ big
    rw [← abs_of_nonneg (sq_nonneg Y), ← abs_mul]
    rw [show (M*C^2-N*(A+B)^2)*Y^2 =
      C^2*(M*Y^2-N*Z^2)-N*((A+B)^2*Y^2-C^2*Z^2) by ring]
    apply le_trans (abs_sub _ _)
    rw [abs_mul, abs_mul,abs_of_nonneg (sq_nonneg C)]
    have hn : |N| ≤ 10 := by rw [abs_le]; omega
    have h1 := mul_le_mul ck near (abs_nonneg _) hk
    have h2 := mul_le_mul hn dif (abs_nonneg _) (by decide)
    linarith only [h1,h2]
  have off : M*C^2-N*(A+B)^2 = 0 := by
    have h := lt_of_mul_lt_mul_right (show |M*C^2-N*(A+B)^2| * Y^2 < 1*Y^2 by
      simpa using small) (sq_nonneg Y)
    rw [abs_lt] at h
    omega
  have h0 : A+B = 0 ∧ C = 0 := by
    rcases ratio with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact (nonsquare C (A+B) (by linarith)).symm
    · exact nonsquare (A+B) C (by linarith)
  have f : A*(X-Y) = 0 := by rw [show B = -A by omega,h0.2] at lin; linarith
  have := (mul_eq_zero.mp f).resolve_right (sub_ne_zero.mpr xy.ne)
  omega

variable {K R S u v w c p q a b L : ℕ}

lemma exclude {M N x y z : ℕ} (h : BoundedRelation K x y z)
    (xy : x < y) (xy2 : y^2 ≤ x^2+R)
    (ratio : (M = 1 ∧ N = 10) ∨ (M = 10 ∧ N = 1))
    (lo : N*z^2 ≤ M*y^2+R) (hi : M*y^2 ≤ N*z^2+R)
    (big : 31*K*R < y^2) : False := by
  obtain ⟨A,B,C,ak,bk,ck,nz,rel⟩ := h
  apply exclude_int (R := R) (M := M) (N := N) ak bk ck nz rel
  · exact_mod_cast xy
  · positivity
  · rw [sub_le_iff_le_add,add_comm]; exact_mod_cast xy2
  · exact_mod_cast ratio
  · rw [abs_le]
    have h1 : (N:ℤ)*z^2 ≤ M*(y:ℤ)^2+R := by exact_mod_cast lo
    have h2 : (M:ℤ)*y^2 ≤ N*(z:ℤ)^2+R := by exact_mod_cast hi
    omega
  · exact_mod_cast big

lemma no_plane (h : BoundedRelation K u v w) (hc : c = 1 ∨ c = 10)
    (hs : 0 < S) (hr : S < R) (hu : c*u^2+R = w^2) (hv : 10*v^2+S = w^2)
    (big : (310*K+1)*R < w^2) : False := by
  rcases hc with rfl|rfl
  · obtain ⟨A,B,C,h1,h2,h3,h4,h5⟩ := h
    have hh : BoundedRelation K u w v :=
      ⟨A,C,B,h1,h3,h2,by tauto,by linarith only [h5]⟩
    apply exclude (R := R) (M := 1) (N := 10) hh
    · exact (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp (by omega)
    · omega
    · simp
    · omega
    · omega
    · nlinarith only [big, Nat.zero_le R, Nat.zero_le (K*R)]
  · apply exclude (R := R) (M := 10) (N := 1) h
    · exact (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp (by omega)
    · omega
    · simp
    · omega
    · omega
    · nlinarith only [big,hv,hr]

lemma small_product (hL : 20 ≤ L) (ha : a ≤ L+2) (hb : 2*b ≤ L)
    (hp : a+b ≤ 2*p+1) (hq : b ≤ 2*q+1)
    (rl : R < 10^(a+b)) (sl : S < 10^b) (wl : 10^(L-1+(a+b)) ≤ w^2) :
    (R*S)^8 ≤ w^7*(10^(p+q))^8 := by
  have rs : R*S ≤ 10^(a+b+b) := by
    rw [pow_add 10 (a+b)]
    exact Nat.mul_le_mul rl.le sl.le
  apply (Nat.pow_le_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp
  calc
    _ ≤ ((10^(a+b+b))^8)^2 := Nat.pow_le_pow_left (Nat.pow_le_pow_left rs 8) 2
    _ ≤ (10^(L-1+(a+b)))^7 * ((10^(p+q))^8)^2 := by
      rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_mul, ← pow_mul, ← pow_add]
      exact Nat.pow_le_pow_right (by decide) (by omega)
    _ ≤ _ := by
      rw [mul_pow (w^7), ← pow_mul w, mul_comm 7, pow_mul]
      exact Nat.mul_le_mul_right _ (Nat.pow_le_pow_left wl 7)

lemma upper_step {x m : ℕ} (h : Minimum x m) : digits m ≤ digits (x^2)+2 := by
  have h1 := next_square h.1
  have h2 : digits m ≤ digits (2*x*scale (2*x)+1) :=
    Nat.succ_le_succ (Nat.log_monotone (h.2.2 _ h1.2))
  rw [h1.1] at h2
  have hp := h.1
  have hl := Nat.pow_log_le_self 10 (show 2*x ≠ 0 by omega)
  have hu : x^2 < 10^digits (x^2) := scale_gt _
  have hh : 10^(Nat.log 10 (2*x)*2) < 10^(digits (x^2)+1) := by
    rw [pow_mul, pow_succ 10 (digits (x^2))]
    nlinarith only [Nat.pow_le_pow_left hl 2,hu,Nat.zero_le (x^2)]
  have := (Nat.pow_lt_pow_iff_right (by decide : (1:ℕ)<10)).mp hh
  unfold digits at *
  omega

lemma step_lower {x y m j : ℕ} (ss : ThreePlaceBound K)
    (h : Minimum x m) (hy : y^2 = cat (x^2) m) (h' : Minimum y j)
    (large : 20+digits (310*K+1) ≤ digits (x^2)) : digits (x^2) < 2*digits j := by
  by_contra! short
  obtain ⟨w,hw⟩ := h'.2.1.2
  let a := digits m
  let b := digits j
  let L := digits (x^2)
  have pa : a ≤ L+2 := upper_step h
  have pb : 2*b ≤ L := short
  have hl : 20 ≤ L := by unfold L; omega
  have hm := h.2.1.1
  have hj := h'.2.1.1
  have hx := h.1
  have px : 10^(L-1) ≤ x^2 :=
    Nat.pow_log_le_self 10 (show x^2 ≠ 0 by positivity)
  change y^2 = x^2*10^a + m at hy
  change w^2 = y^2*10^b + j at hw
  have po : 0 < 10^a := by positivity
  have yo : x^2 ≤ y^2 := le_trans (Nat.le_mul_of_pos_right _ po) (by omega)
  rcases Nat.even_or_odd b with even|odd
  · obtain ⟨q,hq⟩ := even
    have g := (gap h'.2.1 (show digits j = 2*q by change b = 2*q; omega)).2
    have hq' : 2*y < 10^q := Nat.lt_pow_of_log_lt (by decide) g
    have e := Nat.pow_lt_pow_left (show y < 10^q by omega) (by decide : (2:ℕ) ≠ 0)
    rw [← pow_mul] at e
    have := Nat.pow_le_pow_right (by decide : 0 < 10) (show q*2 ≤ L-1 by omega)
    omega
  obtain ⟨q,hq⟩ := odd
  let p := (a+b)/2
  let c := 10^((a+b)%2)
  let u := 10^p*x
  let v := 10^q*y
  let R := m*10^b+j
  have hc : c = 1 ∨ c = 10 := by
    unfold c
    rcases show (a+b)%2 = 0 ∨ (a+b)%2 = 1 by omega with e|e <;> simp [e]
  have pe : (a+b)%2+p*2 = a+b := by unfold p; omega
  have rlt : R < 10^(a+b) := by
    have mhi : m < 10^a := scale_gt _
    have jhi : j < 10^b := scale_gt _
    unfold R
    rw [pow_add]
    nlinarith only [Nat.mul_le_mul_right (10^b) mhi,jhi]
  have rgt : j < R := Nat.lt_add_of_pos_left (by positivity)
  have hwu : c*u^2+R = w^2 := by
    unfold c u R
    rw [mul_pow, ← pow_mul, ← mul_assoc, ← pow_add, pe, pow_add, hw, hy]
    ring
  have hwv : 10*v^2+j = w^2 := by
    unfold v
    rw [mul_pow, ← pow_mul, ← mul_assoc, ← pow_succ', show q*2+1=b by omega, hw, mul_comm]
  have lb : 10^(L-1+(a+b)) ≤ w^2 := by
    have hh := Nat.mul_le_mul_right (10^(a+b)) px
    rw [pow_add] at hh
    rw [pow_add, pow_add 10 a, hw, hy]
    nlinarith only [hh,Nat.zero_le (m*10^b),Nat.zero_le j]
  have big : (310*K+1)*R < w^2 := by
    have bound : 310*K+1 ≤ 10^(L-1) :=
      le_trans (scale_gt (310*K+1)).le (Nat.pow_le_pow_right (by decide)
        (show digits (310*K+1) ≤ L-1 by change 20+_ ≤ L at large; omega))
    apply lt_of_lt_of_le _ lb
    rw [pow_add]
    exact lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left rlt (by omega))
      (Nat.mul_le_mul_right _ bound)
  have small := small_product (p := p) (q := q) hl pa pb (by unfold p; omega)
    (by omega) rlt (show j < 10^b from scale_gt _) lb
  have py := h'.1
  have rel := ss c u v w p q R j hc (by unfold u; positivity) (by unfold v; positivity)
    hj rgt hwu hwv (dvd_mul_right _ _) (dvd_mul_right _ _) small
  exact no_plane rel hc hj rgt hwu hwv big

def Chain (x a : ℕ → ℕ) : Prop :=
  ∀ i, Minimum (x i) (a i) ∧ x (i+1)^2 = cat (x i ^2) (a i)

lemma step_len {x m : ℕ} (hx : 0 < x) :
    digits (cat (x^2) m) = digits (x^2) + digits m := by
  have lo := Nat.pow_log_le_self 10 (show x^2 ≠ 0 by positivity)
  have hi := Nat.lt_pow_succ_log_self (by decide : 1 < 10) (x^2)
  have h : Nat.log 10 (cat (x^2) m) = Nat.log 10 (x^2) + digits m := by
    apply Nat.log_eq_of_pow_le_of_lt_pow
    · rw [pow_add]
      exact le_trans (Nat.mul_le_mul_right _ lo) (Nat.le_add_right _ m)
    · rw [show Nat.log 10 (x^2)+digits m+1 = Nat.log 10 (x^2)+1+digits m by omega,
        pow_add 10 (Nat.log 10 (x^2)+1)]
      have hm : m < 10^digits m := scale_gt _
      change x^2*10^digits m + m < _
      have hi' : x^2+1 ≤ 10^(Nat.log 10 (x^2)+1) := hi
      apply lt_of_lt_of_le _ (Nat.mul_le_mul_right _ hi')
      rw [add_mul, one_mul]
      exact Nat.add_lt_add_left hm _
  unfold digits
  rw [h]
  unfold digits
  omega

-- x i is the root before appending a i. The bound is uniform in the initial root.
theorem double_exponential (ss : ∃ K, ThreePlaceBound K)
    {x a : ℕ → ℕ} (h : Chain x a) :
    ∃ N : ℕ, ∀ k i : ℕ, N+4*k ≤ i → 10^(2^k) ≤ a i := by
  obtain ⟨K,hK⟩ := ss
  let T := 20+digits (310*K+1)
  let L (i : ℕ) := digits (x i ^2)
  have step (i : ℕ) : L (i+1) = L i + digits (a i) := by
    unfold L
    rw [(h i).2, step_len (h i).1.1]
  have inc (i : ℕ) : L i < L (i+1) := by
    rw [step]
    exact Nat.lt_add_of_pos_right (Nat.succ_pos _)
  have mono : Monotone L := (strictMono_nat_of_lt_succ inc).monotone
  have lin (i : ℕ) : i ≤ L i := by
    induction i with
    | zero => omega
    | succ i ih => have := inc i; omega
  have lower (i : ℕ) (hi : T ≤ i) : L i < 2*digits (a (i+1)) :=
    step_lower hK (h i).1 (h i).2 (h (i+1)).1 (le_trans hi (lin i))
  have pair (i : ℕ) (hi : T ≤ i) : 3*L i < 2*L (i+2) := by
    have := lower i hi
    have := inc i
    rw [step (i+1)]
    omega
  have grow (k : ℕ) : 2*2^k ≤ L (T+4*k) := by
    induction k with
    | zero =>
      simp only [pow_zero, mul_zero, add_zero, mul_one]
      exact le_trans (show 2 ≤ T by unfold T; omega) (lin T)
    | succ k ih =>
      have := pair (T+4*k) (by omega)
      have := pair (T+4*k+2) (by omega)
      rw [pow_succ 2, show T+4*(k+1) = T+4*k+2+2 by omega]
      omega
  refine ⟨T+1, ?_⟩
  intro k i hi
  cases i with
  | zero => omega
  | succ i =>
    have b := lt_of_le_of_lt (le_trans (grow k) (mono (show T+4*k ≤ i by omega)))
      (lower i (by omega))
    have hp := (h (i+1)).1.2.1.1
    unfold digits at b
    exact le_trans (Nat.pow_le_pow_right (by decide : 0 < 10)
      (show 2^k ≤ Nat.log 10 (a (i+1)) by omega)) (Nat.pow_log_le_self 10 hp.ne')

#print axioms step_lower
#print axioms double_exponential

end SquareGrowth
