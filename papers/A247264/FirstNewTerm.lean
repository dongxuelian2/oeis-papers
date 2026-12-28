import Mathlib.Data.Nat.Digits.Lemmas
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# The first omitted root in OEIS A247264

Qichao Wang and Daoyu Dong. For n = 6, the two factors of the difference
of squares have product 10^(i+7), where i is the decimal logarithm of
the square rounded down. One factor has the form 2*5^j. We test the
two neighboring powers of 25 by exact integer inequalities.
-/

namespace PrefixSix

def Works (v : ℕ) : Prop :=
  0 < v ∧ ¬10 ∣ v ∧ ∃ w : ℕ, w^2 = 10^6 * 10^(Nat.digits 10 (v^2)).length + v^2

def target := 5^619 * ((5^935-2^2171)+(2^2171-5^935) : ℕ)

def B (i : ℕ) := 10^(i+7)
def T (j : ℕ) := 4*25^j
def gap (i j : ℕ) := (B i-T j + (T j-B i))^2

-- A proposed bracketing exponent. The certificate checks both inequalities.
def guess (i : ℕ) := (i+5)*715338279 / 1000000000 + 1

def reject (i j : ℕ) : Bool :=
  decide (gap i j < 4*T j*10^i ∨ 4*T j*10^(i+1) ≤ gap i j ∨
    (i = 2166 ∧ j = 1554))

def check (i : ℕ) : Bool :=
  let j := guess i
  decide (T j ≤ B i ∧ B i < T (j+1)) && reject i j && reject i (j+1)

set_option maxRecDepth 10000
set_option maxHeartbeats 4000000
set_option exponentiation.threshold 5000

theorem certificate : (List.range 2167).all check = true := by decide +kernel

theorem target_identity : 10^2166 ≤ target^2 ∧ target^2 < 10^2167 ∧
    target % 10 = 5 ∧ gap 2166 1554 = 4*T 1554*target^2 ∧
    (5^1554+2^2171*5^619 : ℕ)^2 = B 2166+target^2 := by decide +kernel


variable {i j v w : ℕ}

lemma factor_form {z : ℕ} (hd : z ∣ B i) (h2 : 2 ∣ z) (h4 : ¬ 4 ∣ z) :
    ∃ j : ℕ, z^2 = T j := by
  obtain ⟨u,hu⟩ := h2
  have hn : ¬ 2 ∣ u := by
    rintro ⟨a,ha⟩
    exact h4 ⟨a, by rw [hu,ha]; ring⟩
  have hc := ((Nat.Prime.coprime_iff_not_dvd (by decide : Nat.Prime 2)).mpr hn).pow_left (i+7)
  have h : u ∣ B i := (show u ∣ z by rw [hu]; exact dvd_mul_left _ _).trans hd
  rw [B, show (10:ℕ) = 2*5 by decide, mul_pow] at h
  obtain ⟨j,_,hj⟩ := (Nat.dvd_prime_pow (by decide : Nat.Prime 5)).mp
    (hc.symm.dvd_of_dvd_mul_left h)
  refine ⟨j,?_⟩
  rw [hu,hj,T,mul_pow,← pow_mul,mul_comm j, pow_mul]
  rfl

lemma five_forced {l r : ℕ} (prod : l*r = B i) (hr : r < 5^(i+7)) : 5 ∣ l := by
  by_contra hn
  have hc := ((Nat.Prime.coprime_iff_not_dvd (by decide : Nat.Prime 5)).mpr hn).pow_left (i+7)
  have hd : 5^(i+7) ∣ l*r := by
    rw [prod, B]
    exact pow_dvd_pow_of_dvd (by decide : 5 ∣ 10) _
  have hh : 0 < r := Nat.pos_of_ne_zero fun e => by
    rw [e,mul_zero] at prod
    exact (show 0 < B i by unfold B; positivity).ne prod
  exact hr.not_ge (Nat.le_of_dvd hh (hc.dvd_of_dvd_mul_left hd))

