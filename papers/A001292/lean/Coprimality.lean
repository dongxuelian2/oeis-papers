import Divisibility
import Denominator

/-!
# Coprimality from two consecutive diagonal Padé pairs

The determinant of the pairs of orders l+1 and l is a nonzero rational
constant times (X - 1)^(2l+1). To see the multiplicity, descend the
polynomial contact through X ↦ X^n.
-/
noncomputable section
namespace Kashihara.Marks
open Finset Polynomial

def P (x : ℚ) (l : ℕ) : ℚ[X] :=
  ∑ i ∈ range (l+1), C (markCoeff x l i) * X^i
def Q (x : ℚ) (l : ℕ) : ℚ[X] :=
  ∑ i ∈ range (l+1), C (markCoeff x l i) * X^(l-i)

lemma at_one {f : ℚ[X]} (h : eval 1 f ≠ 0) : IsCoprime (X-1) f := by
  obtain ⟨g,hg⟩ := X_sub_C_dvd_sub_C_eval (p:=f) (a:=1)
  rw [C_1] at hg
  have ht : C ((eval 1 f)⁻¹) * C (eval 1 f) = 1 := by
    rw [← map_mul, inv_mul_cancel₀ h, C_1]
  refine ⟨-C ((eval 1 f)⁻¹) * g, C ((eval 1 f)⁻¹), ?_⟩
  calc
    _ = C ((eval 1 f)⁻¹) * (f - (X-1)*g) := by ring
    _ = 1 := by rw [← hg, sub_sub_cancel, ht]

