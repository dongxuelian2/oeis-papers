import Tests
import Mathlib.Analysis.SpecialFunctions.Stirling

/-!
# A finite substitute for the trigonometric product

Sum logarithms over a full set of reduced residues in each successive
unit interval. Removing multiples of a new prime simply changes the
denominator. After the final sieving step a pair of finite
factorials suffices.
-/
noncomputable section
namespace Kashihara.SieveLog
open Real Finset Stirling

def block (a r l : ℕ) : ℝ :=
  ∑ i ∈ (Icc 1 a).filter (fun i => i.Coprime r), log ((l:ℝ)+i/(a:ℝ))

def total (a r m : ℕ) : ℝ := ∑ l ∈ range m, block a r l

lemma remove (p r a l : ℕ) (hp : p.Prime) (hc : p.Coprime r) :
    block (p*a) (p*r) l = block (p*a) r l - block a r l := by
  let t := (Icc 1 (p*a)).filter (fun i => i.Coprime r)
  let f := fun i : ℕ => log ((l:ℝ)+i/((p*a:ℕ):ℝ))
  have h₁ : t.filter (fun i => ¬ p ∣ i) = (Icc 1 (p*a)).filter (fun i => i.Coprime (p*r)) := by
    ext i
    simp only [t,mem_filter,Nat.coprime_mul_iff_right,← hp.coprime_iff_not_dvd,
      show p.Coprime i ↔ i.Coprime p from Nat.coprime_comm]
    tauto
  have h₂ : block a r l = ∑ i ∈ t.filter (fun i => p ∣ i), f i := by
    apply sum_bij (fun i _ => p*i)
    · intro i hi
      simp only [mem_filter,mem_Icc] at hi
      simp only [t,mem_filter,mem_Icc]
      exact ⟨⟨⟨Nat.mul_pos hp.pos hi.1.1,Nat.mul_le_mul_left p hi.1.2⟩,
        Nat.coprime_mul_iff_left.mpr ⟨hc,hi.2⟩⟩,dvd_mul_right p i⟩
    · exact fun _ _ _ _ h => Nat.mul_left_cancel hp.pos h
    · intro j hj
      simp only [t,mem_filter,mem_Icc] at hj
      obtain ⟨i,rfl⟩ := hj.2
      refine ⟨i,mem_filter.mpr ⟨mem_Icc.mpr ⟨?_,?_⟩,
        (Nat.coprime_mul_iff_left.mp hj.1.2).2⟩,rfl⟩
      · exact Nat.pos_of_mul_pos_left hj.1.1.1
      · exact le_of_mul_le_mul_left hj.1.1.2 hp.pos
    · intro i _
      dsimp [f]
      rw [Nat.cast_mul,Nat.cast_mul,mul_div_mul_left _ _ (Nat.cast_ne_zero.mpr hp.ne_zero)]
  have h := sum_filter_add_sum_filter_not t (fun i => p ∣ i) f
  rw [h₁,← h₂,add_comm] at h
  exact eq_sub_iff_add_eq.mpr h

lemma sieve (p r a m : ℕ) (hp : p.Prime) (hc : p.Coprime r) :
    total (p*a) (p*r) m = total (p*a) r m - total a r m := by
  unfold total
  simp_rw [remove p r a _ hp hc]
  rw [sum_sub_distrib]

lemma factorial_shift (a b : ℕ) :
    ∑ i ∈ Icc 1 a, log ((b:ℝ)+i) =
      log ((b+a).factorial:ℝ) - log (b.factorial:ℝ) := by
  induction a with
  | zero => simp
  | succ a ih =>
    have h : Icc 1 (a+1) = insert (a+1) (Icc 1 a) := by
      ext i
      simp only [mem_Icc,mem_insert]
      omega
    rw [h,sum_insert (by simp),ih,← Nat.add_assoc,Nat.factorial_succ,Nat.cast_mul,
      log_mul (by positivity) (by positivity)]
    push_cast
    ring_nf

