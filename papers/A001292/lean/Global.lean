import Valuations

/-!
# Global estimates for the whole multiset

From the local splittings, the endpoint coefficients and the content,
recover the two required global estimates. Product formulas here only
concern rational integers. All finite logarithmic radii come with a
permutation of [0,N) and may be ordered independently.
-/
noncomputable section
namespace Kashihara.Places
open Finset Real Polynomial Polygon Decimal Newton
variable {K : Type*} [Field K] {ι : Type*} [Fintype ι]
variable {N A B c ℓ : ℕ} {j t : ι → ℕ} {coef : ι → ℤ}
variable {x : Logs} {off : Finset ℕ}

def reading (K : Type*) [Field K] (j t : ι → ℕ) (coef : ι → ℤ) : K[X] :=
  ∑ i, monomial (j i) (term K coef t i)

structure FiniteForm (K : Type*) [Field K] (j t : ι → ℕ) (coef : ι → ℤ)
    (N A B c : ℕ) (x : Logs) (ℓ : ℕ) where
  v : AbsoluteValue K ℝ
  na : IsNonarchimedean v
  ten : v 10 = exp (-nu 10 ℓ)
  y : ℕ → ℝ
  perm : Reorders (x (some ℓ)) y N
  split : Splitting K v j t coef N y (-nu A ℓ)
  bottom : v ((reading K j t coef).coeff 0) = exp (-nu B ℓ)
  content : (reading K j t coef).gaussNorm v 1 = exp (-nu c ℓ)

structure ArchForm (j t : ι → ℕ) (coef : ι → ℤ) (N A B : ℕ) (x : Logs) where
  y : ℕ → ℝ
  perm : Reorders (x none) y N
  split : Splitting ℂ norm j t coef N y (log A)
  bottom : ‖(reading ℂ j t coef).coeff 0‖ = exp (log B)

lemma Reorders.sum_eq {u w : ℕ → ℝ} (h : Reorders u w N) (f : ℝ → ℝ) :
    ∑ i ∈ range N, f (u i) = ∑ i ∈ range N, f (w i) := by
  obtain ⟨b,hb,hf⟩ := h
  exact sum_nbij b (fun _ hi => hb.mapsTo hi) hb.injOn hb.surjOn
    (fun i hi => by rw [hf i (mem_range.mp hi)])

lemma bottom_product (a : K) (r : ℕ → K)
    (fac : (reading K j t coef) = C a * ∏ i ∈ range N, (X - C (r i))) :
    (reading K j t coef).coeff 0 = a * ∏ i ∈ range N, -r i := by
  simp [fac,coeff_zero_eq_eval_zero,eval_prod]

lemma ArchForm.sum (f : ArchForm j t coef N A B x) :
    (∑ i ∈ range N, f.y i) = log B - log A := by
  have he := f.bottom
  rw [bottom_product f.split.a f.split.r f.split.fac,norm_mul,norm_prod,f.split.hn] at he
  have h (i) (hi : i ∈ range N) : ‖-f.split.r i‖ = exp (f.y i) := by
    rw [norm_neg,f.split.hr i (mem_range.mp hi)]
  rw [prod_congr rfl h,← exp_sum,←exp_add,exp_eq_exp] at he
  linarith

lemma FiniteForm.sum (f : FiniteForm K j t coef N A B c x ℓ) :
    (∑ i ∈ range N, f.y i) = nu A ℓ - nu B ℓ := by
  have he := f.bottom
  rw [bottom_product f.split.a f.split.r f.split.fac,map_mul,map_prod,f.split.hn] at he
  have h (i) (hi : i ∈ range N) : f.v (-f.split.r i) = exp (f.y i) := by
    rw [f.v.map_neg,f.split.hr i (mem_range.mp hi)]
  rw [prod_congr rfl h,← exp_sum,←exp_add,exp_eq_exp] at he
  linarith

