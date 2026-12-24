import Energy
import Orbits

/-!
# Assembly of the area inequality

Here the analytic input, the product formula estimate, the polygon bound
and the local field estimates are hypotheses. The energy transfer is
proved in Energy.lean. The specialization appears in Reduction.lean.
-/
namespace Kashihara
noncomputable section
open Finset

/-- Passing from the two isolated pivots to the frequency triangle. -/
theorem two_layers {x c d w loss : ℝ} (hc : w ≤ c)
    (hd : w - loss ≤ d) (hl : 0 ≤ loss) :
    2 * min (x/2) (w - x/2) - loss ≤ min x (min d (2*c-x)) := by
  have h := min_le_left (x/2) (w - x/2)
  have h' := min_le_right (x/2) (w - x/2)
  rw [le_min_iff, le_min_iff]
  exact ⟨by linarith, by linarith, by linarith⟩

/-- The extra loss for a positive valuation z over 1 when its flag is unused. -/
theorem loss_first {a z omega δ : ℝ} (ha : 1 ≤ a)
    (ho : 0 ≤ omega) (hd : δ = 1 - 1/a + omega) :
    max 0 (1+omega-z/2) ≤ δ + max 0 (1/a-z/2) := by
  have hp : 0 < a := by linarith
  have h : 1/a ≤ 1 := (div_le_iff₀ hp).mpr (by linarith)
  rw [max_le_iff]
  constructor
  · linarith [le_max_left (0:ℝ) (1/a-z/2)]
  · linarith [le_max_right (0:ℝ) (1/a-z/2)]

/-- Corresponding loss with both sets of flags. -/
theorem loss_second {a z omega δ p : ℝ} (hd : δ = 1 - 1/a + omega) :
    1+omega ≤ δ + z/p + max 0 (1/a-z/p) := by
  linarith [le_max_right (0:ℝ) (1/a-z/p)]

/-- The normalization of the integrated estimate before averaging.
The analytic hypothesis is the result of inserting the Padé height
bound in the spectral inequality. The symbols ln and l2 denote
log n and log 2. The remaining integral costs are grouped as C. -/
theorem integrated {S B ln l2 W h hU n M b₀ X loss C : ℝ}
    (hS : 0 ≤ S) (hB : 0 ≤ B) (hM : 0 < M) (hl : 0 ≤ l2)
    (hb : 0 ≤ b₀) (hb' : b₀ ≤ 2) (hn : n = M*b₀)
    (hw : b₀*h/2 - ln ≤ W) (hu : hU ≤ (h+3*l2)/(2*M))
    (analytic : (2*S+B)*W - n*B*hU - X*loss ≤ C) :
    b₀*S*h ≤ X*loss + (ln*(2*S+B) + 3*B*l2 + C) := by
  have hm : n*hU ≤ b₀*h/2 + 3*l2 := by
    rw [hn]
    have he := (le_div_iff₀ (by positivity : 0 < 2*M)).mp hu
    linarith [mul_le_mul_of_nonneg_left he hb, mul_le_mul_of_nonneg_right hb' hl]
  have h₁ := mul_le_mul_of_nonneg_left hw (by linarith : 0 ≤ 2*S+B)
  have h₂ := mul_le_mul_of_nonneg_left hm hB
  linarith

variable {ι V : Type*} [DecidableEq ι] [DecidableEq V]

/-- Assemble the area criterion with g,N the degrees. The variables
cg, lg, lN, lL, l2, K, R are the logs of the off-decimal content,
g, N, L, 2, 4(d+2)L and 11·10^(15d+8), respectively. The total
contact quantity C here is C(T)+Δ(T). The penalty is (b₀−1)/e. -/
theorem area_criterion (vset special : Finset V) (x : V → ι → ℝ)
    (T F : Finset ι) (hT : T.Nonempty) (hTF : T ⊆ F)
    (g N cg lg lN lL l2 K R C D b b₀ S X A Y penalty loss cost : ℝ)
    (hg : 1 ≤ g) (hN : 1 ≤ N) (hc : 0 ≤ cg) (hl : lg ≤ lN)
    (hL : 0 ≤ lL) (hl2 : 0 ≤ l2) (hb : 0 ≤ b) (hb' : b ≤ 2/5)
    (hp : penalty ≤ 1) (hX : 0 < X)
    (hs : b ≤ b₀*S/X - penalty)
    (hheight : 0 ≤ height vset x T)
    (spectral : b₀*S*height vset x T ≤ X*loss + cost)
    (localBound : loss ≤ C/g + (lL/2 + cg)/g + D +
      penalty * height vset x T + penalty*l2)
    (vandermonde : C/g ≤ energy vset special x T + lg)
    (polygon : energy vset special x F ≤ A*Y + 2*K - 2*cg)
    (leading : Y - (R + cg)/N ≤ height vset x F) :
    b*Y ≤ A*Y + 2*K + lN + lL/2 + l2 + D + cost/X + (b/N)*R := by
  have he := energy_transfer vset special x T F hT hTF b hb (by linarith)
  have hg' : 0 < g := by linarith
  have hN' : 0 < N := by linarith
  have hv : (b₀*S/X) * height vset x T ≤ loss + cost/X := by
    rw [div_mul_eq_mul_div, div_le_iff₀ hX, add_mul, div_mul_cancel₀ _ hX.ne']
    linarith
  have hf : (lL/2 + cg)/g ≤ lL/2 + cg :=
    (div_le_iff₀ hg').mpr (by
      linarith [mul_le_mul_of_nonneg_left hg (show 0 ≤ lL/2 + cg by linarith)])
  have hfin : b * ((R + cg)/N) ≤ (b/N)*R + cg := by
    have hu := mul_le_mul_of_nonneg_left (show b ≤ N by linarith) hc
    field_simp
    linarith
  linarith [mul_le_mul_of_nonneg_right hs hheight, mul_le_mul_of_nonneg_right hp hl2,
            mul_le_mul_of_nonneg_left leading hb]

/-- A final integer-grid checker need only verify strict inequalities
at its own resolution. Rounding costs are already in c₀ and c₁. -/
theorem grid_rejection {b A H H₀ N c₀ c₁ scale top tol : ℝ}
    (hh : 0 < H₀) (hh' : H₀ ≤ H) (hp : 0 < scale)
    (hc : 0 ≤ N*c₀+c₁) (hb : top ≤ scale*b)
    (ha : scale*A ≤ tol+31)
    (test : scale*(N*c₀+c₁) < (top-tol-31)*H₀) :
    A + (N*c₀+c₁)/H < b := by
  have hhpos : 0 < H := by linarith
  have test' : 0 < (top-tol-31) := by
    by_contra! h
    linarith [mul_nonpos_of_nonpos_of_nonneg h hh.le, mul_nonneg hp.le hc]
  have h₁ := mul_le_mul_of_nonneg_left hh' test'.le
  have h₂ := mul_le_mul_of_nonneg_right (show top-tol-31 ≤ scale*(b-A) by linarith) hhpos.le
  rw [← lt_sub_iff_add_lt', div_lt_iff₀ hhpos]
  exact lt_of_mul_lt_mul_left (by linarith : scale*(N*c₀+c₁) < scale*((b-A)*H)) hp.le

end
end Kashihara
#print axioms Kashihara.integrated
#print axioms Kashihara.area_criterion
#print axioms Kashihara.grid_rejection
