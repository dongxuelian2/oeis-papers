import Coprimality

/-!
# The common denominator of all Padé coefficients

Factor l! as C*E, where C is any factor coprime to n. We prove that
n^l E clears the coefficients. In particular choose E supported at
the primes dividing n and C the remaining prime-to-n part of l!.
The proof uses integral congruences, including for negative integers.
-/
namespace Kashihara.Marks

def falling (a n : ℤ) : ℕ → ℤ
  | 0 => 1
  | j+1 => falling a n j * (a-n*j)

lemma falling_cast (a n : ℤ) (hn : n ≠ 0) (i : ℕ) :
    (falling a n i : ℚ) = (n:ℚ)^i * i.factorial * binom (a/n) i := by
  have hn' : (n:ℚ) ≠ 0 := by exact_mod_cast hn
  induction i with
  | zero => simp [falling,binom]
  | succ i ih =>
    rw [falling, Nat.factorial_succ, pow_succ]
    push_cast
    rw [ih]
    have h := binom_next ((a:ℚ)/n) i
    calc
      _ = (n:ℚ)^i * n * i.factorial * (binom (a/n) i * ((a:ℚ)/n - i)) := by
        field_simp
      _ = _ := by rw [← h]; ring

lemma falling_at_multiple (u n : ℤ) (i : ℕ) :
    falling (n*u) n i = n^i * i.factorial * Ring.choose u i := by
  induction i with
  | zero => simp [falling]
  | succ i ih =>
    have h := Ring.choose_smul_choose u (Nat.le_succ i)
    rw [Nat.choose_succ_self_right,nsmul_eq_mul,Nat.cast_succ,
        show i.succ - i = 1 by omega,Ring.choose_one_right] at h
    rw [falling,ih,pow_succ,Nat.factorial_succ]
    push_cast
    calc
      _ = n^i * n * i.factorial * (Ring.choose u i * (u-i)) := by ring
      _ = _ := by rw [← h]; ring

lemma falling_congr {a b n C : ℤ} (h : a ≡ b [ZMOD C]) (i : ℕ) :
    falling a n i ≡ falling b n i [ZMOD C] := by
  induction i with
  | zero => exact Int.ModEq.refl 1
  | succ i ih => exact ih.mul (h.sub (Int.ModEq.refl (n*i)))

def raw (a b n : ℤ) (l i : ℕ) :=
  (l.choose i : ℤ) * falling a n i * falling b n (l-i)

theorem raw_divisible {n C : ℤ} {l i : ℕ} (hc : IsCoprime n C)
    (hfac : C ∣ (l.factorial:ℤ)) (hi : i ≤ l) (a b : ℤ) :
    C ∣ raw a b n l i := by
  obtain ⟨u,v,hu⟩ := hc
  have hm (t : ℤ) : t ≡ n * (u*t) [ZMOD C] := by
    rw [Int.modEq_iff_dvd]
    exact ⟨-v*t,by linarith [congrArg (fun z => z*t) hu]⟩
  have he : raw a b n l i ≡ raw (n*(u*a)) (n*(u*b)) n l i [ZMOD C] :=
    ((falling_congr (n:=n) (hm a) i).mul_left _).mul (falling_congr (hm b) (l-i))
  apply Int.modEq_zero_iff_dvd.mp
  apply he.trans
  apply Int.modEq_zero_iff_dvd.mpr
  apply hfac.trans
  refine ⟨n^i * n^(l-i) * Ring.choose (u*a) i * Ring.choose (u*b) (l-i),?_⟩
  unfold raw
  rw [falling_at_multiple, falling_at_multiple, ← Nat.choose_mul_factorial_mul_factorial hi]
  push_cast
  ring

lemma cast_raw (a b n : ℤ) (hn : n ≠ 0) (l i : ℕ) (hi : i ≤ l) :
    (raw a b n l i : ℚ) =
      (l.factorial:ℚ) * (n:ℚ)^l * (binom (a/n) i * binom (b/n) (l-i)) := by
  have h : (n:ℚ)^l = (n:ℚ)^i * (n:ℚ)^(l-i) := by
    rw [← pow_add,Nat.add_sub_of_le hi]
  unfold raw
  push_cast
  rw [falling_cast a n hn, falling_cast b n hn, h,
      ← Nat.choose_mul_factorial_mul_factorial hi]
  push_cast
  ring

theorem denominator_bound {n k l i C E : ℕ} (hn : 0 < n) (hi : i ≤ l)
    (hc : IsCoprime (n:ℤ) (C:ℤ)) (h : l.factorial = C*E) :
    ∃ z : ℤ, (n:ℚ)^l * E * markCoeff (k/n) l i = z := by
  let a : ℤ := l*n - (k:ℤ)
  let b : ℤ := l*n + (k:ℤ)
  have hcp : (C:ℚ) ≠ 0 := by
    have hp := Nat.factorial_pos l
    rw [h] at hp
    exact_mod_cast (left_ne_zero_of_mul (Nat.ne_of_gt hp))
  have hd : (C:ℤ) ∣ (l.factorial:ℤ) := by rw [h,Nat.cast_mul];exact dvd_mul_right _ _
  obtain ⟨z,hz⟩ := raw_divisible hc hd hi a b
  refine ⟨z,?_⟩
  have hn' : (n:ℚ) ≠ 0 := by positivity
  have h₁ : (a:ℚ)/n = (l:ℚ)-k/n := by unfold a;push_cast;field_simp
  have h₂ : (b:ℚ)/n = (l:ℚ)+k/n := by unfold b;push_cast;field_simp
  have he := cast_raw a b n (by positivity) l i hi
  rw [hz,h] at he
  push_cast at he
  rw [h₁,h₂] at he
  apply mul_left_cancel₀ hcp
  unfold markCoeff
  linarith

end Kashihara.Marks
#print axioms Kashihara.Marks.denominator_bound
