import Strip
import Lattice

noncomputable section
namespace Kashihara.Lattice
open Finset MeasureTheory Kashihara.Polygon
open scoped ENNReal Matrix

/-!
# From one lattice point to a certificate on all the positions

The r individual coordinates correspond to fractional parts. The
core includes both ends of the interval [x-q,x]. Any finite number
of further positions can be inserted there. The two fixed endpoints
0 and 1 are appended last. The bound on the volume of the body is
a hypothesis in this module.
-/

abbrev Full (r : ℕ) (α : Type*) := Index r ⊕ (α ⊕ Fin 2)
variable {r : ℕ} {α : Type*}

def core (u : Fin r → ℝ) (x q : ℝ) : Index r → ℝ := Sum.elim u ![x,x-q]

def pos (u : Fin r → ℝ) (x q : ℝ) (z : α → ℝ) : Full r α → ℝ :=
  Sum.elim (core u x q) (Sum.elim z ![0,1])

def lab (N j : ℤ) (n : Fin r → ℤ) : Full r α → ℤ :=
  Sum.elim (Sum.elim n (fun _ => j)) (Sum.elim (fun _ => j) ![0,N])

abbrev endpt (i : Fin 2) : Full r α := Sum.inr (.inr i)

def levels (u : Fin r → ℝ) (x q v : ℝ) : Index r → ℝ :=
  fun i => roof (x-v) x (core u x q i)

variable {N j : ℤ} {n : Fin r → ℤ} {u : Fin r → ℝ} {x q v : ℝ}
  {z : α → ℝ} {F : Finset (Index r)}

theorem core_res (i : Index r) :
    (N:ℝ)*core u x q i - (lab (α:=α) N j n (.inl i) : ℝ) = errors u x q N j n i := by
  cases i with
  | inl i => rfl
  | inr i => fin_cases i <;> rfl