lemma full (a m : ℕ) (ha : 0 < a) :
    total a 1 m = log ((a*m).factorial:ℝ) - (a:ℝ)*m*log a := by
  induction m with
  | zero => simp [total]
  | succ m ih =>
    have h : block a 1 m = log ((a*m+a).factorial:ℝ) - log ((a*m).factorial:ℝ) -
        (a:ℝ)*log a := by
      have h₁ : (Icc 1 a).filter (fun i => i.Coprime 1) = Icc 1 a := by simp
      rw [block,h₁,← factorial_shift]
      have h₂ : ∀ i ∈ Icc 1 a,
          log ((m:ℝ)+i/(a:ℝ)) = log (((a*m:ℕ):ℝ)+i) - log a := by
        intro i hi
        have hip : 0 < i := (mem_Icc.mp hi).1
        rw [Nat.cast_mul,← log_div (by positivity) (by positivity)]
        congr 1
        field_simp
      rw [sum_congr rfl h₂,sum_sub_distrib,sum_const,Nat.card_Icc,nsmul_eq_mul]
      simp
    unfold total at *
    rw [sum_range_succ,ih,h,Nat.mul_succ,Nat.cast_succ]
    ring

def remainder (n : ℕ) := log (stirlingSeq n)

lemma decrease (i j : ℕ) (hi : 0 < i) (he : i ≤ j) :
    0 ≤ remainder i - remainder j ∧
    remainder i - remainder j ≤ 1/(12*i) - 1/(12*j) := by
  constructor
  · apply sub_nonneg.mpr
    obtain ⟨k,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hi.ne'
    obtain ⟨l,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (hi.trans_le he).ne'
    exact log_stirlingSeq'_antitone (Nat.le_of_succ_le_succ he)
  · induction j, he using Nat.le_induction with
    | base => simp
    | succ j hej ih =>
      have hj : 0 < j := hi.trans_le hej
      have h : remainder j - remainder (j+1) ≤ 1/(12*j*((j:ℝ)+1)) :=
        log_stirlingSeq_sdiff_le j
      have e : 1/(12*j*((j:ℝ)+1)) = 1/(12*j) - 1/(12*((j:ℝ)+1)) := by
        field_simp
        ring
      rw [e] at h
      rw [Nat.cast_succ]
      linarith

lemma main (a m : ℕ) (ha : 0 < a) (hm : 0 < m) :
    total a 1 m = (a:ℝ)*m*(log m-1) + log 2/2 + log a/2 + log m/2 + remainder (a*m) := by
  rw [full a m ha,remainder,log_stirlingSeq_formula,Nat.cast_mul,
    log_div (by positivity) (by positivity),log_exp,
    log_mul (show (2:ℝ) ≠ 0 by norm_num) (by positivity),
    log_mul (Nat.cast_ne_zero.mpr ha.ne') (Nat.cast_ne_zero.mpr hm.ne')]
  ring

def odds (b m : ℕ) := total (2*b) 2 m

def leading (b m : ℕ) := (b:ℝ)*m*(log m-1) + log 2/2

lemma dyadic (b m : ℕ) (hb : 0 < b) (hm : 0 < m) :
    leading b m - 1/(24*(m:ℝ)) ≤ odds b m ∧ odds b m ≤ leading b m := by
  have e : odds b m = leading b m + remainder (2*(b*m)) - remainder (b*m) := by
    have t := sieve 2 1 b m (by decide) (by decide)
    rw [mul_one,main _ _ (by positivity) hm,main b m hb hm] at t
    rw [odds,t,leading,mul_assoc,Nat.cast_mul,Nat.cast_ofNat,
      log_mul (by norm_num) (by positivity)]
    ring_nf
  have h := decrease (b*m) (2*(b*m)) (Nat.mul_pos hb hm) (by omega)
  have le : 1 / (12 * ((b*m:ℕ):ℝ)) - 1 / (12 * ((2*(b*m):ℕ):ℝ)) ≤ 1/(24*(m:ℝ)) := by
    have : (1:ℝ) ≤ b := Nat.one_le_cast.mpr hb
    push_cast
    field_simp
    linarith
  constructor <;> linarith [h.1,h.2]

end Kashihara.SieveLog
#print axioms Kashihara.SieveLog.dyadic