lemma neighbors (hv : ¬10 ∣ v) (upper : v^2 < 10^(i+1)) (hw : w^2 = B i+v^2) :
    ∃ j, T j < 25*B i ∧ B i < 25*T j ∧ gap i j = 4*T j*v^2 := by
  have bb : B i = 1000000*10^(i+1) := by
    rw [B,show i+7 = 6+(i+1) by omega,pow_add]; rfl
  have h2 : 2*v < w := (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp
    (by nlinarith only [bb,upper,hw,Nat.zero_le (v^2)])
  let l := w-v
  let r := w+v
  have hl : 0 < l := by unfold l; omega
  have hrel : r = l+2*v := by unfold l r; omega
  have hsize : r < 3*l := by unfold l r; omega
  have hw' : w = l+v := by unfold l; omega
  have prod : l*r = B i := by rw [hrel]; rw [hw'] at hw; nlinarith only [hw]
  have hr : r < 5^(i+7) := by
    have e : 8*B i < 25^(i+7) := by
      rw [B, pow_add, pow_add (25:ℕ), mul_left_comm]
      exact lt_of_le_of_lt (Nat.mul_le_mul_right _ (Nat.pow_le_pow_left (by decide : 10 ≤ 25) i))
        (Nat.mul_lt_mul_of_pos_left (by decide) (by positivity))
    apply (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp
    rw [← pow_mul,mul_comm (i+7),pow_mul]
    change r^2 < 25^(i+7)
    nlinarith only [e,prod,Nat.mul_lt_mul_of_pos_right hsize (show 0 < r by omega),
      show 0 < B i by unfold B; positivity]
  have l5 := five_forced prod hr
  have r5 := five_forced ((mul_comm r l).trans prod) (by omega)
  have odd : ¬ 2 ∣ v := by omega
  have p2 : 2 ∣ l*r := by
    rw [prod, B]
    exact dvd_pow (by decide : 2 ∣ 10) (by omega)
  have lr : 2 ∣ l ∧ 2 ∣ r := by
    rcases (Nat.Prime.dvd_mul (by decide : Nat.Prime 2)).mp p2 with h|h <;> omega
  have close : r^2 < 25*B i ∧ B i < 25*l^2 := by
    rw [← prod]
    constructor <;> nlinarith only [Nat.mul_lt_mul_of_pos_left hsize hl,
      Nat.mul_lt_mul_of_pos_right hsize (show 0 < r by omega), Nat.zero_le (l*r),
      Nat.zero_le (l^2)]
  have sqle : l^2 ≤ B i ∧ B i ≤ r^2 := by
    rw [← prod]
    constructor <;> nlinarith only [Nat.mul_le_mul_right r (show l ≤ r by omega),
      Nat.mul_le_mul_right l (show l ≤ r by omega)]
  rcases show ¬ 4 ∣ l ∨ ¬ 4 ∣ r by omega with h|h
  · obtain ⟨j,hj⟩ := factor_form (show l ∣ B i by exact ⟨r,prod.symm⟩) lr.1 h
    refine ⟨j,by omega,by omega,?_⟩
    have e : B i = l^2+2*l*v := by rw [←prod,hrel]; ring
    rw [gap, ← hj, show B i-l^2+(l^2-B i)=2*l*v by omega]; ring
  · obtain ⟨j,hj⟩ := factor_form (show r ∣ B i by rw [←prod]; exact dvd_mul_left _ _) lr.2 h
    refine ⟨j,by omega,by omega,?_⟩
    have e : r^2 = B i+2*r*v := by rw [←prod,hrel]; ring
    rw [gap, ← hj, show B i-r^2+(r^2-B i)=2*r*v by omega]; ring

lemma pin (hi : i < 2167) (lo : 10^i ≤ v^2) (up : v^2 < 10^(i+1))
    (h1 : T j < 25*B i) (h2 : B i < 25*T j)
    (hgap : gap i j = 4*T j*v^2) : i = 2166 ∧ j = 1554 := by
  have hc := List.all_eq_true.mp certificate i (List.mem_range.mpr hi)
  simp only [check, Bool.and_eq_true, decide_eq_true_eq] at hc
  have mono : ∀ a b, a ≤ b → T a ≤ T b := fun _ _ e =>
    Nat.mul_le_mul_left 4 (Nat.pow_le_pow_right (by decide) e)
  have step : ∀ i, T (i+1) = 25*T i := by
    intro i
    rw [T, T, pow_succ]; ring
  have pair : j = guess i ∨ j = guess i+1 := by
    have ha := hc.1.1.1
    have hb := hc.1.1.2
    by_contra! bad
    rcases lt_or_ge j (guess i) with h|h
    · have := mono _ _ (show j+1 ≤ guess i by omega)
      rw [step] at this
      omega
    · have := mono _ _ (show guess i+1+1 ≤ j by omega)
      rw [step] at this
      omega
  have hok : reject i j = true := by rcases pair with e|e <;> rw [e]; exact hc.1.2; exact hc.2
  simp only [reject, decide_eq_true_eq] at hok
  have hp : 0 < 4*T j := by unfold T; positivity
  have := Nat.mul_le_mul_left (4*T j) lo
  have := Nat.mul_lt_mul_of_pos_left up hp
  omega

lemma digit_shift (hv : 0 < v) :
    10^6*10^(Nat.digits 10 (v^2)).length = B (Nat.log 10 (v^2)) := by
  rw [Nat.length_digits _ _ (by decide) (by positivity), ← pow_add,B,
    show 6+(Nat.log 10 (v^2)+1)=Nat.log 10 (v^2)+7 by omega]

theorem least : Works target ∧ ∀ v, Works v → target ≤ v := by
  obtain ⟨tl,tu,tm,tg,tw⟩ := target_identity
  have ht : 0 < target := by omega
  constructor
  · refine ⟨ht,by omega,5^1554+2^2171*5^619,?_⟩
    rw [digit_shift ht, Nat.log_eq_of_pow_le_of_lt_pow tl tu]
    exact tw
  · rintro v ⟨hv,hn,w,hw⟩
    by_contra! h
    let i := Nat.log 10 (v^2)
    have lb : 10^i ≤ v^2 := Nat.pow_log_le_self 10 (by positivity)
    have ub : v^2 < 10^(i+1) := Nat.lt_pow_succ_log_self (by decide) _
    have hi : i < 2167 := (Nat.pow_lt_pow_iff_right (by decide : (1:ℕ) < 10)).mp
      (lt_of_le_of_lt lb ((Nat.pow_lt_pow_left h (by decide)).trans tu))
    rw [digit_shift hv] at hw
    obtain ⟨j,h1,h2,h3⟩ := neighbors hn ub hw
    obtain ⟨a,b⟩ := pin hi lb ub h1 h2 h3
    rw [a,b] at h3
    have eq := Nat.mul_left_cancel (show 0 < 4*T 1554 by unfold T; positivity) (h3.symm.trans tg)
    exact (Nat.pow_lt_pow_left h (by decide : (2:ℕ) ≠ 0)).ne eq

#print axioms certificate
#print axioms least

end PrefixSix
