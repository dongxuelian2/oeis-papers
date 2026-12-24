import SieveLog

/-!
# Pairing the 840th roots

Sum the first layers by reflecting the half-set of primitive residues.
The inclusion-exclusion formula needs eight applications of the
dyadic estimate. The argument is uniform in the truncation length.
-/
noncomputable section
namespace Kashihara.SieveLog
open Real Finset Tests

set_option maxRecDepth 10000 in
set_option maxHeartbeats 4000000 in
theorem count : units.card = 96 := by
  rw [units]
  decide +kernel

lemma cop (i : ℕ) : i.Coprime 210 ↔ i.Coprime 840 := by
  constructor
  · intro h
    have h₂ : i.Coprime 2 := Nat.Coprime.coprime_dvd_right (by decide) h
    exact h₂.mul_right (h₂.mul_right h)
  · exact Nat.Coprime.coprime_dvd_right (by decide)

def mirror (k : ℕ) := 840-k

lemma disjoint : Disjoint units (units.image mirror) := by
  apply disjoint_left.mpr
  intro i hi hj
  obtain ⟨k,hk,rfl⟩ := mem_image.mp hj
  simp only [units,mem_filter,mem_range,mirror] at hi hk
  omega

lemma residues :
    (Icc 1 840).filter (fun i => i.Coprime 210) = units ∪ units.image mirror := by
  ext i
  simp only [mem_filter,mem_Icc,mem_union,mem_image,units,mem_range,mirror,cop]
  constructor
  · rintro ⟨⟨hi,hi'⟩,hc⟩
    by_cases h : i < 420
    · exact Or.inl ⟨h,hi,hc⟩
    · have h₀ : i ≠ 420 := by rintro rfl; revert hc; decide
      have h₁ : i ≠ 840 := by rintro rfl; revert hc; decide
      exact Or.inr ⟨840-i,⟨by omega,by omega,(Nat.coprime_self_sub_left hi').mpr hc⟩,
        by omega⟩
  · rintro (⟨_,_,h⟩|⟨k,⟨hk,_,hc⟩,rfl⟩)
    · exact ⟨by omega,h⟩
    · exact ⟨by omega,(Nat.coprime_self_sub_left (by omega)).mpr hc⟩

lemma inject : Set.InjOn mirror (↑units) := by
  intro i hi j hj h
  simp only [mem_coe,units,mem_filter,mem_range,mirror] at hi hj h
  omega

def slot (i l : ℕ) := log ((l:ℝ)+i/840)

def term (i l : ℕ) := log (1-(1-2*(i:ℝ)/840)^2/(2*(l:ℝ)+1)^2)

lemma pair (i l : ℕ) (hi : i ∈ units) :
    term i l = slot i l + slot (mirror i) l - 2*log ((l:ℝ)+1/2) := by
  simp only [units,mem_filter,mem_range] at hi
  have hi' : 0 < i := hi.2.1
  have hj : 0 < mirror i := by unfold mirror; omega
  have eq : 1-(1-2*(i:ℝ)/840)^2/(2*(l:ℝ)+1)^2 =
      ((l:ℝ)+i/840) * ((l:ℝ)+mirror i/840) / ((l:ℝ)+1/2)^2 := by
    rw [mirror,Nat.cast_sub (by omega : i ≤ 840),Nat.cast_ofNat]
    field_simp
    ring
  rw [term,eq,log_div (by positivity) (by positivity),log_mul (by positivity) (by positivity),
    log_pow,Nat.cast_ofNat,slot,slot]

lemma singleton (l : ℕ) : block 2 2 l = log ((l:ℝ)+1/2) := by
  rw [block,show (Icc 1 2).filter (fun i => i.Coprime 2) = {1} by decide,sum_singleton]
  norm_num

lemma row (l : ℕ) :
    ∑ i ∈ units, term i l = block 840 210 l - 192 * block 2 2 l := by
  rw [sum_congr rfl (fun i hi => pair i l hi),sum_sub_distrib,sum_add_distrib,
    sum_const,nsmul_eq_mul,count,singleton,block,residues,sum_union disjoint,sum_image inject]
  simp only [slot,Nat.cast_ofNat]
  ring

def D (m : ℕ) := ∑ i ∈ units, ∑ l ∈ range m, term i l

theorem combine (m : ℕ) : D m = total 840 210 m - 192 * odds 1 m := by
  rw [D,sum_comm,odds,mul_one,total,total,mul_sum,← sum_sub_distrib]
  exact sum_congr rfl (fun l _ => row l)

theorem expand (m : ℕ) :
    total 840 210 m = odds 420 m - odds 140 m - odds 84 m - odds 60 m +
      odds 28 m + odds 20 m + odds 12 m - odds 4 m := by
  have t₇ (a : ℕ) : total (7*a) 210 m = total (7*a) 30 m - total a 30 m :=
    sieve 7 30 a m (by decide) (by decide)
  have t₅ (a : ℕ) : total (5*a) 30 m = total (5*a) 6 m - total a 6 m :=
    sieve 5 6 a m (by decide) (by decide)
  have t₃ (a : ℕ) : total (3*a) 6 m = total (3*a) 2 m - total a 2 m :=
    sieve 3 2 a m (by decide) (by decide)
  unfold odds
  rw [t₇ 120,t₅ 168,t₅ 24,t₃ 280,t₃ 40,t₃ 56,t₃ 8]
  ring

set_option maxHeartbeats 900000 in
theorem truncation (m : ℕ) (hm : 0 < m) :
    -(4*(1/(24*(m:ℝ)))) ≤ D m + 96 * log 2 ∧ D m + 96 * log 2 ≤ 196*(1/(24*(m:ℝ))) := by
  rw [combine,expand]
  have h₁ := dyadic 1 m (by decide) hm
  have h₄ := dyadic 4 m (by decide) hm
  have h₁₂ := dyadic 12 m (by decide) hm
  have h₂₀ := dyadic 20 m (by decide) hm
  have h₂₈ := dyadic 28 m (by decide) hm
  have h₆₀ := dyadic 60 m (by decide) hm
  have h₈₄ := dyadic 84 m (by decide) hm
  have h₁₄₀ := dyadic 140 m (by decide) hm
  have h₄₂₀ := dyadic 420 m (by decide) hm
  simp only [leading,Nat.cast_ofNat,Nat.cast_one] at *
  constructor
  · linarith only [h₁.2,h₄.2,h₁₂.1,h₂₀.1,h₂₈.1,h₆₀.2,h₈₄.2,h₁₄₀.2,h₄₂₀.1]
  · linarith only [h₁.1,h₄.1,h₁₂.2,h₂₀.2,h₂₈.2,h₆₀.1,h₈₄.1,h₁₄₀.1,h₄₂₀.2]

end Kashihara.SieveLog
#print axioms Kashihara.SieveLog.truncation
#print axioms Kashihara.SieveLog.count
#print axioms Kashihara.SieveLog.combine
#print axioms Kashihara.SieveLog.expand
