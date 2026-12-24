import Frequencies
import Losses

/-!
# A single conditional reduction for the infinite range

The structures below expose the remaining inputs. In particular the
analytic field in Tests.Bounds is the preprint specialization with
the local interpolation estimates already substituted. Synthesis.lean
derives this field from the large-field inequality and local data.

The contradiction uses exactly the 840 row. All coefficients in the
final comparison, including the off-decimal content, are kept until
the last use of the transfer theorem.
-/
noncomputable section
namespace Kashihara.Applied
open Finset Real Places Decimal Losses Kashihara.Lattice

variable {K : Type*} [Field K] {d H s N p y c R g : ℕ}
variable {x : Logs} {t : Gaps g} {off : Finset ℕ}

/-- Product formula for the normalized squared Vandermonde and the
local log distances. The archimedean order can be fixed independently
of the two finite-place orders on the full multiset. -/
structure Selected (g : ℕ) (off : Finset ℕ) (x : Logs) (t : Gaps g) where
  v : Fin g → ℂ
  inj : Function.Injective v
  nz : ∀ i, v i ≠ 0
  order : Monotone (clip g (x none))
  logs : ∀ i, log ‖v i‖ = x none i
  ultra : ∀ ℓ ∈ finiteSet off, ∀ i j, j < i →
    t ℓ i j ≤ max (x (some ℓ) i) (x (some ℓ) j)
  pf : 2 * log ‖(Matrix.vandermonde v).det‖ - ((g:ℝ)-1) * (∑ i : Fin g, x none i) +
    (finiteValue x t 2 + finiteValue x t 5) + (∑ ℓ ∈ off, finiteValue x t ℓ) = 0

/-- Arithmetic and analytic data for one choice of N. Both the
factorization and the sparse valuation at one use the same integer R.
A,B and c are positive integral coefficient norms and content. -/
structure Inputs (K : Type*) [Field K] (d H s N R p : ℕ) where
  coeff : Index d → ℤ
  bound : ∀ i, |(coeff i:ℝ)| ≤ 4*(common d:ℝ)
  val : ‖Polynomial.eval 1 (sparse d H s N coeff)‖ = (common d:ℝ) * R
  A : ℕ
  B : ℕ
  c : ℕ
  g : ℕ
  hg : 0 < g
  subset : g ≤ N
  off : Finset ℕ
  x : Logs
  t : Gaps g
  forms : WordForms K d H s N A B c coeff off x
  sel : Selected g off x t
  factors : FactorData d c R p
  loss : ℝ
  ledger : Ledger factors x t off N loss
  tests : Tests.Bounds g (height (places off) x (range g)) loss Tests.C

lemma selected_cost (a : Selected g off x t) (hg : 0 < g) (h₂ : 2 ∉ off) (h₅ : 5 ∉ off) :
    (rest off x g + Places.directed off x t)/g ≤
      energy (places off) special x (range g) + log g := by
  apply Places.selected h₂ h₅ hg a.v a.inj a.nz a.order a.logs t _ a.pf
  intro ℓ hℓ
  apply a.ultra
  simp only [mem_insert,mem_singleton] at hℓ
  rcases hℓ with rfl|rfl <;> simp [finiteSet]

lemma height_nonnegative (x : Logs) (off : Finset ℕ) (g : ℕ) :
    0 ≤ height (places off) x (range g) := by
  unfold height
  apply div_nonneg _ (by norm_num)
  refine sum_nonneg fun _ _ => div_nonneg ?_ (Nat.cast_nonneg _)
  exact sum_nonneg fun _ _ => abs_nonneg _

lemma Inputs.valuation (a : Inputs K d H s N R p)
    (hp : p.Prime) (hy : 0 < y) (hyp : R = y^p) :
    a.loss ≤ (rest a.off a.x a.g + Places.directed a.off a.x a.t)/a.g +
      (log (common d)/2 + log (part a.c a.off))/a.g + Widths.bad N +
      0*height (places a.off) a.x (range a.g) + 0*log 2 := by
  rw [zero_mul,zero_mul,add_zero,add_zero]
  apply mean_bound a.ledger a.hg a.forms.hc hp hyp hy a.forms.prime
  exact fun ℓ h => a.sel.ultra ℓ (by simp [finiteSet,h])

set_option maxHeartbeats 900000 in
theorem incompatible (hd : 5 ≤ d) (hH : 0 < H)
    (cert : Certificate d H s N (common d) 30000000)
    (hp : p.Prime) (hy : 0 < y) (hyp : R = y^p)
    (len : 10^(H-1) ≤ R) (small : smallPart R d) (a : Inputs K d H s N R p) :
    False := by
  have div : a.c ∣ common d * R := ⟨_,a.factors.fac.symm⟩
  have e := full_energy a.forms cert hH a.bound
  have f := full_height a.forms cert hd hH a.bound len a.val div small
  have h := selected_cost a.sel a.hg a.forms.h₂ a.forms.h₅
  have u := a.valuation hp hy hyp
  have v := Tests.mean a.tests a.hg Tests.slope
  have hg : (1:ℝ) ≤ a.g := Nat.one_le_cast.mpr a.hg
  have hn : (1:ℝ) ≤ N := Nat.one_le_cast.mpr cert.positive
  have lg : log (a.g:ℝ) ≤ log N :=
    log_le_log (Nat.cast_pos.mpr a.hg) (Nat.cast_le.mpr a.subset)
  have hs : (0.2488:ℝ) ≤ 1*Tests.S/Tests.X - 0 := by simpa using Tests.slope
  have he := area_criterion (places a.off) special a.x (range a.g) (range N)
    (nonempty_range_iff.mpr a.hg.ne') (range_mono a.subset)
    a.g N (log (part a.c a.off)) (log a.g) (log N) (log (common d)) (log 2)
    (log (4*((d:ℝ)+2)*common d)) ((15*d+8)*log 10 + log 11)
    (rest a.off a.x a.g + Places.directed a.off a.x a.t) (Widths.bad N)
    0.2488 1 Tests.S Tests.X 0.2483 (scale H N) 0 a.loss (Tests.cost Tests.C)
    hg hn (log_natCast_nonneg _) lg (log_natCast_nonneg _)
    (log_nonneg (by norm_num)) (by norm_num) (by norm_num) (by norm_num)
    Tests.X_pos hs (height_nonnegative _ _ _) v u h e f
  apply cert.strict
  change 0.2488 * scale H N ≤ 0.2483 * scale H N + _
  rw [Widths.cost]
  linarith only [he,Tests.parameter_bounds.2]

/-- The degree is independent of the exponent and the putative power. -/
theorem all_large (K : Type*) [Field K] {m k : ℕ}
    (hd : 39 ≤ d) (hm : 10^(d-1) ≤ m) (hm' : m < 10^d) (hk : k < m) :
    let H := digitsThrough d m
    let s := digitsThrough d k
    ∃ N, Certificate d H s N (common d) 30000000 ∧
      ∀ R p y : ℕ, p.Prime → 0 < y → R = y^p → 10^(H-1) ≤ R → smallPart R d →
        IsEmpty (Inputs K d H s N R p) := by
  obtain ⟨N,hN⟩ := every_rotation hd hm hm' hk
  have hH := (digit_bounds (by omega : 0 < d) hm hm' hk).1
  exact ⟨N,hN,fun _ _ _ hp hy hyp len small =>
    ⟨incompatible (by omega) (by omega) hN hp hy hyp len small⟩⟩

end Kashihara.Applied
#print axioms Kashihara.Applied.incompatible
#print axioms Kashihara.Applied.all_large