theorem descend {n : ℕ} (hn : 0 < n) (j : ℕ) (f : ℚ[X])
    (h : (X-1)^j ∣ f.comp (X^n)) : (X-1)^j ∣ f := by
  induction j generalizing f with
  | zero => simp
  | succ j ih =>
    have hd : (X-C (1:ℚ)) ∣ f.comp (X^n) := by
      rw [C_1]; exact (dvd_pow_self _ (by omega : j+1 ≠ 0)).trans h
    have he := dvd_iff_isRoot.mp hd
    simp [IsRoot, eval_comp] at he
    obtain ⟨g,hg⟩ := dvd_iff_isRoot.mpr (show IsRoot f 1 from he)
    rw [C_1] at hg
    rw [hg, mul_comp, sub_comp, X_comp, one_comp, ← mul_geom_sum X n, mul_assoc,
        pow_succ'] at h
    have hne : (X-1 : ℚ[X]) ≠ 0 := by simpa using X_sub_C_ne_zero (1:ℚ)
    have hh := (mul_dvd_mul_iff_left hne).mp h
    have hc : IsCoprime (X-1 : ℚ[X]) (∑ i ∈ range n, X^i) := by
      apply at_one
      simp [eval_finsetSum, hn.ne']
    have hf := ih g (hc.pow_left.dvd_of_dvd_mul_left hh)
    rw [hg, pow_succ']
    exact mul_dvd_mul_left _ hf

lemma contact {n k : ℕ} (hn : 0 < n) (l : ℕ) :
    (X-1)^(2*l+1) ∣
    X^k * (P (k/n) l).comp (X^n) - (Q (k/n) l).comp (X^n) := by
  have h := pade_divisibility n k l hn
  simp only [numerator, denominator, P, Q, Polynomial.sum_comp, mul_comp, C_comp,
    X_pow_comp, mul_sum, pow_add, pow_mul] at h ⊢
  simpa only [mul_left_comm, mul_comm, mul_assoc] using h

def det (x : ℚ) (l : ℕ) := P x (l+1) * Q x l - Q x (l+1) * P x l

theorem det_contact {n k : ℕ} (hn : 0 < n) (l : ℕ) :
    (X-1)^(2*l+1) ∣ det (k/n) l := by
  apply descend hn
  have hc : IsCoprime (X-1 : ℚ[X]) X := at_one (by simp)
  apply (hc.pow (m:=2*l+1) (n:=k)).dvd_of_dvd_mul_left
  have h₀ := contact (k:=k) hn l
  have h₁ := (pow_dvd_pow (X-1 : ℚ[X]) (by omega : 2*l+1 ≤ 2*(l+1)+1)).trans
    (contact (k:=k) hn (l+1))
  have h := dvd_sub
    (dvd_mul_of_dvd_right h₁ ((Q (k/n) l).comp (X^n)))
    (dvd_mul_of_dvd_right h₀ ((Q (k/n) (l+1)).comp (X^n)))
  unfold det
  rw [sub_comp, mul_comp, mul_comp]
  exact h.trans (by apply dvd_of_eq; ring)

lemma advance (x : ℚ) (l : ℕ) :
    (l+1 : ℚ) * binom (l+1+x) (l+1) = (l+1+x) * binom (l+x) l := by
  rw [show (l+1+x : ℚ) = l+x+1 by ring]
  have h := binom_next (l+x) l
  unfold binom at h ⊢
  rw [Ring.choose_succ_succ]
  linarith

lemma binom_pos (x : ℚ) (n : ℕ) (h : (n:ℚ) < x+1) : 0 < binom x n := by
  induction n with
  | zero => simp [binom]
  | succ n ih =>
    push_cast at h
    have h' := mul_pos (ih (by linarith)) (show 0 < x-n by linarith)
    rw [← binom_next] at h'
    exact pos_of_mul_pos_right h' (by positivity)

theorem coeff_pos {x : ℚ} (hx : 0 < x) (hx' : x < 1) (l i : ℕ) (hi : i ≤ l) :
    0 < markCoeff x l i := by
  unfold markCoeff
  apply mul_pos
  · apply binom_pos
    exact lt_of_le_of_lt (Nat.cast_le.mpr hi) (by linarith)
  · apply binom_pos
    rw [Nat.cast_sub hi]
    have hi' : (0:ℚ) ≤ i := by positivity
    linarith

lemma p_zero (x : ℚ) (l : ℕ) : eval 0 (P x l) = binom (l+x) l := by
  rw [P, eval_finsetSum, sum_eq_single_of_mem 0 (mem_range.mpr (by omega))]
  · simp [markCoeff,binom]
  · intro i _ hi
    simp [zero_pow hi]

lemma q_zero (x : ℚ) (l : ℕ) : eval 0 (Q x l) = binom (l-x) l := by
  rw [Q, eval_finsetSum, sum_eq_single_of_mem l (mem_range.mpr (by omega))]
  · simp [markCoeff,binom]
  · intro i hi hi'
    rw [mem_range] at hi
    simp [zero_pow (by omega : l-i ≠ 0)]

theorem det_pos {x : ℚ} (hx : 0 < x) (hx' : x < 1) (l : ℕ) :
    0 < eval 0 (det x l) := by
  have h : 0 < 2*x*binom (l+x) l*binom (l-x) l :=
    mul_pos (mul_pos (by positivity) (binom_pos _ _ (by linarith)))
      (binom_pos _ _ (by linarith))
  have eq : (l+1 : ℚ) * eval 0 (det x l) =
      2*x*binom (l+x) l*binom (l-x) l := by
    simp only [det,eval_sub,eval_mul,p_zero,q_zero,Nat.cast_add,Nat.cast_one]
    have hr := advance (-x) l
    simp only [← sub_eq_add_neg] at hr
    rw [mul_sub, ← mul_assoc, ← mul_assoc, advance, hr]
    ring
  rw [← eq] at h
  exact pos_of_mul_pos_right h (by positivity)

lemma p_degree (x : ℚ) (l : ℕ) : (P x l).natDegree ≤ l := by
  unfold P
  refine natDegree_sum_le_of_forall_le _ _ fun i hi => (natDegree_C_mul_le _ _).trans ?_
  rw [natDegree_X_pow]
  simpa using hi

lemma q_degree (x : ℚ) (l : ℕ) : (Q x l).natDegree ≤ l := by
  unfold Q
  refine natDegree_sum_le_of_forall_le _ _ fun i _ => (natDegree_C_mul_le _ _).trans ?_
  rw [natDegree_X_pow]
  omega

lemma det_degree (x : ℚ) (l : ℕ) : (det x l).natDegree ≤ 2*l+1 := by
  unfold det
  apply (natDegree_sub_le _ _).trans
  rw [show 2*l+1 = l+1+l by omega]
  exact max_le (natDegree_mul_le.trans (Nat.add_le_add (p_degree _ _) (q_degree _ _)))
    (natDegree_mul_le.trans (Nat.add_le_add (q_degree _ _) (p_degree _ _)))

theorem determinant {n k : ℕ} (hk : 0 < k) (hkn : k < n) (l : ℕ) :
    ∃ a : ℚ, a ≠ 0 ∧ det (k/n) l = (X-1)^(2*l+1) * C a := by
  have hn : 0 < n := hk.trans hkn
  have hx : (0:ℚ) < k/n := by positivity
  have hx' : (k:ℚ)/n < 1 := (div_lt_one (by positivity)).mpr (by exact_mod_cast hkn)
  obtain ⟨g,hg⟩ := det_contact (k:=k) hn l
  have hne : g ≠ 0 := by
    have h := det_pos hx hx' l
    intro h0
    simp [hg,h0] at h
  have hdeg := det_degree (k/n) l
  have hx1 : (X-1 : ℚ[X]) ≠ 0 := by simpa using X_sub_C_ne_zero (1:ℚ)
  rw [hg, natDegree_mul (pow_ne_zero _ hx1) hne, natDegree_pow,
     show (X-1 : ℚ[X]).natDegree = 1 by simpa using natDegree_X_sub_C (1:ℚ),
     mul_one] at hdeg
  have hc := eq_C_of_natDegree_eq_zero (show g.natDegree = 0 by omega)
  refine ⟨g.coeff 0, ?_, hg.trans (by rw [← hc])⟩
  intro hz
  apply hne
  simpa [hz] using hc

theorem pade_coprime {n k : ℕ} (hk : 0 < k) (hkn : k < n) (l : ℕ) :
    IsCoprime (P (k/n) l) (Q (k/n) l) := by
  cases l with
  | zero =>
    have h : P (k/n) 0 = 1 := by simp [P, markCoeff, binom]
    exact ⟨1,0,by simp [h]⟩
  | succ l =>
    let x : ℚ := k/n
    obtain ⟨a,ha,hd⟩ := determinant hk hkn l
    have hw : eval 1 (P x (l+1)) ≠ 0 := by
      simp only [P,eval_finsetSum,eval_mul,eval_C,eval_X_pow,one_pow,mul_one,
        mark_sum,ne_eq,Nat.cast_eq_zero]
      exact (Nat.choose_pos (by omega)).ne'
    have h : IsCoprime (P x (l+1)) ((X-1)^(2*l+1)) := (at_one hw).symm.pow_right
    obtain ⟨u,v,hv⟩ := h
    have hd' : C a⁻¹ * det x l = (X-1)^(2*l+1) := by
      change det x l = _ at hd
      rw [hd,mul_left_comm,← map_mul,inv_mul_cancel₀ ha,C_1,mul_one]
    rw [← hd',det] at hv
    refine ⟨u + v*C a⁻¹*Q x l, -(v*C a⁻¹*P x l), ?_⟩
    change _ * P x (l+1) + _ * Q x (l+1) = _
    exact (by ring : _ = u*P x (l+1) + v * (C a⁻¹ *
      (P x (l+1)*Q x l - Q x (l+1)*P x l))).trans hv

end Kashihara.Marks
#print axioms Kashihara.Marks.coeff_pos
#print axioms Kashihara.Marks.pade_coprime
