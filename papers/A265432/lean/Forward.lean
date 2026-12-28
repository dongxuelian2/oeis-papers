import LeastSuffix
import Mathlib.Order.OrderIsoNat
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.Algebra.Order.Archimedean
import Mathlib.Tactic.FieldSimp

/-!
Existence for arbitrary pairs of prefixes and the total A265432 function.
Choose two real roots on the difference-of-squares hyperbola, approximate
their sum by a unit of ℤ[1/10], then clear a common decimal denominator.
-/

namespace LeastSuffix

open Real

/-- A real number with a terminating decimal expansion. -/
def Decimal (x : ℝ) := ∃ (n : ℕ) (a : ℤ), 10 ^ n * x = a

lemma decimal_nat (n : ℕ) : Decimal n :=
  ⟨0, n, by simp⟩

lemma Decimal.mul {x y : ℝ} (hx : Decimal x) (hy : Decimal y) : Decimal (x*y) := by
  obtain ⟨m, a, ha⟩ := hx
  obtain ⟨n, b, hb⟩ := hy
  exact ⟨m+n, a*b, by rw [Int.cast_mul, ← ha, ← hb, pow_add]; ring⟩

lemma Decimal.add {x y : ℝ} (hx : Decimal x) (hy : Decimal y) : Decimal (x+y) := by
  obtain ⟨m, a, ha⟩ := hx
  obtain ⟨n, b, hb⟩ := hy
  refine ⟨m+n, 10^n*a+10^m*b, ?_⟩
  push_cast
  rw [← ha, ← hb, pow_add]
  ring

lemma Decimal.neg {x : ℝ} (hx : Decimal x) : Decimal (-x) := by
  obtain ⟨m, a, ha⟩ := hx
  exact ⟨m, -a, by rw [Int.cast_neg, ← ha, mul_neg]⟩

lemma Decimal.sub {x y : ℝ} (hx : Decimal x) (hy : Decimal y) : Decimal (x-y) := by
  rw [sub_eq_add_neg]
  exact hx.add hy.neg

lemma Decimal.half {x : ℝ} (hx : Decimal x) : Decimal (x/2) := by
  rw [div_eq_mul_inv]
  exact hx.mul ⟨1, 5, by norm_num⟩

/-- Logarithms of positive units of ℤ[1/10]. -/
def logUnits : AddSubgroup ℝ where
  carrier := {t | Decimal (exp t) ∧ Decimal (exp (-t))}
  zero_mem' := by
    simp only [Set.mem_ofPred_eq, neg_zero, exp_zero]
    exact ⟨⟨0, 1, by simp⟩, ⟨0, 1, by simp⟩⟩
  add_mem' := by
    rintro x y ⟨hx, hx'⟩ ⟨hy, hy'⟩
    simp only [Set.mem_ofPred_eq, exp_add, neg_add]
    exact ⟨hx.mul hy, hx'.mul hy'⟩
  neg_mem' := by
    rintro x ⟨hx, hx'⟩
    exact ⟨hx', by simpa using hx⟩

lemma abs_cast (m : ℤ) : (m.natAbs : ℝ) = |(m : ℝ)| := by
  rw [← Int.cast_natCast, Int.natCast_natAbs, Int.cast_abs]

