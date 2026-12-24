import Valuations

/-!
# Rational product formula in an arbitrary set of normalizations
-/
noncomputable section
namespace Kashihara.Places
open Finset Real
variable {K : Type*} [Field K] {ℓ : ℕ} {q : ℚ} {off : Finset ℕ}

def Normalized (f : AbsoluteValue K ℝ) (ℓ : ℕ) :=
  ∀ n : ℕ, n ≠ 0 → f n = exp (-nu n ℓ)

def support (q : ℚ) : Finset ℕ := q.num.natAbs.primeFactors ∪ q.den.primeFactors

lemma numerator (hq : q ≠ 0) : 0 < q.num.natAbs :=
  Int.natAbs_pos.mpr (Rat.num_ne_zero.mpr hq)

lemma int_abs (f : AbsoluteValue K ℝ) (a : ℤ) : f a = f a.natAbs := by
  cases a with
  | ofNat n => simp
  | negSucc n => rw [Int.cast_negSucc,f.map_neg]; simp

lemma rat_abs (hq : q ≠ 0) :
    log ‖(q:ℂ)‖ = log q.num.natAbs - log q.den := by
  have hp := numerator hq
  have hd := Nat.pos_of_ne_zero q.den_ne_zero
  rw [Rat.cast_def,norm_div,Complex.norm_intCast,Complex.norm_natCast]
  have he : |(q.num:ℝ)| = q.num.natAbs := by
    rw [← Int.cast_abs,← Int.natCast_natAbs, Int.cast_natCast]
  rw [he,log_div (by positivity) (by positivity)]

lemma rat_local {f : AbsoluteValue K ℝ} (hf : Normalized f ℓ) (hq : q ≠ 0) :
    log (f q) = nu q.den ℓ - nu q.num.natAbs ℓ := by
  rw [Rat.cast_def,map_div₀,int_abs,hf _ (numerator hq).ne',hf _ q.den_ne_zero,
    log_div (exp_pos _).ne' (exp_pos _).ne',log_exp,log_exp]
  ring

theorem rat_product (hq : q ≠ 0) (hs : support q ⊆ finiteSet off) (h₂ : 2 ∉ off)
    (h₅ : 5 ∉ off) (f : ℕ → ℝ)
    (he : ∀ ℓ ∈ finiteSet off, f ℓ = nu q.den ℓ - nu q.num.natAbs ℓ) :
    log ‖(q:ℂ)‖ + (f 2 + f 5) + ∑ ℓ ∈ off, f ℓ = 0 := by
  have hn : q.num.natAbs.primeFactors ⊆ finiteSet off := subset_union_left.trans hs
  have hd : q.den.primeFactors ⊆ finiteSet off := subset_union_right.trans hs
  have e : (∑ ℓ ∈ finiteSet off, f ℓ) = log q.den - log q.num.natAbs := by
    rw [sum_congr rfl he,sum_sub_distrib,sum_nu (Nat.pos_of_ne_zero q.den_ne_zero) hd,
      sum_nu (numerator hq) hn]
  rw [split_primes h₂ h₅] at e
  rw [rat_abs hq]
  linarith

end Kashihara.Places
#print axioms Kashihara.Places.rat_product
