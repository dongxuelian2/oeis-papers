import Word

/-!
# Cancellation at consecutive integers

A direct link from unpadded concatenation to the sparse runs. Begin
with one item per integer, then cancel the internal boundaries of
equal widths. This is valid for an arbitrary function of the length
to the right of a boundary. In applications it includes 10^t and
the monomial with exponent n_t.
-/
namespace Kashihara.Word
open Finset Runs
variable {m k u v n d : ℕ}

def solo (z : ℕ) : Run := ⟨width z,by simp [width],z,1⟩

def items : ℕ → ℕ → List Run
  | _,0 => []
  | u,n+1 => solo u :: items (u+1) n

def runs (m k : ℕ) := items (k+1) (m-k) ++ items 1 k

def weighted (f : ℕ → ℚ) : List Run → ℚ
  | [] => 0
  | r :: rs => endpoint r.width r.start * f (digits (r::rs)) -
    endpoint r.width (r.start+r.count) * f (digits rs) + weighted f rs

lemma encode_eq (f : ℕ → ℚ) (rs : List Run) :
    encode f rs = weighted (fun i => 10^i*f i) rs := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    rw [encode,weighted,ih]
    ring

lemma digits_append (rs ts : List Run) : digits (rs++ts) = digits rs + digits ts := by
  induction rs with
  | nil => simp [digits]
  | cons r rs ih =>
    rw [List.cons_append,digits,digits,ih];ring

lemma word_append (rs ts : List Run) :
    word (rs++ts) = 10^(digits ts)*word rs + word ts := by
  induction rs with
  | nil => simp [word]
  | cons r rs ih =>
    rw [List.cons_append,word,word,ih,digits_append,pow_add];ring

lemma weighted_append (f : ℕ → ℚ) (rs ts : List Run) :
    weighted f (rs++ts) = weighted (fun i => f (i+digits ts)) rs + weighted f ts := by
  induction rs with
  | nil => simp [weighted]
  | cons r rs ih =>
    rw [List.cons_append,weighted,weighted,ih,← List.cons_append,digits_append,digits_append]
    ring

lemma size_cons (u n : ℕ) :
    countDigits u (n+1) = width u + countDigits (u+1) n := by
  rw [Nat.add_comm n 1,join_size]
  simp [countDigits]

lemma items_digits (u n : ℕ) : digits (items u n) = countDigits u n := by
  induction n generalizing u with
  | zero => rfl
  | succ n ih =>
    rw [items,digits,ih,size_cons]
    simp [solo,Nat.add_comm]

lemma items_word (u n : ℕ) : word (items u n) = block u n := by
  induction n generalizing u with
  | zero => rfl
  | succ n ih =>
    rw [items,word,ih,items_digits,Nat.add_comm n 1,join]
    simp [solo,chunk,block]

theorem actual (hk : k < m) : word (runs m k) = rotation m k ∧
    digits (runs m k) = countDigits 1 m := by
  have h := join_size 1 k (m-k)
  rw [Nat.add_sub_of_le hk.le,Nat.add_comm 1 k] at h
  simp only [runs,word_append,digits_append,items_digits,items_word,rotation]
  exact ⟨trivial,by omega⟩

def start (z : ℕ) := endpoint (width z) z
def stop (z : ℕ) := endpoint (width z) (z+1)
def jump (z : ℕ) := start z - stop (z-1)

lemma interval (f : ℕ → ℚ) (hu : u < v) :
    weighted f (items u (v-u)) =
      start u * f (countDigits u (v-u)) - stop (v-1) * f 0 +
      ∑ z ∈ Ioo u v, jump z * f (countDigits z (v-z)) := by
  obtain ⟨n,he⟩ : ∃ n, v-u = n+1 := ⟨v-u-1,by omega⟩
  induction n generalizing u with
  | zero =>
    have eu : u = v-1 := by omega
    subst u
    have e : Ioo (v-1) v = ∅ := by ext z; simp;omega
    rw [show v-(v-1)=1 by omega,e,sum_empty,items,items,weighted,weighted,digits,digits]
    simp [start,stop,solo,countDigits,digits]
  | succ n ih =>
    have ih := ih (u:=u+1) (by omega) (by omega)
    have hv : Ioo u v = insert (u+1) (Ioo (u+1) v) := by ext z;simp;omega
    have he : v-u=v-(u+1)+1 := by omega
    rw [he,items,weighted,ih,items_digits,← items,items_digits,hv,sum_insert (by simp)]
    simp only [solo,jump,start,stop,Nat.add_sub_cancel]
    ring

def changeAt {d : ℕ} (i : Fin d) := (10:ℕ)^(d-1-i.val)

lemma changeAt_injective (d : ℕ) : Function.Injective (@changeAt d) := by
  intro i j he
  have h₁ := (Nat.pow_le_pow_iff_right (by decide : 1 < 10)).mp he.le
  have h₂ := (Nat.pow_le_pow_iff_right (by decide : 1 < 10)).mp he.ge
  apply Fin.ext
  omega

lemma is_change {z : ℕ} (hz : 1 < z) (hd : z < 10^d) (h : jump z ≠ 0) :
    ∃ i : Fin d, changeAt i = z := by
  let a := Nat.log 10 z
  have ha : a < d := (Nat.log_lt_iff_lt_pow (by decide : 1 < 10) (by omega : z ≠ 0)).mpr hd
  have hlo : 10^a ≤ z := Nat.pow_log_le_self _ (by omega)
  have he : 10^a = z := by
    by_contra hn
    have hh := decimal_width (show 10^a ≤ z-1 by omega)
      (show z-1 < 10^(a+1) from (Nat.sub_le _ _).trans_lt (Nat.lt_pow_succ_log_self
        (by decide : 1 < 10) z))
    apply h
    rw [jump,start,stop,hh,Nat.sub_add_cancel (by omega : 1 ≤ z)]
    exact sub_self _
  refine ⟨⟨d-1-a,by omega⟩,?_⟩
  simp only [changeAt,show d-1-(d-1-a)=a by omega,he]

lemma changes (hu : 1 ≤ u) (hd : v ≤ 10^d) (f : ℕ → ℚ) :
    (∑ z ∈ Ioo u v, jump z * f z) =
      ∑ i : Fin d, if changeAt i ∈ Ioo u v then jump (changeAt i)*f (changeAt i) else 0 := by
  rw [← sum_filter]
  symm
  refine sum_of_injOn (t:=Ioo u v) (g:=fun z => jump z*f z) changeAt
    (changeAt_injective d).injOn (fun _ hi => (mem_filter.mp hi).2) ?_ (fun _ _ => rfl)
  intro z hz hn
  by_cases he : jump z = 0
  · rw [he,zero_mul]
  obtain ⟨i,rfl⟩ := is_change (hu.trans_lt (mem_Ioo.mp hz).1) ((mem_Ioo.mp hz).2.trans_le hd) he
  exact False.elim (hn ⟨i,mem_filter.mpr ⟨mem_univ _,hz⟩,rfl⟩)

end Kashihara.Word
#print axioms Kashihara.Word.actual
#print axioms Kashihara.Word.changes
#print axioms Kashihara.Word.interval
