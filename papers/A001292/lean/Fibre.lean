import Lattice
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

/-!
# A volume bound by integrating the same set in two orders

The parameter t translates a box of fixed side lengths. If the possible
values of t above a point range from t₀ to t₁, charge the interval
[-(t₁-t₀), t₁-t₀] in a distinguished coordinate of the target.
We bound the outer measure of the target.
-/

noncomputable section
namespace Kashihara.Lattice
open MeasureTheory Set
open scoped ENNReal

section Product
variable {I : Type*} [Fintype I] [DecidableEq I]

abbrev Others (a : I) := {i : I // i ≠ a}

def separate (a : I) : (I → ℝ) ≃ᵐ (ℝ × (Others a → ℝ)) :=
  (MeasurableEquiv.piEquivPiSubtypeProd (fun _ : I => ℝ) (fun i => i = a)).trans
    ((MeasurableEquiv.funUnique {i : I // i = a} ℝ).prodCongr
      (MeasurableEquiv.refl (Others a → ℝ)))

lemma separate_vol (a : I) : MeasurePreserving (separate a) volume volume := by
  refine ((volume_preserving_funUnique {i : I // i = a} ℝ).prod
    (MeasurePreserving.id (volume : Measure (Others a → ℝ)))).comp
    ?_
  convert! (measurePreserving_piEquivPiSubtypeProd
    (fun _ : I => (volume : Measure ℝ)) (fun i => i = a)) using 1
  congr 2
  exact congrArg (fun d : Fintype {i : I // i = a} =>
    @Measure.pi _ (fun _ : {i : I // i = a} => ℝ) d _ (fun _ => volume))
    (Subsingleton.elim _ _)

omit [Fintype I] in
lemma separate_main (a : I) (z : ℝ) (v : Others a → ℝ) :
    (separate a).symm (z,v) a = z := by
  exact congrArg Prod.fst ((separate a).apply_symm_apply (z,v))

omit [Fintype I] in
lemma separate_other (a : I) (z : ℝ) (v : Others a → ℝ) (i : I) (hi : i ≠ a) :
    (separate a).symm (z,v) i = v ⟨i,hi⟩ := by
  exact congrArg (fun p => p.2 ⟨i,hi⟩) ((separate a).apply_symm_apply (z,v))

end Product

section Fubini
variable {J : Type*} [Fintype J]

def sweep (c : ℝ) (lo hi : ℝ → J → ℝ) : Set (ℝ × (J → ℝ)) :=
  {p | p.1 ∈ Icc 0 c ∧ p.2 ∈ Icc (lo p.1) (hi p.1)}

omit [Fintype J] in
lemma closed_sweep {c : ℝ} {lo hi : ℝ → J → ℝ}
    (hl : Continuous lo) (hu : Continuous hi) : IsClosed (sweep c lo hi) := by
  exact (isClosed_Icc.preimage continuous_fst).inter
    ((isClosed_le (hl.comp continuous_fst) continuous_snd).inter
      (isClosed_le continuous_snd (hu.comp continuous_fst)))

lemma sweep_vol {c : ℝ} {lo hi : ℝ → J → ℝ} {w : J → ℝ}
    (hl : Continuous lo) (hu : Continuous hi)
    (hw : ∀ t i, hi t i - lo t i = w i) :
    volume (sweep c lo hi) = ENNReal.ofReal c * ∏ i, ENNReal.ofReal (w i) := by
  have hms := (closed_sweep (c:=c) hl hu).measurableSet
  change (volume.prod volume) _ = _
  rw [Measure.prod_apply hms]
  have hv : (fun t => volume (Prod.mk t ⁻¹' sweep c lo hi)) =
      (Icc 0 c).indicator (fun _ => ∏ i, ENNReal.ofReal (w i)) := by
    funext t
    by_cases ht : t ∈ Icc 0 c
    · rw [indicator_of_mem ht, show Prod.mk t ⁻¹' sweep c lo hi = Icc (lo t) (hi t) by
        ext x; simp only [sweep, mem_preimage, mem_ofPred_eq, ht, true_and]]
      simp only [Real.volume_Icc_pi, hw]
    · rw [indicator_of_notMem ht, show Prod.mk t ⁻¹' sweep c lo hi = ∅ by
        ext x; simp only [sweep,mem_preimage,mem_ofPred_eq,ht,false_and, notMem_empty]]
      exact measure_empty
  rw [hv,lintegral_indicator measurableSet_Icc, setLIntegral_const,
    Real.volume_Icc, sub_zero, mul_comm]

lemma double_vol (S : Set (ℝ × (J → ℝ))) {D : Set (ℝ × (J → ℝ))}
    {c : ℝ} (hD : IsClosed D) (hb : ∀ p ∈ D, p.1 ∈ Icc 0 c)
    (hp : ∀ (v : J → ℝ) t u, (t,v) ∈ D → (u,v) ∈ D → t ≤ u →
      ∀ z : ℝ, |z| ≤ u-t → (z,v) ∈ S) : 2 * volume D ≤ volume S := by
  rw [← measure_toMeasurable (μ:=volume) S]
  change 2 * (volume.prod volume) D ≤ (volume.prod volume) _
  rw [Measure.prod_apply_symm hD.measurableSet,
      Measure.prod_apply_symm (measurableSet_toMeasurable _ _),
      ← lintegral_const_mul' _ _ (by norm_num : (2:ℝ≥0∞) ≠ ∞)]
  refine lintegral_mono (fun v => ?_)
  let B := (fun t => (t,v)) ⁻¹' D
  let T := (fun z => (z,v)) ⁻¹' toMeasurable volume S
  change 2 * volume B ≤ volume T
  have hB : IsCompact B := isCompact_Icc.of_isClosed_subset
    (hD.preimage (continuous_id.prodMk continuous_const)) (fun t ht => hb (t,v) ht)
  rcases eq_empty_or_nonempty B with hem|hn
  · simp [hem]
  obtain ⟨t,ht⟩ := hB.exists_isLeast hn
  obtain ⟨u,hu⟩ := hB.exists_isGreatest hn
  have hI : B ⊆ Icc t u := fun _ hk => ⟨ht.2 hk,hu.2 hk⟩
  have hT : Icc (-(u-t)) (u-t) ⊆ T := fun z hz =>
    subset_toMeasurable volume S (hp v t u ht.1 hu.1 (hu.2 ht.1) z (abs_le.mpr hz))
  refine (mul_le_mul_right (measure_mono hI) 2).trans (le_trans ?_ (measure_mono hT))
  rw [Real.volume_Icc, Real.volume_Icc, show u-t- -(u-t) = 2*(u-t) by ring,
    ENNReal.ofReal_mul (by norm_num), ENNReal.ofReal_ofNat]

end Fubini

variable {I : Type*} [Fintype I] [DecidableEq I]

theorem fibre_bound (a : I) (S : Set (I → ℝ)) {c : ℝ}
    {lo hi : ℝ → Others a → ℝ} {w : Others a → ℝ}
    (hl : Continuous lo) (hu : Continuous hi)
    (hw : ∀ t i, hi t i - lo t i = w i)
    (hp : ∀ (v : Others a → ℝ) t u,
      (t,v) ∈ sweep c lo hi → (u,v) ∈ sweep c lo hi → t ≤ u →
      ∀ z : ℝ, |z| ≤ u-t → (separate a).symm (z,v) ∈ S) :
    2 * (ENNReal.ofReal c * ∏ i, ENNReal.ofReal (w i)) ≤ volume S := by
  rw [← (MeasurePreserving.symm _ (separate_vol a)).measure_preimage_equiv S, ← sweep_vol hl hu hw]
  exact double_vol _ (closed_sweep hl hu) (c:=c) (fun _ h => h.1) hp

end Kashihara.Lattice
#print axioms Kashihara.Lattice.fibre_bound
