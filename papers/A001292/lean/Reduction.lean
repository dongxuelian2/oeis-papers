import Factorization
import Applied
import Synthesis
import TenPart
import Screen

/-!
# Conditional reduction for unpadded rotations of width at least 39

Word.reduce_large starts with the actual natural numbers m and k.
The conclusion is the existence of a valid degree and integer
coefficients, together with a primitive factorization. Under a power equality,
the selected degree lies in [1,N] for every such factorization and
the data collected in Evidence imply a contradiction.

Word.exclusion assumes the availability of this data under the power
hypothesis whenever the basic size and rounding bounds hold. This
input includes the raw large-field spectral inequality, field and
pointwise matrix and uniformizer data. Synthesis.lean derives
the mean-height bound from this input. The numerical parameters
are proved in Frequencies.lean. The precise hypothesis is Remaining.
-/
noncomputable section
namespace Kashihara.Word
open Decimal Places Losses Applied Kashihara.Lattice
open Real (log)
open Finset

variable {d m k N p y e : ℕ} {K : Type*} [Field K] [Algebra ℚ K] {coef : Index d → ℤ}

abbrev Adequate (d m k N : ℕ) : Prop :=
  let H := digitsThrough d m
  let s := digitsThrough d k
  0 < N ∧ (∀ i, |residual d H s N i| ≤ 0.2483) ∧
    100*d ≤ (H:ℝ)/N ∧ 16*840+100 ≤ (H:ℝ)/N*log 10

/-- Indexing and content, the selected root set in the field,
the good and bad prime input, and the n=840 spectral tests. The
actual coefficients and the size of the selected part are fixed. -/
structure Evidence (K : Type*) [Field K] [Algebra ℚ K] (hd : 0 < d) (hm : m < 10^d)
    (hk : k < m) (hc : Cleared m k coef) (N p : ℕ) (F : Factors d m k N coef) where
  A : ℕ
  B : ℕ
  off : Finset ℕ
  x : Logs
  t : Gaps (F.size p)
  forms : WordForms K d (digitsThrough d m) (digitsThrough d k) N A B F.c coef off x
  sel : Roots forms (F.kept p) t
  loss : ℝ
  ledger : Ledger (F.data hd hm hk hc p) x t off N loss
  tests : Spectral.Family (F.size p) (height (places off) x (range (F.size p))) loss

theorem inconsistent [IsGalois ℚ K] (hd : 5 ≤ d) (hm : m < 10^d) (hk : k < m)
    (hl : 10^(d-1) ≤ m) (hc : Cleared m k coef)
    (bound : ∀ i, |(coef i:ℝ)| ≤ 4*(common d:ℝ))
    (cert : Certificate d (digitsThrough d m) (digitsThrough d k) N (common d) 30000000)
    (hp : p.Prime) (hy : 0 < y) (hyp : rotation m k = y^p)
    {F : Factors d m k N coef} (a : Evidence K (by omega : 0 < d) hm hk hc N p F) : False := by
  have hd₀ : 0 < d := by omega
  have hH : 0 < digitsThrough d m := (Nat.zero_le _).trans_lt (digit_bounds hd₀ hl hm hk).1
  have hg := F.size_pos hd₀ hm hk hc cert.positive hp hy hyp
  have hg' := F.size_le p cert
  apply Applied.incompatible (K:=K) hd hH cert hp hy hyp (length hm hk).1
    (ten_part hd hl hm hk)
  exact ⟨coef,bound,sparse_value hd₀ hm hk hc N,a.A,a.B,F.c,F.size p,hg,hg',
    a.off,a.x,a.t,a.forms,a.sel.selected hg,F.data hd₀ hm hk hc p,a.loss,a.ledger,a.tests.data⟩

/-- The same certificate and the same coefficients work simultaneously
for every candidate prime exponent. -/
theorem reduce_large (K : Type*) [Field K] [Algebra ℚ K] [IsGalois ℚ K] (hd : 39 ≤ d)
    (hl : 10^(d-1) ≤ m) (hm : m < 10^d) (hk : k < m) :
    ∃ N, ∃ coef : Index d → ℤ, ∃ hc : Cleared m k coef,
      Certificate d (digitsThrough d m) (digitsThrough d k) N (common d) 30000000 ∧
      (∀ i, |(coef i:ℝ)| ≤ 4*(common d:ℝ)) ∧
      (∃ F : Factors d m k N coef, Primitive F) ∧
      ∀ p y : ℕ, p.Prime → 0 < y → rotation m k = y^p →
        ∀ F : Factors d m k N coef, (0 < F.size p ∧ F.size p ≤ N) ∧
          IsEmpty (Evidence K (by omega : 0 < d) hm hk hc N p F) := by
  obtain ⟨N,hN⟩ := every_rotation hd hl hm hk
  obtain ⟨a,hc,ha⟩ := clear hm hk
  refine ⟨N,a,hc,hN,ha,factorization (by omega) hm hk hc N,
    fun p y hp hy hyp F => ⟨?_,?_⟩⟩
  · exact ⟨F.size_pos (by omega) hm hk hc hN.positive hp hy hyp,F.size_le p hN⟩
  · exact ⟨inconsistent (by omega) hm hk hl hc ha hN hp hy hyp⟩

/-- Local and spectral input for a given primitive factorization. -/
def Remaining (K : Type*) [Field K] [Algebra ℚ K] (hd : 39 ≤ d) (hm : m < 10^d) (hk : k < m) : Prop :=
  ∀ p y : ℕ, p.Prime → 2 ≤ y → rotation m k = y^p →
  ∀ N, Adequate d m k N → ∀ coef : Index d → ℤ, ∀ hc : Cleared m k coef,
    (∀ i, |(coef i:ℝ)| ≤ 4*(common d:ℝ)) →
      ∀ F : Factors d m k N coef, Primitive F →
        Nonempty (Evidence K (by omega : 0 < d) hm hk hc N p F)

theorem exclusion [IsGalois ℚ K] (hd : 39 ≤ d) (hl : 10^(d-1) ≤ m) (hm : m < 10^d)
    (hk : k < m) (input : Remaining K hd hm hk) (he : 2 ≤ e) (hy : 2 ≤ y) :
    rotation m k ≠ y^e := by
  intro hyp
  obtain ⟨p,z,hp,hz,hpow⟩ := Screen.prime_reduction he hy hyp
  obtain ⟨N,a,hc,hN,ha,⟨F,hF⟩,h⟩ := reduce_large K hd hl hm hk
  have hn : Adequate d m k N := ⟨hN.positive,hN.deviations,hN.spacing,hN.size⟩
  obtain ⟨evidence⟩ := input p z hp hz hpow N hn a hc ha F hF
  exact (h p z hp (by omega) hpow F).2.false evidence

end Kashihara.Word
#print axioms Kashihara.Word.reduce_large
#print axioms Kashihara.Word.exclusion
