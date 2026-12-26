import Mathlib.Data.Nat.Digits.Lemmas
import Mathlib.Data.List.Dedup
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Counting the first fourteen digit lengths of OEIS A045953

Qichao Wang and Daoyu Dong. The search starts from a definition allowing
every positive insertion width. The proof bounds the prefix, lifts all
possible residues one digit at a time and removes duplicates across cuts.
-/

namespace Insertion

/-- A nonempty block of width r is inserted before the last t digits.
The quotients match the initial digits and the remainders match the final ones. -/
def Inserted (k x : ℕ) : Prop :=
  10^(k-1) ≤ x ∧ x < 10^k ∧ ∃ t r : ℕ, 0 < t ∧ t < k ∧ 0 < r ∧
    x^2 / (10^t*10^r) = x / 10^t ∧ x^2 % 10^t = x % 10^t

def roots : ℕ → List ℕ
  | 0 => [0]
  | t+1 => (roots t).flatMap fun v =>
      ((List.range 10).map fun i => v+10^t*i).filter fun w =>
        decide (w^2 % 10^(t+1) = w)

lemma roots_cover (t x : ℕ) (he : x^2 % 10^t = x % 10^t) :
    x % 10^t ∈ roots t := by
  induction t with
  | zero => simp [roots, Nat.mod_one]
  | succ t ih =>
    have hd := Nat.pow_dvd_pow 10 (Nat.le_succ t)
    have h := congrArg (fun v => v % 10^t) he
    simp only [Nat.mod_mod_of_dvd _ hd] at h
    rw [roots, List.mem_flatMap]
    refine ⟨_, ih h, List.mem_filter.mpr ⟨?_, decide_eq_true ?_⟩⟩
    · exact List.mem_map.mpr ⟨_, List.mem_range.mpr (Nat.mod_lt (x / 10^t)
        (by decide : 0 < 10)), Nat.mod_pow_succ.symm⟩
    · exact (Nat.pow_mod x 2 _).symm.trans he