lemma dense_logUnits : Dense (logUnits : Set ℝ) := by
  rcases logUnits.dense_or_cyclic with hd | ⟨c, hc⟩
  · exact hd
  have h₂ : log 2 ∈ logUnits := by
    change Decimal (exp (log 2)) ∧ Decimal (exp (-log 2))
    rw [exp_neg, exp_log (by norm_num : (0:ℝ) < 2)]
    exact ⟨⟨0, 2, by norm_num⟩, ⟨1, 5, by norm_num⟩⟩
  have h₅ : log 5 ∈ logUnits := by
    change Decimal (exp (log 5)) ∧ Decimal (exp (-log 5))
    rw [exp_neg, exp_log (by norm_num : (0:ℝ) < 5)]
    exact ⟨⟨0, 5, by norm_num⟩, ⟨1, 2, by norm_num⟩⟩
  rw [hc, ← AddSubgroup.zmultiples_eq_closure, AddSubgroup.mem_zmultiples_iff] at h₂ h₅
  obtain ⟨m, hm⟩ := h₂
  obtain ⟨n, hn⟩ := h₅
  rw [zsmul_eq_mul] at hm hn
  have hp : 0 < log 5 := log_pos (by norm_num)
  have hq : 0 < log 2 := log_pos (by norm_num)
  have hn0 : n.natAbs ≠ 0 := by
    apply Int.natAbs_ne_zero.mpr
    rintro rfl
    simp only [Int.cast_zero, zero_mul] at hn
    exact hp.ne hn
  have he : (n.natAbs : ℝ) * log 2 = m.natAbs * log 5 := by
    calc
      _ = |(n:ℝ) * log 2| := by rw [abs_mul, abs_of_pos hq, abs_cast]
      _ = |(m:ℝ) * log 5| := by rw [← hm, ← hn, mul_left_comm]
      _ = _ := by rw [abs_mul, abs_of_pos hp, abs_cast]
  apply_fun exp at he
  rw [exp_nat_mul, exp_nat_mul, exp_log (by norm_num : (0:ℝ) < 2),
    exp_log (by norm_num : (0:ℝ) < 5)] at he
  have hn' : (2:ℕ)^n.natAbs = 5^m.natAbs := by exact_mod_cast he
  have hcop := ((show Nat.Coprime 2 5 by decide).pow_left n.natAbs).pow_right m.natAbs
  rw [← hn', Nat.coprime_self] at hcop
  exact ((one_lt_pow₀ (by decide : (1:ℕ) < 2) hn0).ne' hcop).elim

lemma decimal_pair (a m : ℕ) :
    ∃ x y : ℝ, Decimal x ∧ Decimal y ∧
      (a : ℝ) + 1/10 < x^2 ∧ x^2 < a + (1:ℝ) ∧
      x^2 - y^2 = (a : ℝ) - m := by
  let D : ℝ := (a:ℝ) - m
  let f (t : ℝ) := (exp t + D * exp (-t)) / 2
  let g (t : ℝ) := (exp t - D * exp (-t)) / 2
  have hf : Continuous f :=
    (continuous_exp.add (continuous_const.mul (continuous_exp.comp continuous_neg))).div_const _
  have hopen : IsOpen {t : ℝ | (a : ℝ) + 1/10 < f t ^ 2 ∧ f t ^ 2 < a + (1:ℝ)} :=
    (isOpen_lt continuous_const (hf.pow 2)).inter (isOpen_lt (hf.pow 2) continuous_const)
  let u := √((a:ℝ) + 1/2)
  let v := √((m:ℝ) + 1/2)
  have hu : u ^ 2 = (a:ℝ) + 1/2 := sq_sqrt (by positivity)
  have hv : v ^ 2 = (m:ℝ) + 1/2 := sq_sqrt (by positivity)
  have hp : 0 < u + v := by unfold u v; positivity
  have h0 : f (log (u + v)) = u := by
    unfold f
    rw [exp_neg, exp_log hp, ← div_eq_mul_inv]
    field_simp
    unfold D
    nlinarith
  have hmem : log (u+v) ∈
      {t : ℝ | (a : ℝ) + 1/10 < f t ^ 2 ∧ f t ^ 2 < a + (1:ℝ)} := by
    simp only [Set.mem_ofPred_eq, h0, hu]
    constructor <;> linarith
  obtain ⟨t, ht, hl, hh⟩ := dense_logUnits.exists_mem_open hopen ⟨_, hmem⟩
  have hx : Decimal (exp t) := ht.1
  have hy : Decimal (D * exp (-t)) := ((decimal_nat a).sub (decimal_nat m)).mul ht.2
  refine ⟨f t, g t, (hx.add hy).half, (hx.sub hy).half, hl, hh, ?_⟩
  have hq : exp t * exp (-t) = 1 := by rw [← exp_add, add_neg_cancel, exp_zero]
  change f t ^ 2 - g t ^ 2 = D
  unfold f g
  linear_combination D * hq

lemma clear_square {x : ℝ} (hx : Decimal x) :
    ∃ n v : ℕ, (v : ℝ)^2 = 10^(2*n) * x^2 := by
  obtain ⟨n, a, ha⟩ := hx
  refine ⟨n, a.natAbs, ?_⟩
  rw [abs_cast, sq_abs, ← ha, mul_pow, ← pow_mul, mul_comm n 2]

lemma rescale {x : ℝ} {n v : ℕ} (hv : (v:ℝ)^2 = 10^(2*n) * x^2) (s : ℕ) :
    ((v * 10^s : ℕ) : ℝ)^2 = 10^(2*(n+s)) * x^2 := by
  push_cast
  rw [mul_pow, hv, mul_add, pow_add, ← pow_mul, mul_comm s 2]
  ring

lemma make_suffix {a m d v w : ℕ}
    (hl : (a:ℝ) + 1/10 < (v:ℝ)^2 / 10^(d+1))
    (hh : (v:ℝ)^2 / 10^(d+1) < (a:ℝ) + 1)
    (he : (v:ℝ)^2 + m * (10:ℝ)^(d+1) = (w:ℝ)^2 + a * (10:ℝ)^(d+1)) :
    ∃ k : ℕ, 0 < k ∧ Square (cat a k) ∧ Square (cat m k) := by
  have hp : 0 < (10:ℝ)^(d+1) := by positivity
  rw [lt_div_iff₀ hp] at hl
  rw [div_lt_iff₀ hp] at hh
  have hlo : a * 10^(d+1) + 10^d < v^2 := by
    have : (a:ℝ) * 10^(d+1) + 10^d < (v:ℝ)^2 := by
      rw [pow_succ] at hl ⊢
      linarith
    exact_mod_cast this
  have hhi : v^2 < a * 10^(d+1) + 10^(d+1) := by
    rw [add_mul, one_mul] at hh
    exact_mod_cast hh
  have hnat : v^2 + m*10^(d+1) = w^2 + a*10^(d+1) := by exact_mod_cast he
  let k := v^2 - a * 10^(d+1)
  have hlog : Nat.log 10 k = d :=
    Nat.log_eq_of_pow_le_of_lt_pow (by unfold k; omega) (by unfold k; omega)
  have hsc : scale k = 10^(d+1) := by unfold scale; rw [hlog]
  refine ⟨k, by unfold k; omega, ⟨v, ?_⟩, ⟨w, ?_⟩⟩ <;>
    rw [cat, hsc] <;> unfold k <;> omega

/-- Every pair of prefixes has a common positive suffix with no leading zero. -/
theorem common_suffix (a m : ℕ) :
    ∃ k : ℕ, 0 < k ∧ Square (cat a k) ∧ Square (cat m k) := by
  obtain ⟨x, y, hx, hy, hl, hh, he⟩ := decimal_pair a m
  obtain ⟨r, v, hv⟩ := clear_square hx
  obtain ⟨s, w, hw⟩ := clear_square hy
  have X := rescale hv (s+1)
  have Y := rescale hw (r+1)
  let d := 2*(r+s)+1
  rw [show 2*(r+(s+1)) = d+1 by unfold d; omega] at X
  rw [show 2*(s+(r+1)) = d+1 by unfold d; omega] at Y
  apply make_suffix (d := d) (v := v*10^(s+1)) (w := w*10^(r+1))
  · rw [X, mul_div_cancel_left₀ _ (by positivity)]
    exact hl
  · rw [X, mul_div_cancel_left₀ _ (by positivity)]
    exact hh
  · rw [X, Y]
    linear_combination (10:ℝ)^(d+1) * he

theorem available (m : ℕ) : ∃ k, Eligible k ∧ Square (cat m k) := by
  obtain ⟨k, hk, h, h'⟩ := common_suffix 1 m
  exact ⟨k, ⟨hk, h⟩, h'⟩

open scoped Classical in
noncomputable def A265432 (m : ℕ) := Nat.find (available m)

theorem is_minimum (m : ℕ) : LeastAt m (A265432 m) := by
  classical
  exact ⟨(Nat.find_spec (available m)).1, (Nat.find_spec (available m)).2,
    fun j hj h => Nat.find_min' (available m) ⟨hj, h⟩⟩

theorem minimum_eq {m k : ℕ} (h : LeastAt m k) : A265432 m = k := by
  have hm := is_minimum m
  exact le_antisymm (hm.2.2 k h.1 h.2.1) (h.2.2 _ hm.1 hm.2.1)

theorem range_total (k : ℕ) : (∃ m, A265432 m = k) ↔ Primitive k := by
  rw [← range_iff]
  exact ⟨fun ⟨m, h⟩ => ⟨m, h ▸ is_minimum m⟩,
         fun ⟨m, h⟩ => ⟨m, minimum_eq h⟩⟩

theorem unbounded_indices {k : ℕ} (hk : Primitive k) (N : ℕ) :
    ∃ m, N < m ∧ A265432 m = k := by
  obtain ⟨m, hn, hm⟩ := arbitrarily_large hk N
  exact ⟨m, hn, minimum_eq hm⟩


lemma primitive_infinite : (Set.ofPred Primitive).Infinite := by
  apply Set.infinite_of_forall_exists_gt
  intro N
  let t : ℕ := 10^(N+1)
  let k : ℕ := 6*t^2 + 8*t + 1
  have ht : N+1 < t := Nat.lt_pow_self (by decide)
  have ht' : 10 ≤ t := by
    unfold t
    rw [pow_succ]
    have : 0 < 10^N := by positivity
    omega
  have he : 10^(2*(N+1)) = t^2 := by unfold t; rw [mul_comm, pow_mul]
  have hm : Nat.log 10 k = 2*(N+1) := by
    apply Nat.log_eq_of_pow_le_of_lt_pow
    · rw [he]; unfold k; omega
    · rw [pow_succ, he]; unfold k; nlinarith
  refine ⟨k, (primitive_iff k).mpr ⟨⟨by unfold k; omega, 4*t+1, ?_⟩, ?_⟩,
    by unfold k; omega⟩
  · unfold cat scale
    rw [hm, pow_succ 10 (2*(N+1)), he]
    unfold k
    ring
  · have hd : 10 ∣ t := by unfold t; rw [pow_succ]; exact dvd_mul_left _ _
    have hd' : 10 ∣ 6*t^2 + 8*t :=
      dvd_add (dvd_mul_of_dvd_right (dvd_pow hd (by decide : 2 ≠ 0)) _)
        (dvd_mul_of_dvd_right hd _)
    intro h
    exact (by decide : ¬ 10 ∣ (1:ℕ)) ((Nat.dvd_add_iff_right hd').mpr (show 10 ∣ 6*t^2 + 8*t + 1 from h))

lemma eligible_infinite : (Set.ofPred Eligible).Infinite :=
  primitive_infinite.mono (fun _ h => h.1)

/-- The increasing enumeration of an infinite subset of the naturals, indexed from one. -/
noncomputable def enum1 (p : ℕ → Prop) (hp : (Set.ofPred p).Infinite) (n : ℕ) : ℕ :=
  (@Nat.Subtype.orderIsoOfNat (Set.ofPred p) hp.to_subtype (n-1)).val

noncomputable def A272671 := enum1 Eligible eligible_infinite
noncomputable def A272684 := enum1 Primitive primitive_infinite

open scoped Classical in
noncomputable def firstIndex (k : ℕ) : ℤ :=
  if h : ∃ m, A265432 m = k then (Nat.find h : ℤ) else -1

noncomputable def A272685 (n : ℕ) : ℤ := firstIndex (A272684 n)
noncomputable def A273369 (n : ℕ) : ℤ := firstIndex (A272671 n)

theorem inverse_spec {k : ℕ} (hk : Primitive k) :
    ∃ m : ℕ, firstIndex k = m ∧ A265432 m = k ∧
      ∀ j : ℕ, A265432 j = k → m ≤ j := by
  classical
  have h := (range_total k).mpr hk
  exact ⟨Nat.find h, dif_pos h, Nat.find_spec h, fun _ hj => Nat.find_min' h hj⟩

/-- The OEIS conjecture with the actual least index and both minima. -/
theorem inverse_at (n : ℕ) :
    ∃ m : ℕ, A272685 (n+1) = m ∧ A265432 m = A272684 (n+1) ∧
      ∀ j : ℕ, A265432 j = A272684 (n+1) → m ≤ j :=
  inverse_spec (k := A272684 (n+1))
    (@Nat.Subtype.orderIsoOfNat (Set.ofPred Primitive) primitive_infinite.to_subtype
      (n+1-1)).property

theorem no_minus_one (n : ℕ) : A272685 (n+1) ≠ -1 := by
  obtain ⟨m, h, _⟩ := inverse_at n
  omega

theorem minus_one_iff (n : ℕ) : A273369 (n+1) = -1 ↔ 10 ∣ A272671 (n+1) := by
  classical
  have he : Eligible (A272671 (n+1)) :=
    (@Nat.Subtype.orderIsoOfNat (Set.ofPred Eligible) eligible_infinite.to_subtype
      (n+1-1)).property
  unfold A273369 firstIndex
  split
  · next h =>
    have hn := last_digit ((range_total _).mp h)
    omega
  · next h =>
    rw [range_total, primitive_iff] at h
    simp_all

#print axioms common_suffix
#print axioms range_total
#print axioms unbounded_indices
#print axioms inverse_at
#print axioms no_minus_one
#print axioms minus_one_iff

end LeastSuffix
