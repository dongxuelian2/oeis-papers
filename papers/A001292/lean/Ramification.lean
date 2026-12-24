import Inertia
import Range
import Mathlib.Algebra.BigOperators.Associated
import Mathlib.RingTheory.Coprime.Lemmas

/-!
# Exceptional primes and the mean local loss

In the first two results the denominator is the actual lcm of the
squared decimal repunits. We allow a different off-decimal part c₀
from the full content c. Good primes dividing both incur one unit.
The averaging statement uses local valuations normalized to v_ℓ(ℓ)=1.
-/
noncomputable section
namespace Kashihara.Inertia
open Decimal Finset Real

variable {ℓ d c c₀ p : ℕ}

theorem square_divisor (hp : ℓ.Prime) (h : ℓ ∣ common d) :
    ℓ^2 ∣ common d := by
  have h₁ : common d ∣ ∏ i ∈ range d, Decimal.denominator (i+1) :=
    Finset.lcm_dvd (fun b hb => dvd_prod_of_mem _ hb)
  obtain ⟨i,hi,he⟩ := hp.prime.exists_mem_finset_dvd (h.trans h₁)
  have hv : ℓ ∣ 10^(i+1)-1 := hp.dvd_of_dvd_pow he
  exact (pow_dvd_pow_of_dvd hv 2).trans
    (clears (by omega : 0 < i+1) (mem_range.mp hi))

theorem radical (G : Finset ℕ) (hg : ∀ ℓ ∈ G, Nat.Prime ℓ)
    (hc : 0 < c₀) (hoff : ∀ ℓ ∈ G, ℓ ∣ c → ℓ ∣ c₀) :
    (∑ ℓ ∈ G, (if ℓ ∣ common d*c then (1:ℝ) else 0)*log ℓ) ≤
      log (common d)/2 + log c₀ := by
  let t := G.filter (fun ℓ => ℓ ∣ common d*c)
  have hs : t ⊆ G := filter_subset _ _
  have ht (ℓ) (hℓ : ℓ ∈ t) := hg ℓ (hs hℓ)
  have h₁ : (∏ ℓ ∈ t, ℓ)^2 ∣ common d*c₀^2 := by
    rw [← prod_pow]
    apply prod_dvd_of_isRelPrime
    · intro i hi j hj hne
      exact Nat.coprime_iff_isRelPrime.mp
        (((Nat.coprime_primes (ht i hi) (ht j hj)).mpr hne).pow 2 2)
    · intro i hi
      rcases (ht i hi).dvd_mul.mp (mem_filter.mp hi).2 with h|h
      · exact dvd_mul_of_dvd_left (square_divisor (ht i hi) h) _
      · exact dvd_mul_of_dvd_right (pow_dvd_pow_of_dvd (hoff i (hs hi) h) 2) _
  have hL := (common_properties d).1
  have h₂ : (∏ ℓ ∈ t, (ℓ:ℝ))^2 ≤ (common d:ℝ)*c₀^2 := by
    have e := Nat.cast_le (α:=ℝ) |>.mpr (Nat.le_of_dvd (by positivity) h₁)
    simpa only [Nat.cast_pow,Nat.cast_mul,Nat.cast_prod] using e
  have hp (ℓ) (hℓ : ℓ ∈ t) : 0 < (ℓ:ℝ) := Nat.cast_pos.mpr (ht ℓ hℓ).pos
  have hlog := log_le_log (pow_pos (prod_pos hp) _) h₂
  rw [log_pow,log_prod (fun i hi => (hp i hi).ne'),log_mul (by positivity) (by positivity),
    log_pow,Nat.cast_ofNat] at hlog
  have e : (∑ ℓ ∈ G, (if ℓ ∣ common d*c then (1:ℝ) else 0)*log ℓ) =
      ∑ ℓ ∈ t, log (ℓ:ℝ) := by simp [t,sum_filter,ite_mul]
  rw [e]
  linarith

lemma penalty_nonnegative (both : Bool) (p : ℕ) : 0 ≤ penalty both p := by
  cases both <;> simp only [penalty,Bool.false_eq_true,if_false,if_true] <;> positivity

set_option maxHeartbeats 400000 in
/-- The good-prime losses are in valuation units, before division by g.
The bad-prime bounds are already in logarithmic units, also before
division by g. C is the entire directed contact and valuation cost. -/
theorem average (G B : Finset ℕ) (both : Bool) (p : ℕ)
    (g h C loss : ℝ) (lg lb u z D : ℕ → ℝ)
    (hg : 0 < g) (hp : ∀ ℓ ∈ G, Nat.Prime ℓ)
    (hc : 0 < c₀) (hoff : ∀ ℓ ∈ G, ℓ ∣ c → ℓ ∣ c₀)
    (good : ∀ ℓ ∈ G, lg ℓ ≤ u ℓ + penalty both p * z ℓ +
      if ℓ ∣ common d*c then 1 else 0)
    (bad : ∀ ℓ ∈ B, lb ℓ ≤ g*D ℓ)
    (total : g*loss = (∑ ℓ ∈ G, lg ℓ * log ℓ) + ∑ ℓ ∈ B, lb ℓ)
    (contact : (∑ ℓ ∈ G, u ℓ * log ℓ) ≤ C)
    (atOne : (∑ ℓ ∈ G, z ℓ * log ℓ) ≤ g * (h + log 2)) :
    loss ≤ C/g + (log (common d)/2 + log c₀)/g + (∑ ℓ ∈ B, D ℓ) +
      penalty both p * h + penalty both p * log 2 := by
  have hr := radical (d:=d) G hp hc hoff
  have h₁ : (∑ ℓ ∈ G, lg ℓ*log ℓ) ≤
      ∑ ℓ ∈ G, ((u ℓ + penalty both p * z ℓ +
        if ℓ ∣ common d*c then 1 else 0)*log ℓ) :=
    sum_le_sum (fun ℓ hℓ =>
      mul_le_mul_of_nonneg_right (good ℓ hℓ) (log_natCast_nonneg ℓ))
  simp only [add_mul,mul_assoc,sum_add_distrib,← mul_sum] at h₁
  have h₂ := sum_le_sum bad
  rw [← mul_sum] at h₂
  apply le_of_mul_le_mul_left _ hg
  rw [total]
  simp only [mul_add,mul_div_cancel₀ _ hg.ne']
  linarith [mul_le_mul_of_nonneg_left atOne (penalty_nonnegative both p)]

end Kashihara.Inertia
#print axioms Kashihara.Inertia.radical
#print axioms Kashihara.Inertia.average