theorem FiniteForm.total_eq (f : FiniteForm K j t coef N A B c x ℓ) :
    total (x (some ℓ)) (range N) = nu A ℓ + nu B ℓ - 2*nu c ℓ := by
  have ha : f.split.a ≠ 0 := by
    intro h
    have e := f.split.hn
    rw [h,map_zero] at e
    exact (exp_pos _).ne e
  have hr (i) (hi : i < N) : f.split.r i ≠ 0 := by
    intro h
    have e := f.split.hr i hi
    rw [h,map_zero] at e
    exact (exp_pos _).ne e
  have he := gauss_total f.v f.na f.split.a f.split.r ha hr
  dsimp only at he
  have fac : reading K j t coef = C f.split.a * ∏ i ∈ range N, (X - C (f.split.r i)) :=
    f.split.fac
  rw [← fac,f.content,f.split.hn,f.bottom,log_exp,log_exp,log_exp] at he
  rw [total,f.perm.sum_eq (fun z => |z|)]
  have e (i) (hi : i ∈ range N) : |log (f.v (f.split.r i))| = |f.y i| := by
    rw [f.split.hr i (mem_range.mp hi),log_exp]
  rw [sum_congr rfl e] at he
  linarith


/-- The integers A,B,c are the absolute values of the top and bottom
coefficients, and the content. The finite set may include any extra
primes needed for the selected submultiset. -/
structure Forms (K : Type*) [Field K] (j t : ι → ℕ) (coef : ι → ℤ)
    (N A B c : ℕ) (off : Finset ℕ) (x : Logs) where
  h₂ : 2 ∉ off
  h₅ : 5 ∉ off
  prime : ∀ ℓ ∈ off, Nat.Prime ℓ
  hA : 0 < A
  hB : 0 < B
  hc : 0 < c
  sA : A.primeFactors ⊆ finiteSet off
  sB : B.primeFactors ⊆ finiteSet off
  sc : c.primeFactors ⊆ finiteSet off
  arch : ArchForm j t coef N A B x
  fin : ∀ ℓ ∈ finiteSet off, FiniteForm K j t coef N A B c x ℓ

variable (F : Forms K j t coef N A B c off x)

def Forms.two := F.fin 2 (by simp [finiteSet])
def Forms.five := F.fin 5 (by simp [finiteSet])

lemma Forms.rest_eq (f : Forms K j t coef N A B c off x) :
    rest off x N = (∑ ℓ ∈ off, nu A ℓ) + (∑ ℓ ∈ off, nu B ℓ) -
      2*log (part c off) := by
  rw [rest,log_part c f.prime,mul_sum,← sum_add_distrib,← sum_sub_distrib]
  refine sum_congr rfl fun ℓ hℓ => ?_
  exact (f.fin ℓ (by simp [finiteSet,hℓ])).total_eq

lemma Forms.endpoints (f : Forms K j t coef N A B c off x) :
    rest off x N = profile f.arch.y (log A) N 0 + profile f.arch.y (log A) N N +
      profile f.two.y (-nu A 2) N 0 + profile f.two.y (-nu A 2) N N +
      profile f.five.y (-nu A 5) N 0 + profile f.five.y (-nu A 5) N N -
      2*log (part c off) := by
  simp only [at_zero,at_end,f.arch.sum,f.two.sum,f.five.sum]
  rw [f.rest_eq]
  linarith [split_nu f.h₂ f.h₅ f.hA f.sA,split_nu f.h₂ f.h₅ f.hB f.sB]

lemma height_sum (h₂ : 2 ∉ off) (h₅ : 5 ∉ off) (x : Logs) (N : ℕ) :
    height (places off) x (range N) =
      (total (x none) (range N) + total (x (some 2)) (range N) +
       total (x (some 5)) (range N) + rest off x N)/N/2 := by
  have hd : Disjoint special (off.image some) := by
    rw [disjoint_left]
    intro v hv hv'
    obtain ⟨ℓ,hℓ,rfl⟩ := mem_image.mp hv'
    simp [special,show ℓ ≠ 2 from fun e => h₂ (e ▸ hℓ),
        show ℓ ≠ 5 from fun e => h₅ (e ▸ hℓ)] at hv
  rw [height,places,sum_union hd,sum_image (fun _ _ _ _ h => Option.some.inj h)]
  simp [rest,special,mean,add_div,sum_div,add_assoc]

