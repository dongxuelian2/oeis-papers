import Mathlib.Data.Nat.Digits.Lemmas
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# A bound on the number of cuts into two nonzero squares

Qichao Wang and Daoyu Dong. The analytic estimates in Section 2 of
the companion paper are replaced here by inequalities between integer
powers. The cardinality bound concerns ordinary decimal lengths. The
last section constructs arbitrarily large primitive integers with
exactly two square cuts.
-/

namespace SquareCuts

structure Cut (N m : ℕ) where
  b : ℕ
  y : ℕ
  pos : 0 < b
  width : 0 < m
  lower : 10^m ≤ 10*y^2
  upper : y^2 < 10^m
  split : N = 10^m*b^2 + y^2

variable {N i j k l m n x y z p f : ℕ}

private theorem p5 : Nat.Prime 5 := by decide

lemma Cut.ypos (A : Cut N m) : 0 < A.y := by
  by_contra! e
  have h := A.lower
  rw [Nat.eq_zero_of_le_zero e] at h
  have : 0 < 10^m := by positivity
  simp at h

lemma Cut.below (A : Cut N m) : 10^m < N := by
  have h := A.pos
  have hp := A.ypos
  have h1 : 10^m ≤ 10^m*A.b^2 := Nat.le_mul_of_pos_right _ (by positivity)
  rw [A.split]
  exact lt_of_le_of_lt h1 (Nat.lt_add_of_pos_right (by positivity))

lemma Cut.increasing (A : Cut N i) (B : Cut N j) (e : i < j) : A.y < B.y := by
  have h := (Nat.pow_le_pow_right (n := 10) (by decide) (show i+1 ≤ j from e)).trans B.lower
  rw [pow_succ] at h
  have : A.y^2 < B.y^2 := lt_of_lt_of_le A.upper (by omega)
  exact lt_of_not_ge fun q => this.not_ge (Nat.pow_le_pow_left q 2)

lemma Cut.diff (A : Cut N i) (B : Cut N j) (e : i < j) :
    10^i ∣ (B.y-A.y)*(B.y+A.y) := by
  have h := A.increasing B e
  have h1 : 10^i ∣ N - A.y^2 := by rw [show N - A.y^2 = 10^i*A.b^2 by have := A.split; omega]; exact dvd_mul_right _ _
  have h2 : 10^i ∣ N - B.y^2 := by
    rw [show N - B.y^2 = 10^j*B.b^2 by have := B.split; omega]
    exact (Nat.pow_dvd_pow 10 e.le).trans (dvd_mul_right _ _)
  have hb : B.y^2 ≤ N := by have := B.split; omega
  have hd := Nat.dvd_sub h1 h2
  rw [show N - A.y^2 - (N - B.y^2) = B.y^2 - A.y^2 by omega] at hd
  rwa [Nat.sub_mul, Nat.mul_add, Nat.mul_add, mul_comm B.y A.y, ← sq, ← sq,
    show B.y^2 + A.y*B.y - (A.y*B.y + A.y^2) = B.y^2 - A.y^2 by omega]

