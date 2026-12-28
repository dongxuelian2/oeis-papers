import LeastSuffix

/-!
# Least extensions of a square (OEIS A359800)

Qichao Wang and Daoyu Dong. We use the decimal concatenation and
square predicates of the companion proof for A265432.
-/

namespace LeastExtension

open LeastSuffix

def digits (m : ℕ) := Nat.log 10 m + 1

def Works (n m : ℕ) := 0 < m ∧ Square (cat (n^2) m)

def Minimum (n m : ℕ) := 0 < n ∧ Works n m ∧ ∀ j, Works n j → m ≤ j

theorem decimal {m : ℕ} (hm : 0 < m) : digits m = (Nat.digits 10 m).length := by
  rw [Nat.length_digits 10 m (by decide) hm.ne']
  rfl

variable {n m j w e : ℕ}

lemma next_square (hn : 0 < n) :
    let T := scale (2*n)
    digits (2*n*T+1) = 2*digits (2*n) ∧ Works n (2*n*T+1) := by
  intro T
  have lo : T ≤ 10*(2*n) := by
    have h := Nat.pow_log_le_self 10 (show 2*n ≠ 0 by omega)
    dsimp [T, scale]
    rw [pow_succ]
    omega
  have hi : 2*n < T := scale_gt _
  have low : T^2 ≤ 10*(2*n*T+1) := by
    nlinarith only [Nat.mul_le_mul_right T lo]
  have high : 2*n*T+1 < T^2 := by
    nlinarith only [hi, hn, Nat.mul_le_mul_right T hi]
  have ws : 10^(2*digits (2*n)) = T^2 := by
    rw [mul_comm 2, pow_mul]; rfl
  have dl : digits (2*n*T+1) = 2*digits (2*n) := by
    rw [← ws] at low high
    have hu := Nat.log_lt_of_lt_pow (by omega) high
    have hl := Nat.le_log_of_pow_le (by decide : 1 < 10) low
    rw [mul_comm 10, Nat.log_mul_base (by decide) (by omega)] at hl
    unfold digits at *
    omega
  refine ⟨dl, by omega, n*T+1, ?_⟩
  have hs : scale (2*n*T+1) = T^2 := by
    change 10^digits _ = _
    rw [dl, ws]
  unfold cat
  rw [hs]
  ring

theorem exists_minimum (hn : 0 < n) : ∃ m, Minimum n m := by
  classical
  have h : ∃ m, Works n m := ⟨_, (next_square hn).2⟩
  exact ⟨Nat.find h, hn, Nat.find_spec h, fun _ hj => Nat.find_min' h hj⟩

lemma gap (h : Works n m) (he : digits m = 2*e) :
    2*n*10^e+1 ≤ m ∧ digits (2*n) ≤ e := by
  obtain ⟨hm,w,hw⟩ := h
  have hs : scale m = (10^e)^2 := by
    change 10^digits m = _
    rw [he, mul_comm 2, pow_mul]
  rw [cat, hs, ← mul_pow] at hw
  have ha : (n*10^e)^2 < w^2 := by omega
  have hb := (Nat.pow_lt_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp ha
  have g : 2*n*10^e+1 ≤ m := by
    nlinarith only [hw, Nat.pow_le_pow_left (show n*10^e+1 ≤ w by omega) 2]
  have ht := scale_gt m
  rw [hs] at ht
  have lt : 2*n < 10^e := by
    apply Nat.lt_of_mul_lt_mul_right (a := 10^e)
    rw [← sq]
    omega
  exact ⟨g, Nat.log_lt_of_lt_pow' (by
    intro hzero
    subst e
    simp at hs ht
    omega) lt⟩

/-- Every even-length minimum has the form asked about by Scheuerle. -/
theorem even_formula (h : Minimum n m) (he : Even (digits m)) :
    digits m = 2*digits (2*n) ∧ m = 2*n*10^digits (2*n)+1 := by
  obtain ⟨e, he⟩ := he
  rw [← two_mul] at he
  obtain ⟨lower,hd⟩ := gap h.2.1 he
  have best := next_square h.1
  have hu := h.2.2 _ best.2
  have hlog := Nat.log_monotone (b := 10) hu
  have hle : digits m ≤ digits (2*n*scale (2*n)+1) := Nat.succ_le_succ hlog
  rw [best.1] at hle
  have hwidth : e = digits (2*n) := by omega
  rw [hwidth] at lower
  exact ⟨by omega, le_antisymm hu lower⟩

theorem even_unique (h : Minimum n m) (h' : Minimum j m) (he : Even (digits m)) :
    n = j := by
  obtain ⟨a,b⟩ := even_formula h he
  obtain ⟨c,d⟩ := even_formula h' he
  rw [show digits (2*j) = digits (2*n) by omega] at d
  have hmul : 2*n*10^digits (2*n) = 2*j*10^digits (2*n) := by omega
  have := Nat.mul_right_cancel (show 0 < 10^digits (2*n) by positivity) hmul
  omega

/-- A unit for every odd power of ten. Squaring and raising to the
fifth power changes the coefficient D into 100D. -/
lemma pell (e : ℕ) : ∃ x y : ℕ, 1 < x ∧ 0 < y ∧ x^2 = 1+10^(2*e+1)*y^2 := by
  induction e with
  | zero => exact ⟨19,6,by decide,by decide,by decide⟩
  | succ e ih =>
    obtain ⟨x,y,hx,hy,h⟩ := ih
    let D := 10^(2*e+1)
    let A := 1+2*D*y^2
    let B := x*y
    let R := 8*10^(2*e)*B^2
    have hD : 4*D*B^2 = 5*R := by unfold R D; rw [pow_succ]; ring
    have hA : A^2 = 1+5*R := by
      rw [← hD]; unfold A B; rw [mul_pow, h]; unfold D; ring
    have dpos : 0 < D := by unfold D; positivity
    have apos : 1 < A := by unfold A; exact Nat.lt_add_of_pos_right (by positivity)
    have bpos : 0 < B := Nat.mul_pos (by omega) hy
    refine ⟨A*(400*R^2+60*R+1), B*(80*R^2+20*R+1), ?_, by positivity, ?_⟩
    · exact lt_of_lt_of_le apos (Nat.le_mul_of_pos_right _ (by positivity))
    rw [show 10^(2*(e+1)+1) = 100*D by
      rw [show 2*(e+1)+1 = 2+(2*e+1) by omega, pow_add]; rfl, mul_pow, hA,
      mul_pow B, ← mul_assoc (100*D) (B^2),
      show 100*D*B^2 = 125*R by linarith only [hD]]
    ring

lemma larger (h : Works n m) (ho : Odd (digits m)) :
    ∃ j, n < j ∧ Works j m := by
  obtain ⟨e,he⟩ := ho
  obtain ⟨x,y,hx,hy,hu⟩ := pell e
  rw [← he] at hu
  change x^2 = 1+scale m*y^2 at hu
  obtain ⟨hm,z,hz⟩ := h
  rw [cat, mul_comm (n^2)] at hz
  have zpos : 0 < z := by
    by_contra! h0
    rw [Nat.eq_zero_of_le_zero h0] at hz
    simp at hz
    omega
  refine ⟨x*n+y*z, ?_, hm, x*z+scale m*y*n, ?_⟩
  · exact lt_of_le_of_lt (Nat.le_mul_of_pos_left _ (by omega))
      (Nat.lt_add_of_pos_right (by positivity))
  rw [cat]
  have h1 := congrArg (fun t => x^2*t) hz
  have h2 := congrArg (fun t => scale m*y^2*t) hz
  have h3 := congrArg (fun t => t*m) hu
  linarith only [h1, h2, h3]

lemma large_minimum (h : Works n m) (ho : Odd (digits m))
    (hn : scale m ≤ n) (h100 : ¬ 100 ∣ m) : Minimum n m := by
  have hm := scale_gt m
  refine ⟨by omega, h, ?_⟩
  intro j hj
  by_contra! lt
  rcases Nat.even_or_odd (digits j) with he|he
  · obtain ⟨e, he⟩ := he
    rw [← two_mul] at he
    have h1 := (gap hj he).2
    have h2 : digits j ≤ digits m := Nat.succ_le_succ (Nat.log_monotone lt.le)
    have h3 : 10^e ≤ scale m := Nat.pow_le_pow_right (by decide) (by omega : e ≤ digits m)
    have h4 : 2*n < 10^e := Nat.lt_pow_of_log_lt (by decide) h1
    omega
  · obtain ⟨w,hw⟩ := h.2
    obtain ⟨z,hz⟩ := hj.2
    obtain ⟨g,hs,hz',hl⟩ := aligned lt hw hz
    have ew : digits m = g+digits j :=
      (Nat.pow_right_injective (by decide : (1:ℕ) < 10)) (by change 10^digits m = 10^(g+digits j); rw [pow_add]; exact hs)
    rw [Nat.odd_iff] at ho he
    have ge : Even g := Nat.even_iff.mpr (by omega)
    obtain ⟨r,hr⟩ := ge
    rw [← two_mul, mul_comm 2] at hr
    have ww : scale m ≤ w := by
      apply (Nat.pow_le_pow_iff_left (by decide : (2:ℕ) ≠ 0)).mp
      rw [hw, cat]
      exact le_trans (Nat.pow_le_pow_left hn 2)
        (le_trans (Nat.le_mul_of_pos_right _ (by omega : 0 < scale m)) (Nat.le_add_right _ _))
    have eq : w^2 + 10^g*j = (10^r*z)^2 + m := by
      rw [mul_pow, ← pow_mul, ← hr]
      exact hz'
    have hmj := integral_gap hl hm ww eq
    by_cases h0 : g = 0
    · rw [h0,pow_zero,one_mul] at hmj; omega
    · apply h100
      rw [← hmj]
      exact (Nat.pow_dvd_pow 10 (show 2 ≤ g by omega)).trans (dvd_mul_right _ _)

/-- Each odd-length minimum is again the minimum at arbitrarily large indices. -/
theorem odd_unbounded (h : Minimum n m) (ho : Odd (digits m)) (N : ℕ) :
    ∃ j, N < j ∧ Minimum j m := by
  have h100 : ¬ 100 ∣ m := by
    rintro ⟨u,hu⟩
    have hm := h.2.1.1
    have hp : 0 < u := by omega
    have hs := h.2.1.2
    rw [hu, remove_pair hp] at hs
    have := h.2.2 u ⟨hp, square_drop hs⟩
    omega
  have strong : ∀ K : ℕ, ∃ j, K ≤ j ∧ Works j m := by
    intro K
    induction K with
    | zero => exact ⟨n, Nat.zero_le _, h.2.1⟩
    | succ _ ih =>
      obtain ⟨l,hl,hw⟩ := ih
      obtain ⟨j,hj,hj'⟩ := larger hw ho
      exact ⟨j,by omega,hj'⟩
  obtain ⟨j,hj,hw⟩ := strong (N+1+scale m)
  exact ⟨j,by omega,large_minimum hw ho (by omega) h100⟩

#print axioms exists_minimum
#print axioms even_formula
#print axioms even_unique
#print axioms odd_unbounded

end LeastExtension
