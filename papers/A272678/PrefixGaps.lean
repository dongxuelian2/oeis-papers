import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.List.Range
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# A272678. Minimality of the first missing prefixes

Qichao Wang and Daoyu Dong. Width D means multiplication by D before
appending digits. The only widths needed to exclude all shorter
extensions of length n are 10^(n-1) and 10^(n-2).
-/

namespace PrefixGaps

def Hit (m D : ℕ) : Prop := ∃ z : ℕ, m*D ≤ z^2 ∧ z^2 < (m+1)*D

def Shortest (m n : ℕ) : Prop := Hit m (10^n) ∧ ∀ j, j < n → ¬ Hit m (10^j)

def First (n m : ℕ) : Prop := Shortest m n ∧ ∀ a, Shortest a n → m ≤ a

def gap (T k : ℕ) := T + Nat.sqrt (k*(4*T)-1) + k

variable {m T k i j d : ℕ}

theorem missing (ht : 0 < T) :
    ¬ Hit m (4*T) ↔ ∃ k : ℕ, 0 < k ∧ m = gap T k := by
  constructor
  · intro miss
    have hm : 0 < m := Nat.pos_of_ne_zero (by
      rintro rfl
      exact miss ⟨0,by simp, by simp; omega⟩)
    let r := Nat.sqrt (m*(4*T))
    have hr : r^2 ≤ m*(4*T) := Nat.sqrt_le' _
    have hu : m*(4*T) < (r+1)^2 := Nat.lt_succ_sqrt' _
    have lo : r^2 < m*(4*T) := lt_of_not_ge fun e =>
      miss ⟨r,e,by nlinarith⟩
    have hi : (m+1)*(4*T) ≤ (r+1)^2 :=
      le_of_not_gt fun e => miss ⟨r+1, hu.le,e⟩
    have ll : 2*T ≤ r := by nlinarith only [lo,hi]
    obtain ⟨z,hz⟩ := Nat.exists_eq_add_of_le ll
    rw [hz] at lo hi
    have h : T+z < m := by
      exact Nat.lt_of_mul_lt_mul_right (a := 4*T) (by nlinarith only [lo, Nat.zero_le (z^2)])
    obtain ⟨k,hk⟩ := Nat.exists_eq_add_of_le h.le
    have kp : 0 < k := by omega
    rw [hk] at lo hi
    have low : z^2 < k*(4*T) := by nlinarith only [lo]
    have high : k*(4*T) ≤ (z+1)^2 := by nlinarith only [hi]
    have eq : z = Nat.sqrt (k*(4*T)-1) := Nat.eq_sqrt'.mpr ⟨by omega,by omega⟩
    exact ⟨k,kp, by rw [gap,←eq,hk]⟩
  · rintro ⟨k,hk,rfl⟩ ⟨x,hx,hx'⟩
    let z := Nat.sqrt (k*(4*T)-1)
    obtain ⟨lo,hi⟩ : z^2 ≤ k*(4*T)-1 ∧ k*(4*T)-1 < (z+1)^2 := Nat.eq_sqrt'.mp rfl
    have hpos : 0 < k*(4*T) := by positivity
    change (T+z+k)*(4*T) ≤ x^2 at hx
    change x^2 < (T+z+k+1)*(4*T) at hx'
    have h1 : (2*T+z)^2 < x^2 := by
      nlinarith only [hx,show z^2 < k*(4*T) by omega]
    have h2 : x^2 < (2*T+z+1)^2 := by
      nlinarith only [hx',show k*(4*T) ≤ (z+1)^2 by omega]
    rw [Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)] at h1 h2
    omega

lemma gap_le (h : i ≤ j) : gap T i ≤ gap T j := by
  have := Nat.sqrt_le_sqrt (Nat.sub_le_sub_right (Nat.mul_le_mul_right (4*T) h) 1)
  unfold gap
  omega

lemma gap_lt (h : i < j) : gap T i < gap T j := by
  have := Nat.sqrt_le_sqrt (Nat.sub_le_sub_right (Nat.mul_le_mul_right (4*T) h.le) 1)
  unfold gap
  omega