theorem Forms.height_eq (f : Forms K j t coef N A B c off x) (hN : 0 < N)
    (h : ∀ i < N, f.arch.y i ≤ 0) :
    height (places off) x (range N) = (log (A:ℝ) - log c)/N := by
  have he : total (x none) (range N) = log A - log B := by
    rw [total,f.arch.perm.sum_eq (fun z => |z|)]
    have ht (i) (hi : i ∈ range N) : |f.arch.y i| = -f.arch.y i :=
      abs_of_nonpos (h i (mem_range.mp hi))
    rw [sum_congr rfl ht,sum_neg_distrib,f.arch.sum]
    ring
  rw [height_sum f.h₂ f.h₅,he,f.two.total_eq,f.five.total_eq,
    f.rest_eq,log_part c f.prime]
  field_simp
  linarith [split_nu f.h₂ f.h₅ f.hA f.sA,split_nu f.h₂ f.h₅ f.hB f.sB,
    split_nu f.h₂ f.h₅ f.hc f.sc]

open Kashihara.Lattice
variable {d H s R : ℕ} {coeff : Index d → ℤ}
variable {V : ℝ}

abbrev WordForms (K : Type*) [Field K] (d H s N A B c : ℕ)
    (coeff : Index d → ℤ) (off : Finset ℕ) (x : Logs) :=
  Forms K (assign d H s N) (slot d H s) coeff N A B c off x

set_option maxHeartbeats 500000 in
theorem full_energy (f : WordForms K d H s N A B c coeff off x)
    (cert : Certificate d H s N (common d) V) (hH : 0 < H)
    (hc : ∀ i, |(coeff i:ℝ)| ≤ 4*(common d:ℝ)) :
    energy (places off) special x (range N) ≤
      0.2483*scale H N + 2*log (4*((d:ℝ)+2)*common d) - 2*log (part c off) := by
  have hl := (common_properties d).1
  have hn : (0:ℝ) < N := Nat.cast_pos.mpr cert.positive
  rw [energy_sum f.h₂ f.h₅ f.arch.perm f.two.perm f.five.perm]
  apply three_places hn cert.first cert.last cert.within cert.paths
    (show (0:ℝ) < (H:ℝ)/N by positivity) (cert.position hH) _
    f.two.v f.five.v f.two.na f.five.na _ _ f.arch.split f.two.split f.five.split f.endpoints
  · intro i
    rw [card_index,exp_log (by positivity),Nat.cast_add,Nat.cast_ofNat]
    linarith [mul_le_mul_of_nonneg_left (hc i) (by positivity : (0:ℝ) ≤ d+2)]
  · rw [f.two.ten,nu_ten.1]
  · rw [f.five.ten,nu_ten.2]

theorem full_height (f : WordForms K d H s N A B c coeff off x)
    (cert : Certificate d H s N (common d) V) (hd : 5 ≤ d) (hH : 0 < H)
    (hc : ∀ i, |(coeff i:ℝ)| ≤ 4*(common d:ℝ))
    (len : 10^(H-1) ≤ R)
    (val : ‖eval 1 (sparse d H s N coeff)‖ = (common d:ℝ) * R)
    (div : c ∣ common d * R) (small : smallPart R d) :
    scale H N - (((15*d+8)*log 10 + log 11) + log (part c off))/N ≤
      height (places off) x (range N) := by
  have hl := (common_properties d).1
  have hn : (0:ℝ) < N := Nat.cast_pos.mpr cert.positive
  obtain ⟨ha,hr⟩ := cert.arch hd hH (Nat.cast_pos.mpr hl) hc len val f.arch.split
  have h₀ : 0 ≤ scale H N := by unfold scale; linarith [cert.size]
  have hr' (i) (hi : i < N) : f.arch.y i ≤ 0 := by linarith [hr i hi]
  have hb := content_bound ((by positivity : 0 < (10:ℕ)^(H-1)).trans_le len) f.hc
    div small f.h₂ f.h₅ f.prime f.sc
  rw [f.height_eq cert.positive hr']
  field_simp
  linarith [log_natCast_nonneg (common d)]

end Kashihara.Places
#print axioms Kashihara.Places.FiniteForm.total_eq
#print axioms Kashihara.Places.full_energy
#print axioms Kashihara.Places.full_height
