import Valuations
import Mathlib.Data.Nat.Log

/-!
# The integer in the question

countDigits u n and block u n start at u and take n integers. The
recursion appends their ordinary, unpadded decimal representations.
The initial block in a rotation always has positive length.
-/
namespace Kashihara.Word
open Decimal
variable {d m k u n r w R q : ℕ}

def width (a : ℕ) := Nat.log 10 a + 1

def countDigits (u : ℕ) : ℕ → ℕ
  | 0 => 0
  | n+1 => countDigits u n + width (u+n)

def block (u : ℕ) : ℕ → ℕ
  | 0 => 0
  | n+1 => 10^width (u+n) * block u n + (u+n)

def rotation (m k : ℕ) := 10^(countDigits 1 k)*block (k+1) (m-k) + block 1 k

lemma decimal_width {i z : ℕ} (hl : 10^i ≤ z) (hu : z < 10^(i+1)) :
    width z = i+1 := by
  rw [width,Nat.log_eq_of_pow_le_of_lt_pow hl hu]

lemma step_digits (h : n+1 < 10^d) :
    digitsThrough d (n+1) = digitsThrough d n + width (n+1) := by
  induction d with
  | zero => simp at h
  | succ d ih =>
    rw [digitsThrough,digitsThrough]
    rcases lt_or_ge (n+1) (10^d) with h₀|h₀
    · rw [ih h₀,show min (10^(d+1)) (n+1+1)-10^d = 0 by omega,
        show min (10^(d+1)) (n+1)-10^d = 0 by omega]
      simp
    · rw [decimal_width h₀ h,saturated (by omega : 10^d ≤ n+1+1),saturated h₀,
        min_eq_right (by omega),min_eq_right (by omega),
        show n+1+1-10^d = n+1-10^d +1 by omega,Nat.mul_add]
      ring

theorem digits_eq (h : n < 10^d) : countDigits 1 n = digitsThrough d n := by
  induction n with
  | zero =>
    simp only [countDigits]
    clear h
    induction d with
    | zero => rfl
    | succ d ih =>
      have hp := Nat.one_le_pow d 10 (by decide)
      rw [digitsThrough,show min (10^(d+1)) (0+1)-10^d = 0 by omega]
      simpa using ih
  | succ n ih =>
    rw [step_digits h,countDigits,ih (by omega),Nat.add_comm 1 n]

lemma join_size (u n r : ℕ) :
    countDigits u (n+r) = countDigits u n + countDigits (u+n) r := by
  induction r with
  | zero => simp [countDigits]
  | succ r ih =>
    rw [← Nat.add_assoc,countDigits,countDigits,ih,Nat.add_assoc u n r,Nat.add_assoc]

lemma join (u n r : ℕ) :
    block u (n+r) = 10^(countDigits (u+n) r)*block u n + block (u+n) r := by
  induction r with
  | zero => simp [block,countDigits]
  | succ r ih =>
    rw [← Nat.add_assoc,block,ih,block,countDigits,Nat.add_assoc u n r,pow_add]
    ring

lemma size_positive (u : ℕ) (hn : 0 < n) : 0 < countDigits u n := by
  cases n with
  | zero => omega
  | succ n => simp [countDigits,width]

lemma block_lt (u n : ℕ) : block u n < 10^countDigits u n := by
  induction n with
  | zero => simp [block,countDigits]
  | succ n ih =>
    have hz : u+n < 10^width (u+n) := Nat.lt_pow_succ_log_self (by decide) _
    rw [block,countDigits,pow_add,mul_comm (10^countDigits u n)]
    have ht := Nat.mul_le_mul_left (10^width (u+n)) (show block u n+1 ≤ _ from ih)
    rw [Nat.mul_add,mul_one] at ht
    omega

lemma block_ge (hu : 0 < u) (hn : 0 < n) : 10^(countDigits u n-1) ≤ block u n := by
  induction n with
  | zero => omega
  | succ n ih =>
    rcases n with _|n
    · simp only [countDigits,block,zero_add,add_zero,mul_zero,width,
         Nat.add_sub_cancel]
      exact Nat.pow_log_le_self _ hu.ne'
    · have h := size_positive u (by omega : 0 < n+1)
      rw [block,countDigits,show countDigits u (n+1) + width (u+(n+1))-1 =
         width (u+(n+1)) + (countDigits u (n+1)-1) by omega,pow_add]
      exact (Nat.mul_le_mul_left _ (ih (by omega))).trans (Nat.le_add_right _ _)