lemma gap_bound (ht : 0 < T) (hk : k ≤ T) : gap T k < 4*T := by
  have h : T*(4*T)-1 < (2*T)^2 := by
    have e : T*(4*T) = (2*T)^2 := by ring
    have : 0 < T*(4*T) := by positivity
    omega
  have := Nat.sqrt_lt'.mpr h
  apply lt_of_le_of_lt (gap_le hk)
  unfold gap
  omega

lemma lift (h : Hit m (10^i)) : Hit m (10^(i+2)) := by
  obtain ⟨z,lo,hi⟩ := h
  refine ⟨z*10,?_⟩
  rw [pow_add, mul_pow, ← mul_assoc, ← mul_assoc]
  exact ⟨Nat.mul_le_mul_right _ lo, Nat.mul_lt_mul_of_pos_right hi (by decide)⟩

lemma covering (h : Hit m (10^i)) (le : i ≤ j) :
    Hit m (10^j) ∨ Hit m (10^(j+1)) := by
  obtain ⟨r,hr⟩ := Nat.exists_eq_add_of_le le
  subst j
  clear le
  induction r with
  | zero => exact .inl h
  | succ r ih =>
    rcases ih with a|b
    · exact .inr (lift a)
    · exact .inl b

lemma shortest (ht : 0 < T) (he : 4*T = 10^(d+1)) (hm : m ≤ 4*T) :
    Shortest m (d+2) ↔ ¬ Hit m (4*T) ∧ ¬ Hit m (10^d) := by
  constructor
  · intro h
    rw [he]
    exact ⟨h.2 _ (by omega),h.2 _ (by omega)⟩
  · rintro ⟨h1,h2⟩
    rw [he] at h1
    constructor
    · rw [show d+2 = (d+1)+1 by omega,pow_succ,←he,show 4*T*10 = 4*(10*T) by ring]
      by_contra h
      obtain ⟨k,_,e⟩ := (missing (by positivity : 0 < 10*T)).mp h
      unfold gap at e
      omega
    · intro j hj h
      by_cases e : j = d+1
      · exact h1 (e ▸ h)
      · exact (covering h (show j ≤ d by omega)).elim h2 h1

/-- The width of the root interval at the other parity is too short
to cover the first T gaps. -/
lemma survivor (ht : 25 ≤ T) (he : 4*T = 10^(d+1)) :
    ∃ k, 0 < k ∧ k ≤ T ∧ ¬ Hit (gap T k) (10^d) := by
  by_contra! all
  rw [pow_succ] at he
  have rise : ∀ k, 0 < k → k ≤ T → ∀ z : ℕ,
      gap T k * 10^d ≤ z^2 → T+2*k ≤ 2*z+2 := by
    intro k
    induction k with
    | zero => omega
    | succ k ih =>
      intro kp kt z hz
      rcases Nat.eq_zero_or_pos k with h0|h0
      · subst k
        have h1 := Nat.mul_le_mul_right (10^d) (show T ≤ gap T 1 by unfold gap; omega)
        by_contra! bad
        have h2 := Nat.pow_le_pow_left (show 2*z ≤ T by omega) 2
        nlinarith only [h1,hz,h2,
          congrArg (fun a => a*T) he, show 0 < T^2 by positivity]
      · obtain ⟨w,lo,hi⟩ := all k h0 (by omega)
        have := ih h0 (by omega) w lo
        have gt : w^2 < z^2 := lt_of_lt_of_le hi ((Nat.mul_le_mul_right _
          (gap_lt (T := T) (Nat.lt_succ_self k))).trans hz)
        rw [Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)] at gt
        omega
  obtain ⟨z,lo,hi⟩ := all T (by omega) le_rfl
  have h1 := rise T (by omega) le_rfl z lo
  have h2 := lt_of_lt_of_le hi (Nat.mul_le_mul_right _ (show gap T T+1 ≤ 4*T from
    gap_bound (by omega) le_rfl))
  have h3 := Nat.pow_le_pow_left (show 14*T ≤ 10*z by omega) 2
  nlinarith only [h2,h3,congrArg (fun a => a*T) he, Nat.zero_le (T^2)]