lemma Cut.suffix (A : Cut N m) (hp : p ∣ 10) : p ∣ N ↔ p ∣ A.y^2 := by
  have hs : p ∣ 10^m*A.b^2 := (dvd_pow hp A.width.ne').trans (dvd_mul_right _ _)
  exact (congrArg (fun t => p ∣ t) A.split).to_iff.trans (Nat.dvd_add_right hs)

private lemma positive_power (a : ℕ) : 0 < 10^a := by positivity

-- For equal parities the prefix difference is an ordinary integer
-- after removing the smaller power of sqrt(10).
lemma prefix_gap (A : Cut N i) (B : Cut N j) (e : i < j) (par : i%2 = j%2) :
    ∃ h : ℕ, 0 < h ∧ A.b = 10^((j-i)/2)*B.b+h ∧
      2*(10^i*h^2)*N < (10^j)^2 := by
  let a := (j-i)/2
  let u := 10^a * B.b
  have scale : 10^i*u^2 = 10^j*B.b^2 := by
    dsimp [u]
    rw [mul_pow, ← pow_mul, ← mul_assoc, ← pow_add, show i+a*2 = j by dsimp [a]; omega]
  have he : 10^i*u^2+B.y^2 = 10^i*A.b^2+A.y^2 := by rw [scale, ← B.split, ← A.split]
  have gt : u < A.b := by
    by_contra! hh
    have ht := Nat.mul_le_mul_left (10^i) (Nat.pow_le_pow_left hh 2)
    have hy := Nat.pow_lt_pow_left (A.increasing B e) (by decide : (2:ℕ) ≠ 0)
    omega
  obtain ⟨h,eq⟩ := Nat.exists_eq_add_of_le gt.le
  have hp : 0 < h := by omega
  refine ⟨h, hp, eq, ?_⟩
  rw [eq] at he
  have hs : 2*10^i*u*h < 10^j := by
    apply lt_of_le_of_lt _ B.upper
    nlinarith only [he, Nat.zero_le (10^i*h^2), Nat.zero_le (A.y^2)]
  have hm : N < 2*(10^i*u^2) := by
    rw [scale]
    have eqB := B.split
    have bp := B.pos
    have ht : 10^j ≤ 10^j*B.b^2 := Nat.le_mul_of_pos_right _ (by positivity)
    have hy := B.upper
    omega
  calc
    _ < 2*(10^i*h^2)*(2*(10^i*u^2)) := Nat.mul_lt_mul_of_pos_left hm (by positivity)
    _ = (2*10^i*u*h)^2 := by ring
    _ < _ := Nat.pow_lt_pow_left hs (by decide)

lemma jump (A : Cut N i) (B : Cut N j) (C : Cut N k)
    (e : i < j) (par : i%2 = j%2) : k+i < 2*j := by
  obtain ⟨h, hp, -, hs⟩ := prefix_gap A B e par
  apply (Nat.pow_lt_pow_iff_right (by decide : (1:ℕ) < 10)).mp
  rw [pow_add, mul_comm 2 j, pow_mul]
  apply lt_of_le_of_lt _ hs
  have hh : 10^i ≤ 10^i*h^2 := Nat.le_mul_of_pos_right _ (by positivity)
  rw [mul_comm (10^k)]
  exact Nat.mul_le_mul (by omega) C.below.le


/-- Agreement up to a choice of sign, for ordered natural numbers. -/
def Signs (M x y : ℕ) : Prop := M ∣ y-x ∨ M ∣ y+x

lemma signs_of_diff {m : ℕ} (hp : Nat.Prime p) (e : x < y)
    (h : p^m ∣ (y-x)*(y+x)) (hu : ¬p^(f+1) ∣ 2*x) :
    Signs (p^(m-f)) x y := by
  have h₁ : y-x ≠ 0 := by omega
  have h₂ : y+x ≠ 0 := by omega
  rw [hp.pow_dvd_iff_le_factorization (mul_ne_zero h₁ h₂), Nat.factorization_mul h₁ h₂,
      Finsupp.add_apply] at h
  have hb : ¬(p^(f+1) ∣ y-x ∧ p^(f+1) ∣ y+x) := by
    rintro ⟨ha, hc⟩
    apply hu
    rw [show 2*x = y+x-(y-x) by omega]
    exact Nat.dvd_sub hc ha
  unfold Signs
  rw [hp.pow_dvd_iff_le_factorization h₁, hp.pow_dvd_iff_le_factorization h₂] at hb ⊢
  omega

lemma Signs.bound {M : ℕ} (h : Signs M x y) (e : x < y) : M ≤ y+x := by
  rcases h with h|h
  · exact (Nat.le_of_dvd (by omega) h).trans (by omega)
  · exact Nat.le_of_dvd (by omega) h

lemma Signs.join {M P : ℕ} (cop : M.Coprime P) (h : Signs M x y)
    (hx : P ∣ x) (hy : P ∣ y) : Signs (M*P) x y := by
  rcases h with h|h
  · exact .inl (cop.mul_dvd_of_dvd_of_dvd h (Nat.dvd_sub hy hx))
  · exact .inr (cop.mul_dvd_of_dvd_of_dvd h (dvd_add hy hx))

-- Among three roots, some pair has compatible signs at both primes.
private lemma crossed {M P : ℕ} (cop : M.Coprime P) (h : Signs M x y)
    (g : Signs P x y) (u : ¬ Signs (M*P) x y) :
    (M ∣ y-x ∧ P ∣ y+x) ∨ (M ∣ y+x ∧ P ∣ y-x) := by
  rcases h with h|h <;> rcases g with g|g
  · exact (u (.inl (cop.mul_dvd_of_dvd_of_dvd h g))).elim
  · exact .inl ⟨h,g⟩
  · exact .inr ⟨h,g⟩
  · exact (u (.inr (cop.mul_dvd_of_dvd_of_dvd h g))).elim

lemma three_signs {M P : ℕ} (cop : M.Coprime P) (e : x < y) (d : y < z)
    (hy : Signs M x y) (gy : Signs P x y) (hz : Signs M x z) (gz : Signs P x z) :
    M*P ≤ z+y := by
  by_cases sy : Signs (M*P) x y
  · exact (sy.bound e).trans (by omega)
  by_cases sz : Signs (M*P) x z
  · exact (sz.bound (e.trans d)).trans (by omega)
  suffices h : Signs (M*P) y z from h.bound d
  rcases crossed cop hy gy sy with ⟨a,b⟩|⟨a,b⟩ <;>
    rcases crossed cop hz gz sz with ⟨c,t⟩|⟨c,t⟩
  · left
    apply cop.mul_dvd_of_dvd_of_dvd
    · simpa only [show z-x-(y-x) = z-y by omega] using Nat.dvd_sub c a
    · simpa only [show z+x-(y+x) = z-y by omega] using Nat.dvd_sub t b
  · right
    apply cop.mul_dvd_of_dvd_of_dvd
    · simpa only [show z+x+(y-x) = z+y by omega] using dvd_add c a
    · simpa only [show z-x+(y+x) = z+y by omega] using dvd_add t b
  · right
    apply cop.mul_dvd_of_dvd_of_dvd
    · simpa only [show z-x+(y+x) = z+y by omega] using dvd_add c a
    · simpa only [show z+x+(y-x) = z+y by omega] using dvd_add t b
  · left
    apply cop.mul_dvd_of_dvd_of_dvd
    · simpa only [show z+x-(y+x) = z-y by omega] using Nat.dvd_sub c a
    · simpa only [show z-x-(y-x) = z-y by omega] using Nat.dvd_sub t b

lemma sum_bound (A : Cut N i) (B : Cut N j) (e : i < j) :
    (2*(B.y+A.y))^2 < 8*10^j := by
  have ha := Nat.pow_le_pow_right (n := 10) (by decide) (show i+1 ≤ j from e)
  rw [pow_succ] at ha
  have hq : 4*A.y*B.y ≤ 4*A.y^2+B.y^2 := by
    nlinarith only [sq_nonneg ((2:ℤ)*A.y-B.y)]
  nlinarith only [ha,hq,A.upper,B.upper]

lemma Cut.suffix_pow (A : Cut N i) (hp : p ∣ 10) (e : m ≤ i) :
    p^m ∣ N ↔ p^m ∣ A.y^2 := by
  have hs : p^m ∣ 10^i*A.b^2 :=
    ((pow_dvd_pow_of_dvd hp m).trans (Nat.pow_dvd_pow 10 e)).trans (dvd_mul_right _ _)
  exact (congrArg (fun t => p^m ∣ t) A.split).to_iff.trans (Nat.dvd_add_right hs)

private lemma val_sq (a p : ℕ) : (a^2).factorization p = 2*a.factorization p := by
  rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]