theorem length (hm : m < 10^d) (hk : k < m) :
    10^(digitsThrough d m-1) ≤ rotation m k ∧ rotation m k < 10^digitsThrough d m := by
  have h : countDigits 1 m = countDigits 1 k + countDigits (k+1) (m-k) := by
    simpa [Nat.add_sub_of_le hk.le, Nat.add_comm 1 k] using join_size 1 k (m-k)
  have hn := size_positive (k+1) (by omega : 0 < m-k)
  rw [← digits_eq hm,h,rotation,show countDigits 1 k+countDigits (k+1) (m-k)-1 =
    countDigits 1 k+(countDigits (k+1) (m-k)-1) by omega,pow_add,pow_add]
  constructor
  · exact (Nat.mul_le_mul_left _ (block_ge (by omega) (by omega))).trans (Nat.le_add_right _ _)
  · have e := Nat.mul_le_mul_left (10^countDigits 1 k) (Nat.succ_le_of_lt (block_lt (k+1) (m-k)))
    rw [Nat.mul_succ] at e
    exact lt_of_lt_of_le (Nat.add_lt_add_left (block_lt 1 k) _) e

theorem fixed_width (hw : 0 < w) (hl : 10^(w-1) ≤ u) (ht : u+n ≤ 10^w) :
    block u n = Runs.chunk w u n ∧ countDigits u n = w*n := by
  induction n with
  | zero => simp [block,countDigits,Runs.chunk]
  | succ n ih =>
    have hz : width (u+n) = w := by
      have e := decimal_width (hl.trans (Nat.le_add_right u n))
        (show u+n < 10^(w-1+1) by rw [Nat.sub_add_cancel hw];omega)
      rwa [Nat.sub_add_cancel hw] at e
    obtain ⟨h₁,h₂⟩ := ih (by omega)
    rw [block,countDigits,hz,h₁,h₂,Runs.chunk,Nat.mul_succ]
    exact ⟨rfl,rfl⟩

/-- The block of n integers starting at u occurs q digits from the right. -/
def Occurs (R u n q : ℕ) := ∃ S A : ℕ,
  S < 10^q ∧ R = 10^q*(10^(countDigits u n)*A+block u n)+S

theorem Occurs.split (h : Occurs R u (n+r) q) :
    Occurs R u n (q+countDigits (u+n) r) ∧ Occurs R (u+n) r q := by
  obtain ⟨S,A,hS,h⟩ := h
  rw [join_size,join,pow_add] at h
  constructor
  · refine ⟨10^q * block (u+n) r+S,A,?_,?_⟩
    · have he := Nat.mul_le_mul_left (10^q) (Nat.succ_le_of_lt (block_lt (u+n) r))
      rw [Nat.mul_succ] at he
      rw [pow_add]
      exact lt_of_lt_of_le (Nat.add_lt_add_left hS _) he
    · rw [h,pow_add]
      ring
  · refine ⟨S,10^(countDigits u n)*A + block u n,hS,?_⟩
    rw [h]
    ring

theorem Occurs.last (h : Occurs R u n q) {a : ℕ} (hl : u ≤ a) (hu : a ≤ u+n) :
    Occurs R a (u+n-a) q := by
  have h' : Occurs R u (a-u+(u+n-a)) q := by rwa [show a-u+(u+n-a) = n by omega]
  simpa only [Nat.add_sub_of_le hl] using h'.split.2

lemma final (m k : ℕ) : Occurs (rotation m k) 1 k 0 :=
  ⟨0,block (k+1) (m-k),by simp,by simp [rotation]⟩

lemma initial (m k : ℕ) : Occurs (rotation m k) (k+1) (m-k) (countDigits 1 k) :=
  ⟨block 1 k,0,block_lt _ _,by simp [rotation]⟩

lemma uncut (m : ℕ) : Occurs (rotation m 0) 1 m 0 := by
  simpa [countDigits] using initial m 0

end Kashihara.Word
#print axioms Kashihara.Word.length
#print axioms Kashihara.Word.Occurs.split
