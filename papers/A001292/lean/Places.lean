import Dominance
import Vandermonde

/-!
# Common indexing for the two invariant multisets

Use [0,N) for all the roots with multiplicities, and [0,g) for
the selected roots. A different permutation can be used to sort the
full list at each absolute value. The first g terms at infinity
are themselves ordered for the Vandermonde estimate.
-/
noncomputable section
namespace Kashihara.Places
open Finset Real Newton
variable {n g : ℕ}

lemma double_count (x : ℕ → ℝ) (n : ℕ) :
    twice x (range n) = 2 * Newton.pairs x n := by
  induction n with
  | zero => simp [twice,Newton.pairs]
  | succ n ih =>
    rw [range_add_one,twice_insert _ _ _ (notMem_range_self),ih]
    conv_rhs => rw [Newton.pairs,sum_range_succ]
    have he : distTo x (range n) (x n) = ∑ j ∈ range n, |x n - x j| :=
      sum_congr rfl (fun j _ => abs_sub_comm (x j) (x n))
    rw [he,Newton.pairs,mul_add]

def Reorders (x y : ℕ → ℝ) (n : ℕ) : Prop :=
  ∃ f : ℕ → ℕ, Set.BijOn f (range n) (range n) ∧ ∀ i < n, x i = y (f i)

lemma Reorders.refl (x : ℕ → ℝ) (n : ℕ) : Reorders x x n :=
  ⟨id,Set.bijOn_id _,fun _ _ => rfl⟩

lemma Reorders.pair_eq {x y : ℕ → ℝ} (h : Reorders x y n) :
    pair x (range n) = Newton.pairs y n / n := by
  obtain ⟨f,hf,he⟩ := h
  have hd : twice x (range n) = twice y (range n) := by
    unfold twice
    apply sum_nbij f (fun _ h => hf.mapsTo h) hf.injOn hf.surjOn
    intro i hi
    apply sum_nbij f (fun _ h => hf.mapsTo h) hf.injOn hf.surjOn
    intro j hj
    rw [he i (mem_range.mp hi),he j (mem_range.mp hj)]
  rw [pair,card_range,hd,double_count,mul_div_mul_left _ _ (by norm_num : (2:ℝ) ≠ 0)]

abbrev Logs := Option ℕ → ℕ → ℝ

def special : Finset (Option ℕ) := {none,some 2,some 5}
def places (off : Finset ℕ) : Finset (Option ℕ) := special ∪ off.image some
def rest (off : Finset ℕ) (x : Logs) (n : ℕ) : ℝ :=
  ∑ ℓ ∈ off, total (x (some ℓ)) (range n)

variable {off : Finset ℕ} {x : Logs}

theorem energy_sum (h₂ : 2 ∉ off) (h₅ : 5 ∉ off)
    {a b c : ℕ → ℝ} (ha : Reorders (x none) a n)
    (hb : Reorders (x (some 2)) b n) (hc : Reorders (x (some 5)) c n) :
    energy (places off) special x (range n) = rest off x n +
      (Newton.pairs a n + Newton.pairs b n + Newton.pairs c n) / n := by
  have hs (ℓ) (hℓ : ℓ ∈ off) : some ℓ ∉ special := by
    simp only [special,mem_insert,mem_singleton,Option.some.injEq,reduceCtorEq,
      false_or,not_or]
    exact ⟨fun h => h₂ (h ▸ hℓ),fun h => h₅ (h ▸ hℓ)⟩
  have hd : Disjoint special (off.image some) := by
    rw [disjoint_left]
    intro v hv hv'
    obtain ⟨ℓ,hℓ,rfl⟩ := mem_image.mp hv'
    exact hs ℓ hℓ hv
  have hrest : (∑ v ∈ off.image some,
      if v ∈ special then pair (x v) (range n) else total (x v) (range n)) = rest off x n := by
    rw [sum_image (fun _ _ _ _ h => Option.some.inj h)]
    exact sum_congr rfl (fun i hi => if_neg (hs i hi))
  rw [energy,places,sum_union hd,hrest]
  simp [special,ha.pair_eq,hb.pair_eq,hc.pair_eq,add_div]
  ring

open Vandermonde

def clip (g : ℕ) (x : ℕ → ℝ) : Fin g → ℝ := fun i => x i.val

lemma cost_clip (g : ℕ) (y : ℕ → ℝ) :
    Vandermonde.cost (clip g y) = total y (range g) :=
  Fin.sum_univ_eq_sum_range (fun i => |y i|) g

lemma variation_clip (g : ℕ) (y : ℕ → ℝ) :
    Vandermonde.variation (clip g y) = Newton.pairs y g := by
  rw [Newton.pairs,← Fin.sum_univ_eq_sum_range]
  unfold Vandermonde.variation Vandermonde.pairs
  apply sum_congr rfl
  intro i _
  refine sum_bij (fun j _ => j.val) (fun j hj => mem_range.mpr (show j < i from mem_Iio.mp hj))
    (fun _ _ _ _ e => Fin.ext e) ?_ (fun j _ => rfl)
  intro j hj
  have h := mem_range.mp hj
  exact ⟨⟨j,h.trans i.isLt⟩,mem_Iio.mpr (show (⟨j,h.trans i.isLt⟩ : Fin g) < i from h),rfl⟩

abbrev Gaps (g : ℕ) := ℕ → Fin g → Fin g → ℝ

def directed (off : Finset ℕ) (x : Logs) (t : Gaps g) :=
  ∑ ℓ ∈ off, contact (clip g (x (some ℓ))) (t ℓ)

def finiteValue (x : Logs) (t : Gaps g) (ℓ : ℕ) :=
  value (clip g (x (some ℓ))) (t ℓ)

open Matrix

/-- The different lists of roots at infinity, 2 and 5 are allowed
to use distinct orderings. Only the first g at infinity are sorted. -/
theorem selected (h₂ : 2 ∉ off) (h₅ : 5 ∉ off)
    (hg : 0 < g) (v : Fin g → ℂ) (hv : Function.Injective v)
    (hnz : ∀ i, v i ≠ 0) (hmono : Monotone (clip g (x none)))
    (hxv : ∀ i, log ‖v i‖ = x none i) (t : Gaps g)
    (hu : ∀ ℓ ∈ ({2,5} : Finset ℕ), ∀ i j, j < i →
      t ℓ i j ≤ max (x (some ℓ) i) (x (some ℓ) j))
    (pf : 2 * log ‖(Matrix.vandermonde v).det‖ - ((g:ℝ)-1) * (∑ i : Fin g, x none i) +
        (finiteValue x t 2 + finiteValue x t 5) + (∑ ℓ ∈ off, finiteValue x t ℓ) = 0) :
    (rest off x g + directed off x t)/g ≤ energy (places off) special x (range g) + log g := by
  have hf : (∑ ℓ ∈ ({2,5} : Finset ℕ), finiteValue x t ℓ) =
      finiteValue x t 2 + finiteValue x t 5 := by simp
  rw [← hf] at pf
  have he := Vandermonde.ramification {2,5} off (Nat.cast_pos.mpr hg)
    v hv hnz (clip g (x none)) hmono hxv (fun ℓ => clip g (x (some ℓ))) t hu pf
  rw [energy_sum h₂ h₅ (Reorders.refl _ _) (Reorders.refl _ _) (Reorders.refl _ _)]
  simp only [rest,directed]
  simpa [variation_clip,cost_clip,add_assoc] using he

end Kashihara.Places
#print axioms Kashihara.Places.energy_sum
#print axioms Kashihara.Places.selected