theorem first_gap (ht : 0 < T) (he : 4*T = 10^(d+1)) (hk : 0 < k)
    (bound : gap T k ≤ 4*T) (miss : ¬ Hit (gap T k) (10^d))
    (earlier : ∀ j, 0 < j → j < k → Hit (gap T j) (10^d)) :
    First (d+2) (gap T k) := by
  refine ⟨(shortest ht he bound).mpr ⟨(missing ht).mpr ⟨k,hk,rfl⟩,miss⟩,?_⟩
  intro a ha
  by_contra! h
  obtain ⟨h1,h2⟩ := (shortest ht he (le_trans h.le bound)).mp ha
  obtain ⟨j,hj,rfl⟩ := (missing ht).mp h1
  exact h2 (earlier j hj (lt_of_not_ge (fun e => h.not_ge (gap_le e))))

theorem formula (ht : 25 ≤ T) (he : 4*T = 10^(d+1)) :
    ∃ k, 0 < k ∧ k ≤ T ∧ ¬ Hit (gap T k) (10^d) ∧
    (∀ j, 0 < j → j < k → Hit (gap T j) (10^d)) ∧ First (d+2) (gap T k) := by
  classical
  have ex := survivor ht he
  obtain ⟨hk,hu,hm⟩ := Nat.find_spec ex
  have hp : ∀ j, 0 < j → j < Nat.find ex → Hit (gap T j) (10^d) := by
    intro j hj hlt
    by_contra bad
    exact hlt.not_ge (Nat.find_min' ex ⟨hj,by omega,bad⟩)
  exact ⟨_,hk,hu,hm,hp,first_gap (by omega) he hk (gap_bound (by omega) hu).le hm hp⟩

-- The verifier checks the defining inequalities for every proposed root.
-- The iteration count affects speed and success, never soundness.
def trial (a : ℕ) : ℕ → ℕ → ℕ
  | 0, z => if z^2 > a then z-1 else z
  | r+1, z => trial a r ((z+a/z)/2)

def test (T D seed m j : ℕ) : ℕ → Bool
  | 0 => false
  | r+1 =>
    let u := j*(4*T)
    let z := trial (u-1) 18 seed
    let g := T+z+j
    let b := trial ((g+1)*D-1) 18 (4*T)
    decide (z^2 < u ∧ u ≤ (z+1)^2) &&
      if g = m then decide (b^2 < g*D ∧ (g+1)*D ≤ (b+1)^2)
      else decide (g*D ≤ b^2 ∧ b^2 < (g+1)*D) && test T D seed m (j+1) r

def checked (n m : ℕ) : Bool :=
  let d := n-2
  let T := 25*10^(n-3)
  decide (3 ≤ n ∧ 4*T = 10^(d+1) ∧ m ≤ 4*T) && test T (10^d) (10^(n/2+1)) m 1 6

open Lean Elab Term in
elab "readGapTable" : term => do
  let text : String := include_str "b272678.txt"
  let rows ← text.trimAscii.toString.splitOn "\n" |>.mapM fun line => do
    let [ns,ms] := line.splitOn " " | throwError "invalid table row"
    let some n := ns.toNat? | throwError "invalid table index"
    let some m := ms.toNat? | throwError "invalid table value"
    pure (n,m)
  return toExpr rows

set_option maxRecDepth 10000
set_option maxHeartbeats 8000000
set_option exponentiation.threshold 4000

def table : List (ℕ × ℕ) := readGapTable

theorem indices : table.map Prod.fst = List.range 1001 := by decide +kernel

theorem verify_table : (table.drop 3).all (fun row => checked row.1 row.2) = true :=
  by decide +kernel

lemma between {b D : ℕ} (lo : b^2 < m*D) (hi : (m+1)*D ≤ (b+1)^2) :
    ¬ Hit m D := by
  rintro ⟨z,a,c⟩
  have h1 := lo.trans_le a
  have h2 := c.trans_le hi
  rw [Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)] at h1 h2
  omega

