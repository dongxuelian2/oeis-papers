import Denominator
import Mathlib.Tactic.FieldSimp

/-!
# Compression for any list of consecutive runs

The word is defined by the ordinary append recurrence. Encoding weights
the two endpoints of each run by an arbitrary function of the number
of digits to the right. Setting the weights equal to 1 gives the word,
and setting the weights to zero above any cutoff strictly below its
length gives a rational number with the denominator obstruction.

In the paper the weights are X^(n_t) at X = 1 and X = 0 respectively.
The result holds for every ordering of the given runs.
-/

namespace Kashihara.Runs
open Finset

structure Run where
  width : ℕ
  positive : 0 < width
  start : ℕ
  count : ℕ

def chunk (w u : ℕ) : ℕ → ℕ
  | 0 => 0
  | n+1 => 10^w * chunk w u n + (u+n)

def endpoint (w u : ℕ) : ℚ :=
  let c := (10:ℚ)^w - 1
  ((u:ℚ)*c + 1)/c^2

private lemma nonzero {w : ℕ} (hw : 0 < w) : (10:ℚ)^w - 1 ≠ 0 :=
  ne_of_gt (sub_pos.mpr (one_lt_pow₀ (by norm_num) hw.ne'))

lemma endpoint_step {w : ℕ} (hw : 0 < w) (u : ℕ) :
    10^w * endpoint w u - endpoint w (u+1) = u := by
  have h := nonzero hw
  unfold endpoint
  push_cast
  field_simp
  ring

theorem telescope {w : ℕ} (hw : 0 < w) (u n : ℕ) :
    (chunk w u n : ℚ) =
      10^(w*n) * endpoint w u - endpoint w (u+n) := by
  induction n with
  | zero => simp [chunk]
  | succ n ih =>
    rw [chunk, Nat.mul_succ, pow_add, ← Nat.add_assoc]
    push_cast
    rw [ih]
    have h := endpoint_step hw (u+n)
    rw [Nat.add_assoc u n 1] at h
    push_cast at h
    linarith

def digits : List Run → ℕ
  | [] => 0
  | r :: rs => digits rs + r.width*r.count

def word : List Run → ℕ
  | [] => 0
  | r :: rs => 10^(digits rs) * chunk r.width r.start r.count + word rs

def encode (f : ℕ → ℚ) : List Run → ℚ
  | [] => 0
  | r :: rs =>
    10^(digits (r :: rs)) * endpoint r.width r.start * f (digits (r :: rs)) -
    10^(digits rs) * endpoint r.width (r.start+r.count) * f (digits rs) + encode f rs

theorem full (f : ℕ → ℚ) (rs : List Run)
    (h : ∀ t, t ≤ digits rs → f t = 1) : encode f rs = word rs := by
  induction rs with
  | nil => simp [word, encode]
  | cons r rs ih =>
    have he : digits rs ≤ digits (r :: rs) := Nat.le_add_right _ _
    rw [encode, word, h _ le_rfl, h _ he, ih (fun t ht => h t (ht.trans he))]
    push_cast
    rw [telescope r.positive, digits, pow_add]
    ring

def keep (bound t : ℕ) : ℚ := if t ≤ bound then 1 else 0

theorem partial_formula (rs : List Run) (q : ℕ) (hq : q < digits rs) :
    ∃ i a : ℕ, ∃ S v : ℤ, 0 < i ∧
      encode (keep q) rs = partialValue i a S v := by
  induction rs with
  | nil => simp [digits] at hq
  | cons r rs ih =>
    rw [encode, show keep q (digits (r :: rs)) = 0 from if_neg (not_le.mpr hq)]
    by_cases hr : digits rs ≤ q
    · have h := full (keep q) rs (fun t ht => if_pos (ht.trans hr))
      rw [h, show keep q (digits rs) = 1 from if_pos hr]
      refine ⟨r.width,digits rs,word rs,r.start+r.count,r.positive,?_⟩
      have hc := nonzero r.positive
      unfold partialValue endpoint
      dsimp
      push_cast
      field_simp
      ring
    · rw [show keep q (digits rs) = 0 from if_neg hr, mul_zero, mul_zero, sub_zero, zero_add]
      exact ih (lt_of_not_ge hr)

/-- The conclusion uses exactly the ratio of the constant and full
evaluations given by a factorization of the compressed polynomial. -/
theorem compression_survives {ι : Type*} {p : ℕ} (hp : p.Prime)
    (rs : List Run) (q : ℕ) (hq : q < digits rs)
    (y : ℚ) (J : Finset ι) (ratio : ι → ℚ) (m : ι → ℕ)
    (hyp : (word rs : ℚ) = y^p)
    (fac : encode (keep q) rs = encode (fun _ => 1) rs * ∏ j ∈ J, ratio j ^ m j) :
    ∃ j ∈ J, p.Coprime (m j) := by
  obtain ⟨i,a,S,v,hi,h⟩ := partial_formula rs q hq
  rw [h, full _ _ (fun _ _ => rfl), hyp] at fac
  exact surviving_factor hi hp a S v y J ratio m fac

end Kashihara.Runs
#print axioms Kashihara.Runs.compression_survives
