import Word

/-!
# Reading the decimal part at an arbitrary run

The two positive sides of the run congruence are bounded separately.
Their residues modulo 3 differ for every choice of suffix, including
the empty suffix.
-/
namespace Kashihara.Word
open Real Places
variable {u n w R q ℓ : ℕ}

lemma telescope_nat (hw : 0 < w) (u n : ℕ) :
    let c := (10:ℕ)^w - 1
    Runs.chunk w u n * c^2 + ((u+n)*c+1) = 10^(w*n) * (u*c+1) := by
  dsimp only
  have h := Runs.telescope hw u n
  unfold Runs.endpoint at h
  have he : (10:ℚ)^w-1 ≠ 0 :=
    (sub_pos.mpr (one_lt_pow₀ (by norm_num) hw.ne')).ne'
  have eq : (Runs.chunk w u n:ℚ) * (10^w-1)^2 + (((u:ℚ)+n)*(10^w-1)+1) =
      10^(w*n) * ((u:ℚ)*(10^w-1)+1) := by
    dsimp only at h
    push_cast at h
    field_simp at h
    linarith
  apply Nat.cast_injective (R:=ℚ)
  rw [Nat.cast_add,Nat.cast_mul,Nat.cast_pow,Nat.cast_sub (Nat.one_le_pow _ _ (by decide))]
  push_cast
  rw [Nat.cast_sub (Nat.one_le_pow w 10 (by decide))]
  push_cast
  exact eq

lemma distinct (w q u n S : ℕ) :
    let c := (10:ℕ)^w - 1
    10^q*((u+n)*c+1) ≠ S*c^2 := by
  dsimp only
  intro h
  have e := congrArg (fun z : ℕ => (z:ZMod 3)) h
  rw [Nat.cast_mul,Nat.cast_add,Nat.cast_mul,Nat.cast_sub (Nat.one_le_pow _ _ (by decide))] at e
  push_cast at e
  simp only [Nat.cast_sub (Nat.one_le_pow w 10 (by decide)),Nat.cast_pow,
    Nat.cast_ofNat,Nat.cast_one,show (10:ZMod 3) = 1 by decide] at e
  simp at e

lemma two_sides (ht : u+n ≤ 10^w) (q : ℕ) {S : ℕ} (hs : S < 10^q) :
    let c := (10:ℕ)^w - 1
    10^q*((u+n)*c+1) < 10^(q+2*w+1) ∧ S*c^2 < 10^(q+2*w+1) := by
  dsimp only
  have h : 10^w-1 ≤ (10:ℕ)^w := Nat.sub_le _ _
  have e : (10:ℕ)^(q+2*w+1) = 10^q*(10^w*10^w*10) := by
    rw [show q+2*w+1=q+(w+w+1) by omega,pow_add,pow_add,pow_add,pow_one]
  have hx := Nat.mul_le_mul ht h
  have hy := Nat.mul_le_mul h h
  have hp : 0 < (10:ℕ)^w * 10^w := by positivity
  rw [e]
  constructor
  · exact Nat.mul_lt_mul_of_pos_left (by omega) (by positivity)
  · rw [sq]
    exact (Nat.mul_le_mul hs.le hy).trans_lt (Nat.mul_lt_mul_of_pos_left (by omega) (by positivity))

/-- If the prime power divides both the word and the decimal modulus,
at least one side of the congruence bounds it from above. -/
lemma modulus (h : Occurs R u n q) (hw : 0 < w)
    (hl : 10^(w-1) ≤ u) (ht : u+n ≤ 10^w)
    {M : ℕ} (hM : M ∣ R) (hD : M ∣ 10^(q+w*n)) :
    M < 10^(q+2*w+1) := by
  obtain ⟨S,A,hS,h⟩ := h
  obtain ⟨hb,hsize⟩ := fixed_width hw hl ht
  rw [hb,hsize] at h
  let c := (10:ℕ)^w-1
  have he : R*c^2 + 10^q*((u+n)*c+1) =
      10^(q+w*n)*(A*c^2+(u*c+1)) + S*c^2 := by
    rw [h,pow_add]
    have hx : Runs.chunk w u n*c^2 + ((u+n)*c+1) = 10^(w*n)*(u*c+1) :=
      telescope_nat hw u n
    calc
      _ = 10^q*(10^(w*n)*(A*c^2) + (Runs.chunk w u n*c^2+((u+n)*c+1))) + S*c^2 := by ring
      _ = _ := by rw [hx];ring
  by_contra! hz
  have h₁ := (two_sides ht q hS).1.trans_le hz
  have h₂ := (two_sides ht q hS).2.trans_le hz
  have e := congrArg (fun z : ℕ => z % M) he
  rw [Nat.add_mod,Nat.add_mod _ (S*c^2),Nat.mod_eq_zero_of_dvd (dvd_mul_of_dvd_left hM _),
    Nat.mod_eq_zero_of_dvd (dvd_mul_of_dvd_left hD _),zero_add,zero_add,Nat.mod_mod,
    Nat.mod_mod,Nat.mod_eq_of_lt h₁,Nat.mod_eq_of_lt h₂] at e
  exact distinct w q u n S e

theorem valuation (h : Occurs R u n q) (hw : 0 < w)
    (hl : 10^(w-1) ≤ u) (ht : u+n ≤ 10^w)
    (hR : R ≠ 0) (hp : ℓ.Prime) (hd : ℓ ∣ 10)
    (hgap : 10^(q+2*w+1) ≤ ℓ^(q+w*n)) :
    nu R ℓ ≤ ((q:ℝ)+2*w+1)*log 10 := by
  let j := R.factorization ℓ
  let b := q+w*n
  have hv : ℓ^(min j b) ∣ R := (hp.pow_dvd_iff_le_factorization hR).mpr (min_le_left _ _)
  have hd' : ℓ^(min j b) ∣ 10^b :=
    (Nat.pow_dvd_pow _ (min_le_right j b)).trans (pow_dvd_pow_of_dvd hd _)
  have hm := modulus h hw hl ht hv hd'
  have he : j ≤ b := by
    by_contra! hx
    rw [min_eq_right hx.le] at hm
    exact not_lt.mpr hgap hm
  rw [min_eq_left he] at hm
  have hpos : 0 < (ℓ:ℝ) := Nat.cast_pos.mpr hp.pos
  have hx := log_le_log (by positivity : 0 < (ℓ:ℝ)^j)
    (by exact_mod_cast hm.le : (ℓ:ℝ)^j ≤ 10^(q+2*w+1))
  rw [log_pow,log_pow] at hx
  push_cast at hx
  exact hx

lemma gap_four (hp : ℓ.Prime) {b n : ℕ} (h : 4*b ≤ n) : 10^b ≤ ℓ^n :=
  calc
    _ ≤ ((2:ℕ)^4)^b := Nat.pow_le_pow_left (by decide) _
    _ = 2^(4*b) := (pow_mul _ _ _).symm
    _ ≤ ℓ^(4*b) := Nat.pow_le_pow_left hp.two_le _
    _ ≤ ℓ^n := Nat.pow_le_pow_right hp.pos h

lemma gap_five {b n : ℕ} (h : 3*b ≤ 2*n) : 10^b ≤ 5^n := by
  have he : ((10:ℕ)^b)^2 ≤ (5^n)^2 := by
    rw [← pow_mul,← pow_mul,Nat.mul_comm b 2,pow_mul,Nat.mul_comm n 2]
    exact (Nat.pow_le_pow_left (by decide : (10:ℕ)^2 ≤ 5^3) b).trans
      (by rw [← pow_mul];exact Nat.pow_le_pow_right (by decide) h)
  exact le_of_pow_le_pow_left₀ (by decide : 2 ≠ 0) (by positivity) he

end Kashihara.Word
#print axioms Kashihara.Word.valuation