lemma test_sound {D seed r : ℕ} (h : test T D seed m i r = true) :
    ∃ k, i ≤ k ∧ m = gap T k ∧ ¬ Hit m D ∧ ∀ j, i ≤ j → j < k → Hit (gap T j) D := by
  induction r generalizing i with
  | zero => simp [test] at h
  | succ r ih =>
    let z := trial (i*(4*T)-1) 18 seed
    let g := T+z+i
    let b := trial ((g+1)*D-1) 18 (4*T)
    change (decide (z^2 < i*(4*T) ∧ i*(4*T) ≤ (z+1)^2) &&
      if g = m then decide (b^2 < g*D ∧ (g+1)*D ≤ (b+1)^2)
      else decide (g*D ≤ b^2 ∧ b^2 < (g+1)*D) && test T D seed m (i+1) r) = true at h
    rw [Bool.and_eq_true,decide_eq_true_eq] at h
    obtain ⟨⟨lo,hi⟩,h⟩ := h
    have hz : z = Nat.sqrt (i*(4*T)-1) := Nat.eq_sqrt'.mpr ⟨by omega,by omega⟩
    have hg : g = gap T i := by unfold g gap; rw [hz]
    split at h
    · rename_i e
      rw [decide_eq_true_eq] at h
      exact ⟨i,le_rfl,e.symm.trans hg,e ▸ between h.1 h.2,by intros; omega⟩
    · rw [Bool.and_eq_true,decide_eq_true_eq] at h
      obtain ⟨k,ik,eq,miss,prev⟩ := ih h.2
      refine ⟨k,by omega,eq,miss,?_⟩
      intro j ij jk
      rcases ij.eq_or_lt with h0|h0
      · rw [← h0,←hg]
        exact ⟨b,h.1⟩
      · exact prev j h0 jk

lemma checked_sound {n : ℕ} (h : checked n m = true) : First n m := by
  simp only [checked, Bool.and_eq_true,decide_eq_true_eq] at h
  obtain ⟨⟨hn,he,hm⟩,h⟩ := h
  obtain ⟨k,hk,eq,miss,prev⟩ := test_sound h
  subst m
  have good := first_gap (by positivity) he hk hm miss prev
  rwa [show n-2+2=n by omega] at good

lemma initial : First 0 0 ∧ First 1 2 ∧ First 2 5 := by
  have h0 : Hit 0 (10^0) := ⟨0,by decide⟩
  have h1 : Hit 1 (10^0) := ⟨1,by decide⟩
  have h2 : Hit 2 (10^1) := ⟨5,by decide⟩
  have h3 : Hit 3 (10^1) := ⟨6,by decide⟩
  have h4 : Hit 4 (10^0) := ⟨2,by decide⟩
  refine ⟨⟨⟨h0,by intros; omega⟩,by intros; omega⟩,⟨⟨h2,?_⟩,?_⟩,
    ⟨⟨⟨23,by decide⟩,?_⟩,?_⟩⟩
  · intro j hj
    rw [show j = 0 by omega]
    exact between (b := 1) (by decide) (by decide)
  · intro a ha
    by_contra! bad
    have h := ha.2 0 (by decide)
    rcases show a=0 ∨ a=1 by omega with rfl|rfl
    · exact h h0
    · exact h h1
  · intro j hj
    rcases show j=0 ∨ j=1 by omega with rfl|rfl
    · exact between (b := 2) (by decide) (by decide)
    · exact between (b := 7) (by decide) (by decide)
  · intro a ha
    by_contra! bad
    have h := ha.2 0 (by decide)
    have h' := ha.2 1 (by decide)
    rcases show a=0 ∨ a=1 ∨ a=2 ∨ a=3 ∨ a=4 by omega with rfl|rfl|rfl|rfl|rfl
    · exact h h0
    · exact h h1
    · exact h' h2
    · exact h' h3
    · exact h h4

/-- Every value in the file is the first prefix at the specified length. -/
theorem all_minima : ∀ row ∈ table, First row.1 row.2 := by
  intro row hr
  have head : table.take 3 = [(0,0),(1,2),(2,5)] := by decide +kernel
  rw [← List.take_append_drop 3 table, List.mem_append,head] at hr
  rcases hr with headrow|body
  · simp only [List.mem_cons, List.not_mem_nil, or_false] at headrow
    rcases headrow with rfl|rfl|rfl
    · exact initial.1
    · exact initial.2.1
    · exact initial.2.2
  · exact checked_sound (List.all_eq_true.mp verify_table row body)

#print axioms missing
#print axioms formula
#print axioms indices
#print axioms all_minima

end PrefixGaps