lemma extend_given (hq : 0 < q) (hqv : q ≤ v)
    (hN : 0 < N) (hF : ∀ i, Sum.inr i ∉ F)
    (hz : ∀ i, x-q ≤ z i ∧ z i ≤ x)
    {h l : ℝ} {e : Index r → ℝ} (hh : 0 ≤ h) (hl : 0 ≤ l)
    (hout : ∀ i ∉ F, e i = 0)
    (hcore : ∀ i, -levels u x q v i*l - e i ≤ errors u x q N j n i ∧
                    errors u x q N j n i ≤ levels u x q v i*h + e i)
    (h₀ : v ≤ x) (h₁ : x ≤ 1) :
    ∀ i : Full r α,
      let t := pos u x q z i
      let y := (N:ℝ)*t - lab N j n i
      let b := Sum.elim e (fun _ => 0) i
      (-roof (x-v) x t*l - b ≤ y ∧ y ≤ roof (x-v) x t*h + b) := by
  have h₀' : 0 ≤ x-v := sub_nonneg.mpr h₀
  have hv : x-v ≤ x := by linarith
  intro i
  cases i with
  | inl i =>
    simpa only [pos, Sum.elim_inl, levels, ← core_res (α:=α)] using hcore i
  | inr t =>
    cases t with
    | inl a =>
      obtain ⟨ha,hb⟩ := hz a
      have hc := (hcore (.inr 1)).1
      have hd := (hcore (.inr 0)).2
      rw [hout _ (hF 1)] at hc
      rw [hout _ (hF 0)] at hd
      simp only [levels,core,errors, Sum.elim_inr, Matrix.cons_val_one,
        Matrix.cons_val_zero,plateau (show x-v ≤ x-q by linarith) (by linarith : x-q ≤ x),
        plateau hv (le_refl x)] at hc hd
      have hN' := Int.cast_pos (R:=ℝ) |>.mpr hN
      simp only [pos,lab,Sum.elim_inl,Sum.elim_inr,plateau (show x-v ≤ z a by linarith) hb]
      constructor <;> linarith [mul_le_mul_of_nonneg_left ha hN'.le,
        mul_le_mul_of_nonneg_left hb hN'.le]
    | inr b =>
      have a := roof_nonneg h₀' hv h₁ le_rfl zero_le_one
      have d := roof_nonneg h₀' hv h₁ zero_le_one le_rfl
      fin_cases b <;> simp [lab,pos] <;> constructor <;>
        linarith [mul_nonneg a hh,mul_nonneg a hl,mul_nonneg d hh,mul_nonneg d hl]

lemma pos_unit (hq : 0 < q) (hqv : q ≤ v) (h₀ : v ≤ x) (h₁ : x ≤ 1)
    (hu : ∀ i, 0 ≤ u i ∧ u i ≤ 1) (hz : ∀ i, x-q ≤ z i ∧ z i ≤ x) :
    ∀ i, 0 ≤ pos u x q z i ∧ pos u x q z i ≤ 1 := by
  rintro ((i|i)|(a|b))
  · exact hu i
  · fin_cases i <;> simp [pos,core] <;> constructor <;> linarith
  · exact ⟨le_trans (by linarith) (hz a).1, (hz a).2.trans h₁⟩
  · fin_cases b <;> simp [pos]

variable [Fintype α]

theorem long_positions (u : Fin r → ℝ) (x q v : ℝ)
    (F : Finset (Index r)) (z : α → ℝ)
    (hq : 0 < q) (hqv : q ≤ v) (hv : v ≤ 0.001)
    (h₀ : v ≤ x) (h₁ : x ≤ 1) (hF : ∀ i, Sum.inr i ∉ F)
    (hu : ∀ i, 0 ≤ u i ∧ u i ≤ 1) (hz : ∀ i, x-q ≤ z i ∧ z i ≤ x)
    (hvol : ENNReal.ofReal (q * 2^(r+2)) < volume (body F (levels u x q v) 0.248)) :
    ∃ N : ℕ, ∃ label : Full r α → ℕ, 0 < N ∧ (N:ℝ)*q ≤ 0.248 ∧
      label (endpt 0) = 0 ∧ label (endpt 1) = N ∧ (∀ i, label i ≤ N) ∧
      (let err := fun i => (N:ℝ)*pos u x q z i - coord label i
       (∀ i, |err i| ≤ 0.248) ∧
       Valid (coord label) err (endpt 0) (endpt 1) (N*0.2483)) := by
  have hu' := pos_unit hq hqv h₀ h₁ hu hz
  have h₀' := sub_nonneg.mpr h₀
  have hv' : x-v ≤ x := by linarith
  obtain ⟨N,j,n,hN,hNq,hm⟩ := long_cut u x q 0.248 F (levels u x q v)
    hq (by norm_num) (fun _ => roof_le_one h₀' h₁ _) hF hvol
  obtain ⟨h,l,e,hh,hl,he,hout,hcost,hcore⟩ := hm
  let E : Full r α → ℝ := Sum.elim e (fun _ => 0)
  let L := lab (α:=α) N j n
  let U := pos u x q z
  let Y := fun i => (N:ℝ)*U i - L i
  have hN' : 0 < (N:ℝ) := Int.cast_pos.mpr hN
  have E₀ (i) : 0 ≤ E i := by
    cases i
    · exact he _
    · exact le_rfl
  have ce : h+l+(∑ i, E i) ≤ 0.248 := by
    rw [Fintype.sum_sum_type]
    simpa [E] using hcost
  have he' : ∀ i, -roof (x-v) x (U i)*l - E i ≤ Y i ∧ Y i ≤ roof (x-v) x (U i)*h + E i :=
    extend_given hq hqv hN hF hz hh hl hout hcore h₀ h₁
  have bound (i) : |Y i| ≤ 0.248 := by
    have e' := single_le_sum (fun k _ => E₀ k) (mem_univ i)
    have a := roof_le_one h₀' h₁ (U i)
    rw [abs_le]
    constructor <;> linarith [(he' i).1,(he' i).2,
      mul_le_mul_of_nonneg_right a hl, mul_le_mul_of_nonneg_right a hh]
  have lb (i) : 0 ≤ L i := by
    by_contra! hn
    have hli : (L i:ℝ) + 1 ≤ 0 := by exact_mod_cast (show L i + 1 ≤ 0 by omega)
    have t := (abs_le.mp (bound i)).2
    unfold Y at t
    linarith [mul_nonneg hN'.le (show 0 ≤ U i from (hu' i).1)]
  have ub (i) : L i ≤ N := by
    by_contra! hn
    have hli : (N:ℝ) + 1 ≤ L i := by exact_mod_cast (show N + 1 ≤ L i by omega)
    have t := (abs_le.mp (bound i)).1
    unfold Y at t
    linarith [mul_le_mul_of_nonneg_left (show U i ≤ 1 from (hu' i).2) hN'.le]
  let J := fun i => (L i).toNat
  have hel (i) : coord J i = (L i:ℝ) := by
    rw [coord, show J i = (L i).toNat by rfl, ← Int.cast_natCast, Int.toNat_of_nonneg (lb i)]
  have hcast : (N.toNat:ℝ) = N := by rw [← Int.cast_natCast, Int.toNat_of_nonneg hN.le]
  have hs : J (endpt 0) = 0 := by simp [J,L,lab,endpt]
  have ht : J (endpt 1) = N.toNat := by simp [J,L,lab,endpt]
  have hj (i) : J i ≤ N.toNat := Int.toNat_le_toNat (ub i)
  refine ⟨N.toNat,J,by omega,by rwa [hcast],hs,ht,hj,?_⟩
  dsimp only
  rw [hcast]
  have eY : (fun i => (N:ℝ)*pos u x q z i - coord J i) = Y := by
    funext i
    simp only [Y,hel,U]
  rw [eY]
  have order (i k) (ht : coord J i < coord J k) : U i ≤ U k := by
    rw [hel,hel, Int.cast_lt] at ht
    have hli : (L i:ℝ)+1 ≤ L k := by exact_mod_cast (show L i+1 ≤ L k by omega)
    have ha := (abs_le.mp (bound i)).2
    have hb := (abs_le.mp (bound k)).1
    unfold Y at ha hb
    apply le_of_mul_le_mul_left _ hN'
    linarith
  exact ⟨fun i => by simpa only [hel, Y, U] using bound i,strip hN' (by simp [coord,hs]) (by simp [coord,ht,hcast]) hu'
    (fun i => by unfold Y; rw [hel]; ring) order h₀' hv' h₁ (by linarith)
    hh hl E₀ ce he'⟩

end Kashihara.Lattice
#print axioms Kashihara.Lattice.long_positions
