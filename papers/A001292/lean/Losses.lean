import Global

/-!
# Total logarithmic contact and the mean loss

At the good primes the pairs in the selected-root Vandermonde are
the same directed contacts as those used in the inertia calculation.
The formulas include both directions with the diagonal set to zero.
Here we use the first cover (zero penalty) and n=840.
-/
noncomputable section
namespace Kashihara.Losses
open Finset Real Places Inertia Vandermonde Decimal
variable {g d N p R y c ℓ : ℕ} {t : Gaps g} {x : Logs} {off : Finset ℕ}

lemma symmetric_pairs (γ : Fin g → Fin g → ℝ)
    (sym : ∀ i j, γ i j = γ j i) (diag : ∀ i, γ i i = 0) :
    (∑ i, ∑ j, γ i j) = 2 * Vandermonde.pairs γ := by
  let f := fun i j => if j < i then γ i j else 0
  have he (i j) : γ i j = f i j + f j i := by
    rcases lt_trichotomy i j with h|h|h
    · simp [f,h,h.not_gt,sym i j]
    · subst j
      simp [f,diag]
    · simp [f,h,h.not_gt]
  have hsum (i) : (∑ j, f i j) = ∑ j ∈ Iio i, γ i j := by
    have e : univ.filter (fun j => j < i) = Iio i := by ext; simp
    rw [← e,sum_filter]
  calc
    _ = ∑ i, ∑ j, (f i j + f j i) := sum_congr rfl (fun i _ =>
          sum_congr rfl (fun j _ => he i j))
    _ = _ := by
      simp only [sum_add_distrib]
      rw [sum_comm (f:=fun i j => f j i)]
      simp_rw [hsum]
      rw [two_mul]
      rfl

def localCost (x : Logs) (t : Gaps g) (ℓ : ℕ) : ℝ :=
  total (x (some ℓ)) (range g) + contact (clip g (x (some ℓ))) (t ℓ)

lemma localCost_nonneg (hu : ∀ i j, j < i →
      t ℓ i j ≤ max (x (some ℓ) i) (x (some ℓ) j)) :
    0 ≤ localCost x t ℓ := by
  unfold localCost total contact Vandermonde.pairs
  apply add_nonneg (sum_nonneg fun _ _ => abs_nonneg _)
  refine mul_nonneg (by norm_num) (sum_nonneg fun i _ => sum_nonneg fun j hj => ?_)
  have h := hu i j (mem_Iio.mp hj)
  unfold clip
  apply sub_nonneg.mpr
  apply h.trans
  apply max_le
  · exact (le_max_right _ _).trans (le_add_of_nonneg_right (le_max_left _ _))
  · exact (le_max_right _ _).trans (le_add_of_nonneg_left (le_max_left _ _))

def frequencyPrimes : Finset ℕ := {2,3,5,7}
def good (off : Finset ℕ) := off \ frequencyPrimes

theorem include_good (hu : ∀ ℓ ∈ off, ∀ i j, j < i →
      t ℓ i j ≤ max (x (some ℓ) i) (x (some ℓ) j)) :
    (∑ ℓ ∈ good off, localCost x t ℓ) ≤ rest off x g + Places.directed off x t := by
  rw [rest,Places.directed,← sum_add_distrib]
  exact sum_le_sum_of_subset_of_nonneg sdiff_subset (fun i hi _ => localCost_nonneg (hu i hi))

structure FactorData (d c R p : ℕ) where
  F : Finset ℕ
  vals : ℕ → ℕ
  m : ℕ → ℕ
  nonzero : ∀ j ∈ F, vals j ≠ 0
  fac : c * ∏ j ∈ F, vals j ^ m j = common d*R