lemma prefix_bounds {x T S p : ℕ} (hp : 0 < p)
    (hx : p*T ≤ x) (hx' : x < (p+1)*T) (low : p*(T*S) ≤ x^2)
    (high : x^2 < (p+1)*(T*S)) :
    T < 2*S ∧ p*T < S+T ∧ S < p*T+3*T := by
  let U := p*T
  have hu : T ≤ U := Nat.le_mul_of_pos_left T hp
  have lo : U*S < (U+T)^2 := by
    rw [← mul_assoc] at low
    rw [Nat.add_mul, one_mul] at hx'
    exact lt_of_le_of_lt low (Nat.pow_lt_pow_left hx' (by decide))
  have hi : U^2 < (U+T)*S := by
    rw [← mul_assoc, Nat.add_mul, one_mul] at high
    exact lt_of_le_of_lt (Nat.pow_le_pow_left hx 2) high
  change T < 2*S ∧ U < S+T ∧ S < U+3*T
  refine ⟨?_, ?_, ?_⟩
  · by_contra! h
    nlinarith only [hi, Nat.mul_le_mul_right S (show U+T ≤ 2*U by omega),
      Nat.mul_le_mul_left U (show 2*S ≤ U by omega)]
  · by_contra! h
    nlinarith only [hi, Nat.mul_le_mul_left (U+T) h, Nat.zero_le (T^2)]
  · by_contra! h
    nlinarith only [lo, Nat.mul_le_mul_left U h, Nat.mul_le_mul_right T hu]

def bases (S T : ℕ) := [S,S-T,S-2*T]

lemma locate {x k t r : ℕ} (hk : 2 ≤ k) (hx : 10^(k-1) ≤ x) (hx' : x < 10^k)
    (ht : t < k) (eq : x^2 / (10^t * 10^r) = x / 10^t) :
    r ∈ [k-1,k] ∧ x / 10^t * 10^t ∈ bases (10^r) (10^t) := by
  let T := 10^t
  let S := 10^r
  let p := x / T
  have tpos : 0 < T := by unfold T; positivity
  have spos : 0 < S := by unfold S; positivity
  have hp : 0 < p := (Nat.le_div_iff_mul_le tpos).mpr (by
    change 1*T ≤ x; rw [one_mul]; exact le_trans (Nat.pow_le_pow_right (by decide) (by omega : t ≤ k-1)) hx)
  have hpx : p*T ≤ x := Nat.div_mul_le_self _ _
  have hxp : x < (p+1)*T := (Nat.div_lt_iff_lt_mul tpos).mp (Nat.lt_succ_self _)
  have he : x^2 / (T*S) = p := eq
  obtain ⟨ts,h1,h2⟩ := prefix_bounds hp hpx hxp
    ((Nat.le_div_iff_mul_le (Nat.mul_pos tpos spos)).mp he.ge)
    ((Nat.div_lt_iff_lt_mul (Nat.mul_pos tpos spos)).mp (by omega))
  have tr : t ≤ r := by
    by_contra! h
    have q := Nat.pow_le_pow_right (by decide : 0 < 10) (show r+1 ≤ t by omega)
    rw [pow_succ] at q
    change S*10 ≤ T at q
    omega
  have hts : T ≤ S := Nat.pow_le_pow_right (by decide) tr
  have ps : p*T ≤ S := by
    obtain ⟨l,hl⟩ : T ∣ S := Nat.pow_dvd_pow _ tr
    rw [hl,mul_comm T,← Nat.succ_mul] at h1
    rw [hl,mul_comm T]
    exact Nat.mul_le_mul_right _ (Nat.le_of_lt_succ ((Nat.mul_lt_mul_right tpos).mp h1))
  constructor
  · have lower : k-1 ≤ r := by
      by_contra! h
      have b := (Nat.pow_le_pow_right (by decide : 0 < 10)
        (show r+1 ≤ k-1 by omega)).trans hx
      rw [pow_succ] at b
      change S*10 ≤ x at b
      rw [Nat.succ_mul] at hxp
      omega
    have upper : r ≤ k := by
      by_contra! h
      have b := Nat.pow_le_pow_right (by decide : 0 < 10) (show k+1 ≤ r by omega)
      rw [pow_succ] at b
      change 10^k*10 ≤ S at b
      have : T ≤ p*T := Nat.le_mul_of_pos_left _ hp
      omega
    simp; omega
  · obtain ⟨l,hl⟩ : T ∣ S := Nat.pow_dvd_pow _ tr
    rw [mul_comm T] at hl
    have lo : p ≤ l := Nat.le_of_mul_le_mul_right (by omega : p*T ≤ l*T) tpos
    rw [hl, ← Nat.add_mul] at h2
    have hi := (Nat.mul_lt_mul_right tpos).mp h2
    change p*T ∈ bases S T
    simp only [bases, List.mem_cons, List.not_mem_nil, or_false]
    rcases show l=p ∨ l=p+1 ∨ l=p+2 by omega with e|e|e <;>
      rw [e] at hl <;> try rw [Nat.add_mul] at hl
    all_goals omega

def atCut (k t r : ℕ) : List ℕ :=
  let T := 10^t
  let S := 10^r
  ((bases S T).flatMap fun p => (roots t).map fun v => p+v).filter fun x =>
    decide (10^(k-1) ≤ x ∧ x < 10^k ∧ x^2 / (T*S) = x / T ∧ x^2 % T = x % T)

def values (k : ℕ) : List ℕ :=
  ((List.range (k-1)).flatMap fun i => [k-1,k].flatMap fun r => atCut k (i+1) r).dedup

theorem values_iff {k x : ℕ} (hk : 2 ≤ k) : x ∈ values k ↔ Inserted k x := by
  rw [values, List.mem_dedup, List.mem_flatMap]
  constructor
  · rintro ⟨i,hi,h⟩
    obtain ⟨r,hr,hx⟩ := List.mem_flatMap.mp h
    simp only [List.mem_range] at hi
    simp at hr
    simp only [atCut, List.mem_filter, decide_eq_true_eq] at hx
    exact ⟨hx.2.1,hx.2.2.1,i+1,r,by omega,by omega,by omega,hx.2.2.2⟩
  · rintro ⟨lo,hi,t,r,ht,ht',_,eq,rem⟩
    obtain ⟨hr,base⟩ := locate hk lo hi ht' eq
    refine ⟨t-1,List.mem_range.mpr (by omega),List.mem_flatMap.mpr ⟨r,hr,?_⟩⟩
    rw [show t-1+1 = t by omega]
    simp only [atCut, List.mem_filter, decide_eq_true_eq]
    exact ⟨List.mem_flatMap.mpr ⟨_,base,List.mem_map.mpr ⟨_,roots_cover t x rem,
      by rw [mul_comm, Nat.div_add_mod]⟩⟩,lo,hi,eq,rem⟩

theorem distinct (k : ℕ) : (values k).Nodup := List.nodup_dedup _

set_option maxRecDepth 5000
set_option maxHeartbeats 4000000

theorem fourteen : (values 14).length = 27 := by decide +kernel

/-- The one-digit convention counts exactly 0 and 1. -/
def count (k : ℕ) : ℕ := if k = 1 then 2 else (values k).length

theorem initial_counts : (List.range 14).map (fun i => count (i+1)) =
    [2,4,6,8,10,12,14,16,18,20,22,24,26,27] := by decide +kernel

theorem counterexample :
    ∃ l : List ℕ, l.Nodup ∧ l.length = 27 ∧ ∀ x, x ∈ l ↔ Inserted 14 x :=
  ⟨values 14, distinct _, fourteen, fun _ => values_iff (by decide)⟩

#print axioms values_iff
#print axioms distinct
#print axioms initial_counts
#print axioms counterexample

end Insertion