/-- The common power in the suffixes and the complementary power
in the sign congruences. The loss at 2 is the valuation of 2. -/
lemma three_powers (A : Cut N m) (B : Cut N l) (C : Cut N n) (e : m < l) (d : l < n)
    (hp : Nat.Prime p) (ht : p ∣ 10) :
    ∃ f : ℕ, 2*f ≤ m ∧ p^(2*f) ∣ N ∧ p^f ∣ A.y ∧ p^f ∣ B.y ∧ p^f ∣ C.y ∧
      Signs (p^(m-f-(2:ℕ).factorization p)) A.y B.y ∧
      Signs (p^(m-f-(2:ℕ).factorization p)) A.y C.y := by
  let f := min (m/2) (A.y.factorization p)
  have hf : 2*f ≤ m := by dsimp [f]; omega
  have ha : p^f ∣ A.y :=
    (hp.pow_dvd_iff_le_factorization A.ypos.ne').mpr (min_le_right _ _)
  have hn : p^(2*f) ∣ N := by
    apply (A.suffix_pow ht hf).mpr
    rw [mul_comm 2 f, pow_mul]
    exact pow_dvd_pow_of_dvd ha _
  have common {i : ℕ} (D : Cut N i) (h : m ≤ i) : p^f ∣ D.y := by
    have t := (D.suffix_pow ht (hf.trans h)).mp hn
    rw [mul_comm 2 f, pow_mul] at t
    exact (Nat.pow_dvd_pow_iff (by decide : (2:ℕ) ≠ 0)).mp t
  refine ⟨f, hf, hn, ha, common B e.le, common C (e.trans d).le, ?_⟩
  suffices g : ∀ {i : ℕ} (D : Cut N i), m < i →
      Signs (p^(m-f-(2:ℕ).factorization p)) A.y D.y from ⟨g B e, g C (e.trans d)⟩
  intro i D h
  by_cases u : A.y.factorization p ≤ m/2
  · have hu : ¬ p^(f+(2:ℕ).factorization p+1) ∣ 2*A.y := by
      rw [hp.pow_dvd_iff_le_factorization (mul_ne_zero (by decide) A.ypos.ne'),
        Nat.factorization_mul (by decide : (2:ℕ) ≠ 0) A.ypos.ne', Finsupp.add_apply]
      dsimp [f]
      omega
    rw [Nat.sub_sub]
    exact signs_of_diff hp (A.increasing D h) ((pow_dvd_pow_of_dvd ht m).trans (A.diff D h)) hu
  · have ha' : p^m ∣ A.y^2 := by
      rw [hp.pow_dvd_iff_le_factorization (pow_ne_zero _ A.ypos.ne'), val_sq]
      omega
    have hd := (D.suffix_pow ht h.le).mp ((A.suffix_pow ht le_rfl).mpr ha')
    rw [hp.pow_dvd_iff_le_factorization (pow_ne_zero _ D.ypos.ne'), val_sq] at hd
    left
    apply Nat.dvd_sub
    · rw [hp.pow_dvd_iff_le_factorization D.ypos.ne']
      dsimp [f]
      omega
    · rw [hp.pow_dvd_iff_le_factorization A.ypos.ne']
      dsimp [f]
      omega

lemma Cut.unit_signs (A : Cut N i) (B : Cut N j) (e : i < j)
    (hp : Nat.Prime p) (ht : p ∣ 10) (hn : ¬p ∣ N) :
    Signs (p^(i-(2:ℕ).factorization p)) A.y B.y := by
  have hy : ¬ p ∣ A.y := fun h => hn ((A.suffix ht).mpr (dvd_pow h (by decide)))
  have hu : ¬p^((2:ℕ).factorization p+1) ∣ 2*A.y := by
    intro h
    apply hy
    have ha := hp.pow_dvd_iff_le_factorization (k := (2:ℕ).factorization p+1) (n := 2*A.y) (mul_ne_zero (by decide) A.ypos.ne')
    rw [ha, Nat.factorization_mul (by decide : (2:ℕ) ≠ 0) A.ypos.ne', Finsupp.add_apply] at h
    exact (pow_one p) ▸ (hp.pow_dvd_iff_le_factorization (k := 1) A.ypos.ne').mpr (by omega)
  exact signs_of_diff hp (A.increasing B e) ((pow_dvd_pow_of_dvd ht i).trans (A.diff B e)) hu

private lemma unit_two (A : Cut N i) (B : Cut N j) (e : i < j) (hn : ¬2 ∣ N) :
    Signs (2^(i-1)) A.y B.y := by
  simpa only [Nat.prime_two.factorization_self] using
    A.unit_signs B e Nat.prime_two (by decide) hn

private lemma unit_five (A : Cut N i) (B : Cut N j) (e : i < j) (hn : ¬5 ∣ N) :
    Signs (5^i) A.y B.y := by
  simpa only [Nat.factorization_eq_zero_of_lt (by decide : (2:ℕ) < 5), Nat.sub_zero] using
    A.unit_signs B e p5 (by decide) hn

private lemma two_five (a b : ℕ) : Nat.Coprime (2^a) (5^b) :=
  (show Nat.Coprime 2 5 by decide).pow a b

private lemma ten_pow (a : ℕ) : (10:ℕ)^a = 2^a*5^a := by
  rw [← mul_pow]
  rfl

private lemma recover_two {a b T : ℕ} (ha : 0 < a) (h : 2^(a-1)*b ≤ T) :
    2^a*b ≤ 2*T := by
  calc
    _ = 2*(2^(a-1)*b) := by rw [← mul_assoc, ← pow_succ', Nat.sub_add_cancel ha]
    _ ≤ _ := Nat.mul_le_mul_left _ h

lemma odd_estimates (A : Cut N m) (B : Cut N l) (C : Cut N n) (e : m < l) (d : l < n)
    (hn : ¬2 ∣ N) :
    ∃ f : ℕ, 2*f ≤ m ∧ 5^(2*f) ∣ N ∧
      2^m*5^f ≤ 2*(B.y+A.y) ∧ 2^l*5^f ≤ 2*(C.y+B.y) ∧
      2^m*5^(m-f) ≤ 2*(C.y+B.y) := by
  obtain ⟨f,hf,hv,ha,hb,hc,u,v⟩ := three_powers A B C e d p5 (by decide)
  rw [Nat.factorization_eq_zero_of_lt (by decide : (2:ℕ) < 5), Nat.sub_zero] at u v
  have sy := unit_two A B e hn
  have sz := unit_two A C (e.trans d) hn
  have st := unit_two B C d hn
  exact ⟨f, hf, hv,
    recover_two A.width ((Signs.join (two_five _ _) sy ha hb).bound (A.increasing B e)),
    recover_two B.width ((Signs.join (two_five _ _) st hb hc).bound (B.increasing C d)),
    recover_two A.width (three_signs (two_five _ _) (A.increasing B e) (B.increasing C d)
      sy u sz v)⟩

lemma five_unit_estimate (A : Cut N m) (B : Cut N l) (C : Cut N n) (e : m < l) (d : l < n)
    (hn : ¬5 ∣ N) :
    ∃ f : ℕ, 2*f ≤ m ∧ 2^(2*f) ∣ N ∧ 10^m ≤ 2*(C.y+B.y)*2^f := by
  obtain ⟨f,hf,hv,-,-,-,u,v⟩ := three_powers A B C e d Nat.prime_two (by decide)
  rw [Nat.prime_two.factorization_self] at u v
  have h := three_signs (two_five _ _) (A.increasing B e) (B.increasing C d)
    u (unit_five A B e hn) v (unit_five A C (e.trans d) hn)
  have hm := A.width
  refine ⟨f,hf,hv,?_⟩
  calc
    _ = (2^(m-f)*5^m)*2^f := by
      rw [ten_pow, mul_right_comm, Nat.pow_sub_mul_pow 2 (show f ≤ m by omega)]
    _ ≤ _ := Nat.mul_le_mul_right _ (recover_two (by omega) h)

-- At an odd width the two 5-adic valuations cannot coincide.
-- The same argument holds for 2. At an even width a sum of two
-- squares divisible by 4 has both roots even.
private lemma no_cancellation {a b t : ℕ} (hp : Nat.Prime p) (ha : a ≠ 0) (hb : b ≠ 0)
    (h : p^t ∣ a+b) (hne : a.factorization p ≠ b.factorization p) : p^t ∣ a := by
  by_contra hc
  have hlt : a.factorization p < t := lt_of_not_ge fun he =>
    hc ((hp.pow_dvd_iff_le_factorization ha).mpr he)
  let s := a.factorization p
  have ha' : p^s ∣ a := (hp.pow_dvd_iff_le_factorization ha).mpr le_rfl
  have h1 : p^s ∣ b := (Nat.dvd_add_right ha').mp ((Nat.pow_dvd_pow p hlt.le).trans h)
  have h2 : ¬p^(s+1) ∣ b := by
    intro u
    have w := (Nat.dvd_add_left u).mp ((Nat.pow_dvd_pow p hlt).trans h)
    rw [hp.pow_dvd_iff_le_factorization ha] at w
    exact (Nat.lt_succ_self s).not_ge w
  rw [hp.pow_dvd_iff_le_factorization hb] at h1 h2
  exact hne (le_antisymm h1 (Nat.le_of_not_lt h2))

private lemma odd_width_divisor (A : Cut N i) (hp : Nat.Prime p)
    (ht : (10:ℕ).factorization p = 1) (hi : i%2 = 1) (hn : p^(2*f) ∣ N) :
    p^(2*f) ∣ 10^i*A.b^2 := by
  have ha := A.pos
  have hy := A.ypos
  apply no_cancellation (b := A.y^2) hp (by positivity) (by positivity) (A.split ▸ hn)
  rw [Nat.factorization_mul (by positivity : (10:ℕ)^i ≠ 0) (pow_ne_zero _ ha.ne'),
    Finsupp.add_apply, val_sq, val_sq, Nat.factorization_pow, Finsupp.smul_apply,
    smul_eq_mul, ht, mul_one]
  omega

private lemma sq_four (x : ℕ) : x^2%4 = x%2 := by
  have hv : x%4 < 4 := Nat.mod_lt _ (by decide)
  have he := Nat.mod_mul_left_mod x 2 2
  rw [pow_two, Nat.mul_mod]
  change x % 4 % 2 = x % 2 at he
  rw [← he]
  interval_cases (x%4) <;> decide

private lemma two_squares (f x y : ℕ) (h : 2^(2*f) ∣ x^2+y^2) : 2^(2*f) ∣ x^2 := by
  induction f generalizing x y with
  | zero => simp
  | succ f ih =>
    rw [Nat.mul_succ, pow_add, mul_comm, show (2:ℕ)^2 = 4 from rfl] at h ⊢
    have hv : (x^2+y^2)%4 = 0 := Nat.mod_eq_zero_of_dvd ((dvd_mul_right _ _).trans h)
    rw [Nat.add_mod, sq_four, sq_four] at hv
    obtain ⟨a,rfl⟩ : 2 ∣ x := by omega
    obtain ⟨b,rfl⟩ : 2 ∣ y := by omega
    rw [mul_pow, mul_pow, ← mul_add, show (2:ℕ)^2 = 4 from rfl,
      Nat.mul_dvd_mul_iff_left (by decide : 0 < 4)] at h
    rw [mul_pow]
    exact Nat.mul_dvd_mul_left _ (ih a b h)

lemma two_divisor (A : Cut N i) (hn : 2^(2*f) ∣ N) : 2^(2*f) ∣ 10^i*A.b^2 := by
  by_cases hi : i%2 = 1
  · apply odd_width_divisor A Nat.prime_two _ hi hn
    rw [show 10 = (2:ℕ)*5 by decide, Nat.factorization_mul (by decide) (by decide),
      Finsupp.add_apply, Nat.prime_two.factorization_self,
      Nat.factorization_eq_zero_of_not_dvd (by decide : ¬(2:ℕ) ∣ 5)]
  · have he : 10^i*A.b^2 = (10^(i/2)*A.b)^2 := by
      rw [mul_pow, ← pow_mul, show i/2*2=i by omega]
    rw [he]
    apply two_squares _ _ A.y
    rw [← he, ← A.split]
    exact hn

private lemma factor_ten {a : ℕ} (ha : a ≠ 0) (ht : (10:ℕ).factorization p = 1) :
    (10^i*a^2).factorization p = i+2*a.factorization p := by
  rw [Nat.factorization_mul (by positivity : (10:ℕ)^i ≠ 0) (pow_ne_zero _ ha),
    Finsupp.add_apply, val_sq, Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul,
    ht, mul_one]

lemma gap_divisor (A : Cut N i) (B : Cut N j) (e : i < j) (par : i%2 = j%2)
    (hp : Nat.Prime p) (ht : (10:ℕ).factorization p = 1) (hf : 2*f ≤ j)
    (hd : p^(2*f) ∣ 10^i*A.b^2) {h : ℕ} (hh : 0 < h)
    (eq : A.b = 10^((j-i)/2)*B.b+h) : p^(2*f) ∣ 10^i*h^2 := by
  have ha := A.pos
  have hb := B.pos
  let u := 10^((j-i)/2)*B.b
  have hu : u ≠ 0 := by dsimp [u]; positivity
  have hv : (j-i)/2 ≤ u.factorization p := by
    dsimp [u]
    rw [Nat.factorization_mul (by positivity) hb.ne', Finsupp.add_apply,
      Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul, ht, mul_one]
    omega
  rw [hp.pow_dvd_iff_le_factorization (by positivity), factor_ten ha.ne' ht] at hd
  have hd' : p^(f-i/2) ∣ A.b := (hp.pow_dvd_iff_le_factorization ha.ne').mpr (by omega)
  have hu' : p^(f-i/2) ∣ u := (hp.pow_dvd_iff_le_factorization hu).mpr (by omega)
  rw [eq] at hd'
  have hh' := (Nat.dvd_add_right hu').mp hd'
  rw [hp.pow_dvd_iff_le_factorization hh.ne'] at hh'
  rw [hp.pow_dvd_iff_le_factorization (by positivity), factor_ten hh.ne' ht]
  omega

-- The remaining prime contributes at least a factor 4 to the
-- squared prefix gap. The suffix bound is then strictly too small.
lemma incompatible {q : ℕ} (A : Cut N i) (B : Cut N j) (C : Cut N l) (D : Cut N n)
    (e : i < j) (d : l < n) (par : i%2 = j%2)
    (hp : Nat.Prime p) (ht : (10:ℕ).factorization p = 1) (hq : q ∣ 10)
    (cop : q.Coprime p) (h4 : 4 ≤ q^i)
    (hf : 2*f ≤ j) (hd : p^(2*f) ∣ 10^i*A.b^2)
    (hs : 10^j ≤ 2*(D.y+C.y)*p^f) : False := by
  obtain ⟨h,hh,eq,hg⟩ := prefix_gap A B e par
  have hu := gap_divisor A B e par hp ht hf hd hh eq
  have hv : q^i ∣ 10^i*h^2 := dvd_mul_of_dvd_left (pow_dvd_pow_of_dvd hq i) _
  have hl : 4*p^(2*f) ≤ 10^i*h^2 :=
    (Nat.mul_le_mul_right _ h4).trans
      (Nat.le_of_dvd (by positivity) ((cop.pow _ _).mul_dvd_of_dvd_of_dvd hv hu))
  have hs' : (10^j)^2 < 2*(10^i*h^2)*N := by
    calc
      _ ≤ (2*(D.y+C.y)*p^f)^2 := Nat.pow_le_pow_left hs _
      _ = (2*(D.y+C.y))^2 * p^(2*f) := by rw [mul_pow, ← pow_mul, mul_comm f 2]
      _ < 8*N*p^(2*f) := by
        have : 0 < p := hp.pos
        exact Nat.mul_lt_mul_of_pos_right
          ((sum_bound C D d).trans (Nat.mul_lt_mul_of_pos_left D.below (by decide))) (by positivity)
      _ = 2*(4*p^(2*f))*N := by ring
      _ ≤ _ := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ hl)
  exact (lt_asymm hg hs')

lemma early_parity (A : Cut N i) (B : Cut N j) (C : Cut N l) (D : Cut N n)
    (e : i < j) (d : j < l) (g : l < n) (hn : ¬5 ∣ N) : i%2 ≠ j%2 := by
  intro par
  obtain ⟨f,hf,hv,hs⟩ := five_unit_estimate B C D d g hn
  have ht : (10:ℕ).factorization 2 = 1 := by
    rw [show 10 = (2:ℕ)*5 by decide, Nat.factorization_mul (by decide) (by decide),
      Finsupp.add_apply, Nat.prime_two.factorization_self,
      Nat.factorization_eq_zero_of_not_dvd (by decide : ¬(2:ℕ) ∣ 5)]
  have h4 : 4 ≤ 5^i := le_trans (by decide : (4:ℕ) ≤ 5^1)
    (Nat.pow_le_pow_right (by decide) A.width)
  exact incompatible A B C D e g par Nat.prime_two ht (by decide) (by decide) h4 hf
    (two_divisor A hv) hs

lemma early_odd (A : Cut N i) (B : Cut N j) (C : Cut N l) (D : Cut N n)
    (e : i < j) (d : j < l) (g : l < n) (hn : ¬2 ∣ N) (h5 : 5 ∣ N)
    (hi : i%2 = 1) (hj : j%2 = 1) : False := by
  obtain ⟨f,hf,hv,-,-,hs⟩ := odd_estimates B C D d g hn
  have ht : (10:ℕ).factorization 5 = 1 := by
    rw [show 10 = (2:ℕ)*5 by decide, Nat.factorization_mul (by decide) (by decide),
      Finsupp.add_apply, p5.factorization_self, Nat.factorization_eq_zero_of_lt (by decide : 2 < 5)]
  have hi2 : 2 ≤ i := by
    have hy : 5 ∣ A.y := p5.dvd_of_dvd_pow ((A.suffix (by decide)).mp h5)
    have hb := (Nat.pow_le_pow_left (Nat.le_of_dvd A.ypos hy) 2).trans_lt A.upper
    by_contra! h
    have h' := Nat.pow_le_pow_right (n := 10) (by decide) (show i ≤ 1 by omega)
    omega
  have h4 : 4 ≤ 2^i := Nat.pow_le_pow_right (by decide : 0 < 2) hi2
  apply incompatible A B C D e g (hi.trans hj.symm) p5 ht (by decide) (by decide) h4 hf
    (odd_width_divisor A p5 ht hi hv)
  calc
    _ = 2^j*5^(j-f)*5^f := by
        rw [ten_pow, mul_assoc, Nat.pow_sub_mul_pow 5 (show f ≤ j by omega)]
    _ ≤ _ := Nat.mul_le_mul_right _ hs

private lemma combine {a : ℕ} (hf : f ≤ m) :
    (2^a*5^f)*(2^m*5^(m-f)) = 2^a*10^m := by
  calc
    _ = 2^a*(2^m*(5^(m-f)*5^f)) := by ring
    _ = _ := by rw [Nat.pow_sub_mul_pow 5 hf, ten_pow]

-- An integer version of log₁₀ 2 > 3/10.
private lemma log_compare {a b c : ℕ} (h : 2^a*10^b < 10^c) :
    3*a+10*b < 10*c := by
  apply (Nat.pow_lt_pow_iff_right (by decide : (1:ℕ) < 10)).mp
  rw [pow_add, pow_mul, mul_comm 10 b, pow_mul, mul_comm 10 c, pow_mul]
  calc
    _ ≤ ((2^10)^a)*(10^b)^10 :=
      Nat.mul_le_mul_right _ (Nat.pow_le_pow_left (by decide : (10:ℕ)^3 ≤ 2^10) _)
    _ = (2^a*10^b)^10 := by rw [mul_pow, ← pow_mul, ← pow_mul 2, mul_comm 10 a]
    _ < _ := Nat.pow_lt_pow_left h (by decide)

lemma odd_width_bound (A : Cut N m) (B : Cut N l) (C : Cut N n)
    (e : m < l) (d : l < n) (hn : ¬2 ∣ N) : 178*m < 130*n+160 := by
  obtain ⟨f,hf,-,u,v,w⟩ := odd_estimates A B C e d hn
  have fm : f ≤ m := by omega
  have hl : (2*(B.y+A.y))^2 < 10^(l+1) := by
    rw [pow_succ]
    exact (sum_bound A B e).trans_le (by omega)
  have hk : (2*(C.y+B.y))^2 < 10^(n+1) := by
    rw [pow_succ]
    exact (sum_bound B C d).trans_le (by omega)
  have ha : 2^l*10^m < 10^(n+1) := by
    rw [← combine (a := l) fm]
    exact (Nat.mul_le_mul v w).trans_lt (by rwa [← sq])
  have hb : 2^(m*2)*10^(m*2) < 10^(l+1+(n+1)) := by
    rw [pow_mul, pow_mul, ← mul_pow, ← combine (a := m) fm, pow_add]
    apply lt_of_le_of_lt (Nat.pow_le_pow_left (Nat.mul_le_mul u w) 2)
    rw [mul_pow]
    exact Nat.mul_lt_mul_of_lt_of_lt hl hk
  have h₁ := log_compare ha
  have h₂ := log_compare hb
  omega

lemma no_five_unit (A : Cut N i) (B : Cut N j) (C : Cut N k) (D : Cut N l) (E : Cut N n)
    (a : i < j) (b : j < k) (c : k < l) (d : l < n) (hn : ¬5 ∣ N) : False := by
  have ij := early_parity A B D E a (b.trans c) d hn
  have ik := early_parity A C D E (a.trans b) c d hn
  have jk := early_parity B C D E b c d hn
  omega

private lemma parity_chain (A : Cut N i) (B : Cut N j) (C : Cut N k) (D : Cut N n)
    (a : i < j) (b : j < k) (x : i%2 = 0) (y : j%2 = 0) (z : k%2 = 0) :
    3*n+4 ≤ 4*k := by
  have h₁ := jump A B D a (x.trans y.symm)
  have h₂ := jump B C D b (y.trans z.symm)
  have hi := A.width
  omega

lemma no_six_odd (A : Cut N i) (B : Cut N j) (C : Cut N k)
    (D : Cut N m) (E : Cut N l) (F : Cut N n) (a : i < j) (b : j < k) (c : k < m)
    (d : m < l) (e : l < n) (hn : ¬2 ∣ N) (h5 : 5 ∣ N) : False := by
  have h := odd_width_bound D E F d e hn
  have ij := early_odd A B E F a (b.trans (c.trans d)) e hn h5
  have ik := early_odd A C E F (a.trans b) (c.trans d) e hn h5
  have im := early_odd A D E F (a.trans (b.trans c)) d e hn h5
  have jk := early_odd B C E F b (c.trans d) e hn h5
  have jm := early_odd B D E F (b.trans c) d e hn h5
  have km := early_odd C D E F c d e hn h5
  have ijk := parity_chain A B C F a b
  have ijm := parity_chain A B D F a (b.trans c)
  have ikm := parity_chain A C D F (a.trans b) c
  have jkm := parity_chain B C D F b c
  have low : 3*n+4 ≤ 4*m := by
    by_cases xi : i%2 = 1
    · exact jkm (by by_contra hp; exact ij xi (by omega)) (by by_contra hp; exact ik xi (by omega)) (by by_contra hp; exact im xi (by omega))
    by_cases xj : j%2 = 1
    · exact ikm (by omega) (by by_contra hp; exact jk xj (by omega)) (by by_contra hp; exact jm xj (by omega))
    by_cases xk : k%2 = 1
    · exact ijm (by omega) (by omega) (by by_contra hp; exact km xk (by omega))
    exact (ijk (by omega) (by omega) (by omega)).trans (by omega)
  omega

lemma Cut.ends_zero (A : Cut N i) (h : 10 ∣ N) : 10 ∣ A.y ∧ 2 < i := by
  have h₂ : 2 ∣ A.y := Nat.prime_two.dvd_of_dvd_pow
    ((A.suffix (by decide)).mp ((by decide : (2:ℕ) ∣ 10).trans h))
  have h₅ : 5 ∣ A.y := p5.dvd_of_dvd_pow
    ((A.suffix (by decide)).mp ((by decide : (5:ℕ) ∣ 10).trans h))
  have hy : 10 ∣ A.y :=
    (by decide : Nat.Coprime 2 5).mul_dvd_of_dvd_of_dvd h₂ h₅
  have hs := (Nat.pow_le_pow_left (Nat.le_of_dvd A.ypos hy) 2).trans_lt A.upper
  exact ⟨hy, (Nat.pow_lt_pow_iff_right (by decide : (1:ℕ) < 10)).mp hs⟩

def Cut.strip (A : Cut N i) (h : 10 ∣ N) : Cut (N/100) (i-2) := by
  let u := A.y/10
  have hu : A.y = 10*u := (Nat.mul_div_cancel' (A.ends_zero h).1).symm
  have hi := (A.ends_zero h).2
  have ht : 10^i = 100*10^(i-2) := by
    rw [show 100 = (10:ℕ)^2 by decide, ← pow_add, Nat.add_sub_of_le hi.le]
  refine ⟨A.b,u,A.pos,by omega,?_,?_,?_⟩
  · have hl := A.lower
    rw [hu,mul_pow,ht,show (10:ℕ)^2=100 by decide] at hl
    omega
  · have hb := A.upper
    rw [hu,mul_pow,ht,show (10:ℕ)^2=100 by decide] at hb
    omega
  · have hs := A.split
    rw [hu,mul_pow,ht,show (10:ℕ)^2=100 by decide,mul_assoc,← mul_add] at hs
    exact (congrArg (fun t => t/100) hs).trans (Nat.mul_div_cancel_left _ (by decide))

theorem no_six (A : Cut N i) (B : Cut N j) (C : Cut N k)
    (D : Cut N m) (E : Cut N l) (F : Cut N n) (a : i < j) (b : j < k) (c : k < m)
    (d : m < l) (e : l < n) : False := by
  induction N using Nat.strong_induction_on generalizing i j k m l n with
  | h N ih =>
    by_cases h5 : 5 ∣ N
    · by_cases h2 : 2 ∣ N
      · have h : 10 ∣ N := (by decide : Nat.Coprime 2 5).mul_dvd_of_dvd_of_dvd h2 h5
        have hn := (positive_power i).trans A.below
        have hi := (A.ends_zero h).2
        exact ih (N/100) (Nat.div_lt_self hn (by decide))
          (A.strip h) (B.strip h) (C.strip h) (D.strip h) (E.strip h) (F.strip h)
          (by omega) (by omega) (by omega) (by omega) (by omega)
      · exact no_six_odd A B C D E F a b c d e h2 h5
    · exact no_five_unit A B C D E a b c d h5

/-- A cut position is determined by its suffix width. -/
noncomputable def widths (N : ℕ) : Finset ℕ := by
  classical
  exact (Finset.range N).filter fun m => Nonempty (Cut N m)

noncomputable def A193095 (N : ℕ) : ℕ := (widths N).card

lemma mem_widths : m ∈ widths N ↔ Nonempty (Cut N m) := by
  classical
  rw [widths, Finset.mem_filter, Finset.mem_range]
  exact ⟨And.right, fun h =>
    ⟨h.elim fun A => (Nat.lt_pow_self (by decide : 1 < 10)).trans A.below, h⟩⟩

/-- The filter defining the count uses the usual decimal representation
of the nonzero right square, with no padding. -/
theorem decimal_cut : m ∈ widths N ↔ ∃ b y : ℕ, 0 < b ∧ 0 < y ∧
    (Nat.digits 10 (y^2)).length = m ∧ N = 10^m*b^2+y^2 := by
  rw [mem_widths]
  constructor
  · rintro ⟨A⟩
    refine ⟨A.b,A.y,A.pos,A.ypos,?_,A.split⟩
    have hw := A.width
    have hl := A.lower
    have he : 10^m = (10:ℕ)^(m-1)*10 := by rw [← pow_succ, Nat.sub_add_cancel hw]
    rw [he] at hl
    have hv : 10^(m-1) ≤ A.y^2 := by omega
    have hh : A.y^2 < 10^(m-1+1) := by rw [Nat.sub_add_cancel hw]; exact A.upper
    rw [Nat.length_digits _ _ (by decide) (pow_ne_zero _ A.ypos.ne'),
      Nat.log_eq_of_pow_le_of_lt_pow hv hh, Nat.sub_add_cancel hw]
  · rintro ⟨b,y,hb,hy,he,hs⟩
    rw [Nat.length_digits _ _ (by decide) (pow_ne_zero _ hy.ne')] at he
    refine ⟨⟨b,y,hb,by omega,?_,?_,hs⟩⟩
    · rw [← he, pow_succ', Nat.mul_le_mul_left_iff (by decide : 0 < 10)]
      exact Nat.pow_log_le_self _ (pow_ne_zero _ hy.ne')
    · rw [← he]
      exact Nat.lt_pow_succ_log_self (by decide) _

private lemma ordered_cuts (h : k ≤ A193095 N) :
    ∃ g : Fin k → ℕ, StrictMono g ∧ ∀ a, Nonempty (Cut N (g a)) := by
  let f := (widths N).orderEmbOfFin rfl
  refine ⟨fun a => f (a.castLE h), ?_, ?_⟩
  · exact fun _ _ hab => f.strictMono hab
  · exact fun a => mem_widths.mp ((widths N).orderEmbOfFin_mem rfl (a.castLE h))

/-- The four-cut bound for N coprime to 5. -/
theorem at_most_four (N : ℕ) (hn : ¬5 ∣ N) : A193095 N ≤ 4 := by
  by_contra! h
  obtain ⟨g,inc,valid⟩ := ordered_cuts (k := 5) h
  let A := fun i => Classical.choice (valid i)
  exact no_five_unit (A 0) (A 1) (A 2) (A 3) (A 4)
    (inc (by decide)) (inc (by decide)) (inc (by decide)) (inc (by decide)) hn

/-- The unconditional bound on the number of decimal square cuts. -/
theorem at_most_five (N : ℕ) : A193095 N ≤ 5 := by
  by_contra! h
  obtain ⟨g,inc,valid⟩ := ordered_cuts (k := 6) h
  let A := fun i => Classical.choice (valid i)
  exact no_six (A 0) (A 1) (A 2) (A 3) (A 4) (A 5)
    (inc (by decide)) (inc (by decide)) (inc (by decide)) (inc (by decide)) (inc (by decide))

/-- Appending two zeros shifts every cut width by two. -/
theorem append_zeros (N : ℕ) : A193095 (100*N) = A193095 N := by
  have he : widths (100*N) = (widths N).image (fun i => i+2) := by
    ext i
    rw [Finset.mem_image,mem_widths]
    constructor
    · rintro ⟨A⟩
      have h : 10 ∣ 100*N := dvd_mul_of_dvd_left (by decide) _
      have hm := (A.ends_zero h).2
      have hb : Nonempty (Cut (100*N/100) (i-2)) := ⟨A.strip h⟩
      rw [Nat.mul_div_cancel_left _ (by decide : 0 < 100)] at hb
      exact ⟨i-2,mem_widths.mpr hb,by omega⟩
    · rintro ⟨m,hm,rfl⟩
      obtain ⟨A⟩ := mem_widths.mp hm
      have h : (10:ℕ)^(m+2) = 100*10^m := by rw [pow_add,mul_comm]; rfl
      refine ⟨⟨A.b,10*A.y,A.pos,by omega,?_,?_,?_⟩⟩
      · have := A.lower
        rw [h,mul_pow,show (10:ℕ)^2=100 by decide]
        omega
      · rw [h,mul_pow]
        exact Nat.mul_lt_mul_of_pos_left A.upper (by decide : 0 < 100)
      · rw [h,mul_pow,mul_assoc,show (10:ℕ)^2=100 by decide,← mul_add,← A.split]
  unfold A193095
  rw [he]
  exact Finset.card_image_of_injective _ fun _ _ h => Nat.add_right_cancel h

/-! ## An unbounded primitive family with exactly two cuts

In the construction with outer blocks 16 take R = 111 and S = 91.
We use n = 303 + 1212k, so the same residue modulo 101² works
throughout the family. -/

private lemma mod101_zero (x y : ℕ) (h : 101 ∣ x^2 + 10*y^2) :
    101 ∣ x ∧ 101 ∣ y := by
  have small : ∀ i j : Fin 101,
      (i.val^2 + 10*j.val^2)%101 = 0 → i.val = 0 ∧ j.val = 0 := by
    decide +kernel
  have he := Nat.mod_eq_zero_of_dvd h
  have hm : (x%101)^2 + 10*(y%101)^2 ≡ x^2 + 10*y^2 [MOD 101] :=
    ((Nat.mod_modEq x 101).pow 2).add (((Nat.mod_modEq y 101).pow 2).mul_left 10)
  have hs := small ⟨x%101,Nat.mod_lt _ (by decide)⟩ ⟨y%101,Nat.mod_lt _ (by decide)⟩
    (Eq.trans hm he)
  exact ⟨Nat.dvd_of_mod_eq_zero hs.left, Nat.dvd_of_mod_eq_zero hs.right⟩

lemma Cut.even_of_101 (A : Cut N m) (h₁ : 101 ∣ N) (h₂ : ¬10201 ∣ N) :
    m%2 = 0 := by
  by_contra hn
  have he : N = A.y^2+10*(10^(m/2)*A.b)^2 := by
    conv => lhs; rw [A.split]
    rw [mul_pow, ← pow_mul, ← mul_assoc, ← pow_succ',
        show (m/2)*2+1=m by omega, add_comm]
  rw [he] at h₁
  obtain ⟨hy,hb⟩ := mod101_zero _ _ h₁
  apply h₂
  rw [he]
  exact dvd_add (pow_dvd_pow_of_dvd hy 2) (dvd_mul_of_dvd_right (pow_dvd_pow_of_dvd hb 2) _)

-- Use the common modulus 10 · 10101 · 101² for the root denominator,
-- the last digit of V and the valuation test at 101.
private lemma scale_303 (k : ℕ) :
    10^(303+1212*k) % 1030403010 = 499899490 := by
  induction k with
  | zero => decide +kernel
  | succ k ih =>
    rw [show 303+1212*(k+1) = 303+1212*k+1212 by omega, pow_add, Nat.mul_mod, ih]
    decide +kernel

-- An intermediate even width 2l stays at least five digit pairs
-- below the larger width by the congruence at 5.
private lemma room_for_prefix (hn : 32 ≤ n)
    (hs : 5^(2*l) < 2*10^n) : l+5 ≤ n := by
  by_contra! he
  have hp : 2*10^5 ≤ 2^l := by
    apply le_trans (b := (2:ℕ)^18)
    · decide
    · exact Nat.pow_le_pow_right (by decide) (by omega)
  apply hs.not_ge
  calc
    _ ≤ 2*10^(5+l) := Nat.mul_le_mul_left 2
        (Nat.pow_le_pow_right (by decide) (by omega))
    _ = 2*10^5*10^l := by rw [pow_add, mul_assoc]
    _ ≤ 2^l*10^l := Nat.mul_le_mul_right (10^l) hp
    _ = (2*10)^l := by rw [mul_pow]
    _ ≤ _ := by rw [pow_mul]; exact Nat.pow_le_pow_left (by decide) _

-- V and X are the prefix roots scaled to the same decimal length.
-- If V-X is small then its multiple by 10101 lies in the first
-- residue interval modulo 10^l, where the residue is at most 8080.
private lemma separated {V X : ℕ} (hl : l+5 ≤ n) (hv : V ≥ 10^n)
    (he : 10101*V = 41204*10^n+8080) (hx : 10^l ∣ X) (hlt : X < V)
    (hs : V^2 < X^2+10^(2*l)) : False := by
  obtain ⟨d,hd⟩ := Nat.exists_eq_add_of_le hlt.le
  have hdpos : 0 < d := by omega
  have hdv : V*d < 10^l*10^l := by
    rw [show 2*l=l+l by omega,pow_add] at hs
    rw [hd] at hs ⊢
    nlinarith only [hs,Nat.zero_le (X*d)]
  have small : 10101*d < 10^l := by
    have hh : 10101*10^l ≤ V := by
      apply le_trans _ hv
      calc
        _ ≤ 10^5*10^l := Nat.mul_le_mul_right _ (by decide)
        _ = 10^(5+l) := (pow_add 10 5 l).symm
        _ ≤ _ := Nat.pow_le_pow_right (by decide) (by omega)
    apply Nat.lt_of_mul_lt_mul_right (a := 10^l)
    rw [mul_right_comm]
    exact lt_of_le_of_lt (Nat.mul_le_mul_right d hh) hdv
  have h₁ : 10^l ∣ 10101*X := dvd_mul_of_dvd_right hx _
  have h₂ : 10^l ∣ 41204*10^n :=
    dvd_mul_of_dvd_right (Nat.pow_dvd_pow _ (by omega)) _
  rw [hd,mul_add] at he
  have heq := congrArg (fun t => t % 10^l) he
  rw [Nat.add_mod, Nat.mod_eq_zero_of_dvd h₁, zero_add, Nat.mod_mod,
      Nat.mod_eq_of_lt small, Nat.add_mod, Nat.mod_eq_zero_of_dvd h₂, zero_add,
      Nat.mod_mod] at heq
  have := Nat.mod_le 8080 (10^l)
  omega

private lemma exact_pair {V U : ℕ} (hn : 32 ≤ n)
    (hv : 10 ∣ V) (he : 10101*V = 41204*10^n+8080)
    (hvlo : 10^n ≤ V) (hulo : 10^(2*n) ≤ 10*U^2) (hu : U^2 < 10^(2*n))
    (hV : N = V^2 + 16) (hU : N = 10^(2*n)*4^2 + U^2)
    (h₁ : 101 ∣ N) (h₂ : ¬10201 ∣ N) :
    widths N = {2,2*n} := by
  revert he h₁ h₂
  obtain ⟨b,hb⟩ := hv
  have bv : 0 < V := lt_of_lt_of_le (by positivity) hvlo
  have bp : 0 < b := by
    by_contra! hh
    rw [Nat.eq_zero_of_le_zero hh, mul_zero] at hb
    exact bv.ne' hb
  have hsA : N = 10^2*b^2 + 4^2 := by rw [hV,hb,mul_pow, show (4:ℕ)^2 = 16 by decide]
  have A : Cut N 2 := ⟨b,4,bp,by decide,by decide,by decide,hsA⟩
  have B : Cut N (2*n) := ⟨4,U,by decide,by omega,hulo,hu,hU⟩
  have len : N < 10^(2*n+2) := by
    rw [hU,pow_add,show (4:ℕ)^2=16 by decide,show (10:ℕ)^2=100 by decide]
    omega
  have unit : ¬5 ∣ N := by
    rw [hV,hb,mul_pow]
    have h : 5 ∣ (10:ℕ)^2*b^2 := dvd_mul_of_dvd_left (by decide) _
    rw [Nat.dvd_add_right h]
    decide
  intro he h₁ h₂
  ext m
  simp only [Finset.mem_insert,Finset.mem_singleton,mem_widths]
  constructor
  · rintro ⟨C⟩
    have hc := C.even_of_101 h₁ h₂
    clear h₁ h₂
    have ml := (Nat.pow_lt_pow_iff_right (by decide : (1:ℕ)<10)).mp (C.below.trans len)
    have hw := C.width
    by_contra! h
    revert he
    have e : 2 < m := by omega
    have f : m < 2*n := by omega
    obtain ⟨l,rfl⟩ : ∃ l, m=2*l := ⟨m/2,by omega⟩
    have sy : 5^(2*l) < 2*10^n := by
      have sig := unit_five C B f unit
      have cy := C.increasing B f
      have bylt : B.y < 10^n := by
        have h := B.upper
        rw [show (10:ℕ)^(2*n) = (10^n)^2 by rw [mul_comm 2 n,pow_mul]] at h
        exact (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp h
      rw [two_mul (10^n)]
      exact lt_of_le_of_lt (sig.bound cy) (Nat.add_lt_add bylt (cy.trans bylt))
    clear unit hc hw f ml len h
    have hy : 16 < C.y^2 := by
      have h0 := Nat.pow_le_pow_right (n:=10) (by decide) (show 3 ≤ 2*l by omega)
      have h1 := h0.trans C.lower
      norm_num at h1
      omega
    have split : V^2+16 = (10^l*C.b)^2+C.y^2 := by
      rw [mul_pow,←pow_mul,mul_comm l 2]
      exact hV.symm.trans C.split
    have lt : 10^l*C.b < V :=
      (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp (by omega)
    have gap : V^2 < (10^l*C.b)^2 + 10^(2*l) := by have := C.upper; omega
    intro he
    exact separated (room_for_prefix hn sy) hvlo he (dvd_mul_right _ _) lt gap
  · rintro (rfl|rfl)
    · exact ⟨A⟩
    · exact ⟨B⟩

/-- There is a primitive integer with cuts precisely at 2 and 2n for
every n in the progression 303, 1515, 2727, ... . -/
theorem primitive_pair (k : ℕ) :
    ∃ N : ℕ, 10^(2*(303+1212*k)) < N ∧ ¬10 ∣ N ∧
      widths N = {2,2*(303+1212*k)} := by
  let n := 303+1212*k
  let t := 10^n / 1030403010
  have ht : 10^n = 499899490+1030403010*t := by
    have hd := Nat.mod_add_div (10^n) 1030403010
    rw [show 10^n%1030403010 = 499899490 from scale_303 k] at hd
    exact hd.symm
  -- Clear the denominator in V = (41204·10^n + 8080)/10101
  -- and U = (8080·10^n + 41204)/10101 using the residue above.
  let V := 2039190040+41204*102010*t
  let U := 399880004+8080*102010*t
  let N := V^2+16
  have hv : 10 ∣ V := by unfold V; omega
  have he : 10101*V = 41204*10^n+8080 := by rw [ht]; unfold V; ring
  have hvlo : 10^n ≤ V := by omega
  have up : U < 10^n := by rw [ht]; unfold U; omega
  have lo : 10^n ≤ 2*U := by rw [ht]; unfold U; omega
  have hs : 10^(2*n) = ((10:ℕ)^n)^2 := by rw [mul_comm 2 n, pow_mul]
  have hu : U^2 < 10^(2*n) := hs.symm ▸ Nat.pow_lt_pow_left up (by decide : (2:ℕ) ≠ 0)
  have hulo : 10^(2*n) ≤ 10*U^2 := by
    rw [hs]
    apply le_trans (Nat.pow_le_pow_left lo 2)
    rw [mul_pow]
    norm_num
    omega
  have hU : N = 10^(2*n)*4^2+U^2 := by
    rw [hs,ht]
    unfold N V U
    ring
  have hmod : N % 10201 = 3737 := by
    unfold N
    rw [Nat.add_mod,Nat.pow_mod,show V % 10201 = 10140 by unfold V; omega]
  have hN : ¬10 ∣ N := by
    have hd : 10 ∣ V^2 := dvd_pow hv (by decide)
    unfold N
    rw [Nat.dvd_add_right hd]
    decide
  have hn : 32 ≤ n := by unfold n; omega
  refine ⟨N,?_,hN,exact_pair hn hv he hvlo hulo hu rfl hU ?_ ?_⟩
  · change 10^(2*n) < N
    rw [hU,show (4:ℕ)^2=16 by decide]
    have : 0 < 10^(2*n) := by positivity
    omega
  · omega
  · omega

/-- A038670 contains arbitrarily large terms with a nonzero final digit. -/
theorem unbounded_two (K : ℕ) : ∃ N : ℕ, K < N ∧ ¬10 ∣ N ∧ A193095 N = 2 := by
  obtain ⟨N,hN,hn,hw⟩ := primitive_pair K
  have hk : 2*(303+1212*K) < 10^(2*(303+1212*K)) := Nat.lt_pow_self (by decide)
  refine ⟨N,by omega,hn,?_⟩
  have h : 2 ≠ 2*(303+1212*K) := by omega
  simp [A193095,hw,h]

#print axioms append_zeros
#print axioms decimal_cut
#print axioms at_most_four
#print axioms at_most_five
#print axioms primitive_pair
#print axioms unbounded_two

end SquareCuts