/-- Input from local number theory and the derivative bounds, in
valuation units. The elements of Fin g index the selected roots. -/
structure Orbits (D : FactorData d c R p) (x : Logs) (t : Gaps g) (ℓ : ℕ) where
  s : Finset ℕ
  owner : ℕ → ℕ
  l : ℕ → ℕ
  o : ℕ → Finset (Fin g)
  partition : (univ : Finset (Fin g)) = s.biUnion o
  disj : (s : Set ℕ).PairwiseDisjoint o
  nonempty : ∀ i ∈ s, (o i).Nonempty
  u : Fin g → ℝ
  near : Fin g → ℝ
  loss : Fin g → ℝ
  z : ℕ → ℝ
  δ : ℕ → ℝ
  ω : ℕ → ℝ
  γ : Fin g → Fin g → ℝ
  root : ∀ i : Fin g, x (some ℓ) i = -(u i)*log ℓ
  pair : ∀ i j, j < i → γ i j * log ℓ =
    max 0 (x (some ℓ) i) + max 0 (x (some ℓ) j) - t ℓ i j
  diag : ∀ i, γ i i = 0
  sym : ∀ i j, γ i j = γ j i
  members : ∀ i ∈ s, owner i ∈ D.F ∧ ¬ p ∣ D.m (owner i)
  weight : ∀ j ∈ D.F, ¬ p ∣ D.m j →
    padicValNat ℓ (D.vals j) = ∑ i ∈ s with owner i = j, l i
  hz : ∀ i ∈ s, 0 ≤ z i
  hl : ∀ i ∈ s, ((o i).card:ℝ) * z i = l i
  hω : ∀ i ∈ s, 0 ≤ ω i
  hd : ∀ i ∈ s, δ i = 1 - 1/((o i).card:ℝ) + ω i
  hn : ∀ i ∈ s, ∀ a ∈ o i, near a = z i
  hu : ∀ i ∈ s, ∀ a ∈ o i, u a ≠ 0 → 1 ≤ ((o i).card:ℝ) * |u a|
  derivative : ∀ i ∈ s, ∀ a ∈ o i, loss a ≤ cap false (u a) (z i) (δ i) (ω i)
  different : ∀ i ∈ s, ∀ a ∈ o i, δ i ≤ ∑ b ∈ o i, γ a b
  cross : ∀ i ∈ s, ∀ a ∈ o i, ∀ j ∈ s, j ≠ i →
    ∀ b ∈ o j, min (z i) (z j) ≤ γ a b


variable {D : FactorData d c R p}

theorem Orbits.identify (o : Orbits D x t ℓ) :
    ((∑ i, |o.u i|) + (∑ i, ∑ j, o.γ i j))*log ℓ = localCost x t ℓ := by
  rw [localCost,add_mul,symmetric_pairs o.γ o.sym o.diag,←cost_clip]
  congr 1
  · rw [sum_mul,Vandermonde.cost]
    apply sum_congr rfl
    intro i _
    rw [clip,o.root,abs_mul,abs_neg,abs_of_nonneg (log_natCast_nonneg _)]
  · rw [mul_assoc,contact,Vandermonde.pairs,Vandermonde.pairs,sum_mul]
    congr 1
    apply sum_congr rfl
    intro i _
    rw [sum_mul]
    exact sum_congr rfl (fun j hj => o.pair i j (mem_Iio.mp hj))

