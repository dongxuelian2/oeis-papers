import Heights
import Towers

/-!
# Producing Tests.Bounds from the separate spectral and local data

In Test.external the large-field inequality is normalized by half the
degree of the coefficient field. The left side uses the actual local
volumes and contacts, with the different still present. Test.external
states the spectral hypothesis.
-/
noncomputable section
namespace Kashihara.Spectral
open Finset Real Tests

structure Test where
  w : Weights
  rows : Rows w
  h : Heights rows
  f : Flags rows
  towers : Towers rows
  external :
    (∀ i, flags w rows f.label i + R 1/units.card < rows.W/2) →
    w.avg towers.terms.large - rows.heightFee - rows.flagFee ≤ arch

structure Family (g : ℕ) (H L : ℝ) where
  T : Fin g → Test
  totalHeight : (∑ r, (T r).h.height) = g * H
  totalLoss : (∑ r, (T r).rows.total) = g * L

variable {g : ℕ} {H L : ℝ}

def Family.data (a : Family g H L) : Tests.Bounds g H L Tests.C where
  h r := (a.T r).h.height
  hU r := (a.T r).rows.hU
  W r := (a.T r).rows.W
  loss r := (a.T r).rows.total
  totalHeight := a.totalHeight
  totalLoss := a.totalLoss
  weights r := (a.T r).h.weights
  cover r := (a.T r).h.cover
  analytic r :=
    let t := a.T r
    t.rows.analytic t.towers.terms (t.external (stable t.h t.f))

theorem Family.estimate (a : Family g H L) (hg : 0 < g) :
    0.2488 * H ≤ L + 30000000 := by
  have he : 0 ≤ (g:ℝ)*H := by
    rw [← a.totalHeight]
    exact sum_nonneg fun i _ => (show (0:ℝ) ≤ 8*840+50 by norm_num).trans (a.T i).h.big
  have hh := nonneg_of_mul_nonneg_right he (Nat.cast_pos.mpr hg)
  have t := Tests.mean a.data hg slope
  have t₁ := mul_le_mul_of_nonneg_right ((le_div_iff₀ X_pos).mp slope) hh
  have t₂ := (div_le_iff₀ X_pos).mp parameter_bounds.2
  apply le_of_mul_le_mul_left _ X_pos
  linarith

end Kashihara.Spectral
#print axioms Kashihara.Spectral.Family.data
#print axioms Kashihara.Spectral.Family.estimate