theorem Orbits.bound (o : Orbits D x t ℓ) (hc : 0 < c) (hp : p.Prime)
    (hyp : R = y^p) (hy : 0 < y) (hℓ : ℓ.Prime) :
    (∑ i, o.loss i) ≤ localCost x t ℓ / log ℓ +
      if ℓ ∣ common d*c then 1 else 0 := by
  let : Fact ℓ.Prime := ⟨hℓ⟩
  have hl : 0 < log (ℓ:ℝ) := log_pos (Nat.one_lt_cast.mpr hℓ.one_lt)
  have h := good_prime false hp D.F D.vals D.m o.s o.owner o.l o.o univ o.partition
    o.disj o.nonempty o.u o.near o.loss o.z o.δ o.ω o.γ D.nonzero hc.ne'
    (common_properties d).1.ne' hy.ne' (by rw [D.fac,hyp]) o.members o.weight
    o.hz o.hl o.hω o.hd o.hn o.hu o.derivative o.different o.cross
  rw [← o.identify,mul_div_cancel_right₀ _ hl.ne']
  simpa only [penalty,Bool.false_eq_true,if_false,zero_mul,add_zero] using h

structure Ledger (D : FactorData d c R p) (x : Logs) (t : Gaps g)
    (off : Finset ℕ) (N : ℕ) (L : ℝ) where
  group : ∀ ℓ ∈ good off, Orbits D x t ℓ
  lg : ℕ → ℝ
  lb : ℕ → ℝ
  localSum : ∀ ℓ, ∀ h : ℓ ∈ good off, lg ℓ = ∑ i, (group ℓ h).loss i
  bad : ∀ ℓ ∈ frequencyPrimes, lb ℓ ≤ g * log (2*(ℓ:ℝ)*840^2*N)
  total : (g:ℝ)*L = (∑ ℓ ∈ good off, lg ℓ * log ℓ) + ∑ ℓ ∈ frequencyPrimes, lb ℓ

theorem mean_bound {L : ℝ} (ledger : Ledger D x t off N L)
    (hg : 0 < g) (hc : 0 < c) (hp : p.Prime) (hyp : R = y^p) (hy : 0 < y)
    (hpr : ∀ ℓ ∈ off, Nat.Prime ℓ)
    (hu : ∀ ℓ ∈ off, ∀ i j, j < i →
      t ℓ i j ≤ max (x (some ℓ) i) (x (some ℓ) j)) :
    L ≤ (rest off x g + Places.directed off x t)/g +
      (log (common d)/2 + log (part c off))/g + Widths.bad N := by
  let u := fun ℓ => localCost x t ℓ / log ℓ
  have hm : good off ⊆ off := sdiff_subset
  have hpr' : ∀ ℓ ∈ good off, Nat.Prime ℓ := fun ℓ h => hpr ℓ (hm h)
  have he (ℓ) (h : ℓ ∈ good off) : ledger.lg ℓ ≤ u ℓ + penalty false p * 0 +
      if ℓ ∣ common d*c then 1 else 0 := by
    rw [ledger.localSum ℓ h,mul_zero,add_zero]
    exact (ledger.group ℓ h).bound hc hp hyp hy (hpr' ℓ h)
  have hs : (∑ ℓ ∈ good off, u ℓ*log ℓ) ≤ rest off x g + Places.directed off x t := by
    refine le_trans (le_of_eq (sum_congr rfl ?_)) (include_good hu)
    intro ℓ hℓ
    exact div_mul_cancel₀ _ (log_pos (Nat.one_lt_cast.mpr (hpr' ℓ hℓ).one_lt)).ne'
  have hz : (∑ ℓ ∈ good off, (0:ℝ)*log ℓ) ≤ (g:ℝ)*(0+log 2) := by
    simp only [zero_mul,sum_const_zero,zero_add]
    exact mul_nonneg (Nat.cast_nonneg _) (log_nonneg (by norm_num))
  have h := average (good off) frequencyPrimes false p g 0 _ L ledger.lg ledger.lb u
    (fun _ => 0) (fun ℓ => log (2*(ℓ:ℝ)*840^2*N)) (Nat.cast_pos.mpr hg)
    hpr' (part_pos c hpr) (fun _ hℓ => part_dvd hc hpr (hm hℓ)) he
    ledger.bad ledger.total hs hz
  simpa only [Widths.bad,frequencyPrimes,penalty,Bool.false_eq_true,if_false,zero_mul,add_zero] using h

end Kashihara.Losses
#print axioms Kashihara.Losses.Orbits.bound
#print axioms Kashihara.Losses.mean_bound
