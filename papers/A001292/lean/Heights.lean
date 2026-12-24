import Readings

/-!
# The covering height, the weights, and stability

Put x = (1-r)/r. Then x * U^840 = x+2 and (x+1)^2=1-α. This
parameter lets us sum one product formula for the covering
height. For the flags we keep the individual contact bounds and the
product formula for U-τ.
-/
noncomputable section
namespace Kashihara.Spectral
open Real Finset Tests Profile

namespace Cover
variable {K : Type*} [Field K] (f : AbsoluteValue K ℝ)
def plus (a : K) := log (max 1 (f a))

lemma parametrization {u r a : K} (hr : r^2*(1-a)=1) (hu : u^840*(1-r)=1+r)
    (ha : a ≠ 0) :
    let x := (1-r)/r
    x ≠ 0 ∧ x*u^840 = x+2 ∧ (x+1)^2 = 1-a := by
  have hr' : r ≠ 0 := by intro t; rw [t] at hr; simp at hr
  have h₁ : 1-r ≠ 0 := by
    intro h
    rw [← sub_eq_zero.mp h] at hr
    simp at hr
    exact ha hr
  intro x
  dsimp [x]
  refine ⟨div_ne_zero h₁ hr',?_,?_⟩
  · field_simp
    linear_combination hu
  · field_simp
    linear_combination -hr

set_option maxHeartbeats 600000 in
theorem height {u x a : K} {A : ℝ} (hA : 1 ≤ A)
    (tri : ∀ t z, f (t+z) ≤ A * max (f t) (f z))
    (hx : x ≠ 0) (h₁ : x*u^840 = x+2) (h₂ : (x+1)^2 = 1-a) :
    1680 * plus f u + 2*log (f x) ≤ plus f a + 3*log A := by
  have hA' : 0 < A := by linarith
  have p : 0 < f x := f.pos hx
  have e₁ : f x ≤ A*max 1 (f (x+1)) := by
    have t := tri (x+1) (-1)
    rw [add_neg_cancel_right,f.map_neg,map_one,max_comm] at t
    exact t
  have e₂ : f (x+2) ≤ A*max 1 (f (x+1)) := by
    have t := tri (x+1) 1
    rw [add_assoc,one_add_one_eq_two,map_one,max_comm] at t
    exact t
  have t : (max 1 (f (x+1)))^2 ≤ A*max 1 (f a) := by
    have hh : 1 ≤ A * max 1 (f a) := one_le_mul_of_one_le_of_one_le hA (le_max_left _ _)
    have ht := tri 1 (-a)
    rw [← sub_eq_add_neg,map_one,f.map_neg,← h₂,map_pow] at ht
    rcases max_choice 1 (f (x+1)) with h|h
    · rwa [h,one_pow]
    · rwa [h]
  have v : max (f x) (f (x+2)) = f x * (max 1 (f u))^840 := by
    rw [← h₁,map_mul,map_pow]
    rcases le_total 1 (f u) with hu|hu
    · rw [max_eq_right hu,max_eq_right (by
        simpa using mul_le_mul_of_nonneg_left (one_le_pow₀ hu (n:=840)) p.le)]
    · rw [max_eq_left hu,one_pow,mul_one,max_eq_left (by
        simpa using mul_le_mul_of_nonneg_left (pow_le_one₀ (f.nonneg _) hu (n:=840)) p.le)]
  have e : (f x*(max 1 (f u))^840)^2 ≤ A^3 * max 1 (f a) := by
    rw [← v]
    apply (pow_le_pow_left₀ (p.le.trans (le_max_left _ _)) (max_le e₁ e₂) 2).trans
    rw [mul_pow]
    exact (mul_le_mul_of_nonneg_left t (sq_nonneg _)).trans_eq (by ring)
  have pu : 0 < max 1 (f u) := by positivity
  have pa : 0 < max 1 (f a) := by positivity
  have he := log_le_log (by positivity) e
  rw [log_pow,log_mul p.ne' (by positivity),log_pow,log_mul (by positivity) pa.ne',
    log_pow] at he
  norm_num only [Nat.cast_ofNat] at he
  unfold plus
  linarith

end Cover

variable {w : Weights} {b : Rows w}

/-- Identities and local norm bounds used below to bound mean heights,
total weight and the mass of each line. -/
structure Heights (b : Rows w) where
  pole : ℕ → ℝ
  rho : ℕ → ℝ
  inf : ℝ
  pf : inf + w.avg rho = 0
  arch : 1680*b.Uinf + 2*inf ≤ 3*log 2
  finite : ∀ v ∈ w.V, 1680 * b.Uv v + 2*rho v ≤ pole v
  weight : ∀ v ∈ w.V, pole v/2 - b.z.nu 840 v ≤ b.weight v
  big : 8*840+50 ≤ w.avg pole

namespace Heights
variable (h : Heights b)
def height := w.avg h.pole

theorem cover : b.hU ≤ (h.height + 3*log 2)/(2*840) := by
  have t := w.mono (x:=fun v => 1680*b.Uv v+2*h.rho v) h.finite
  rw [w.add,w.scale,w.scale] at t
  rw [Rows.hU,height]
  linarith [h.pf,h.arch]

theorem weights : h.height/2 - log 840 ≤ b.W := by
  have t : w.avg (fun v => 1/2*h.pole v-b.z.nu 840 v) ≤ w.avg b.weight := by
    exact w.mono (fun v hv => by linarith [h.weight v hv])
  rw [w.sub,w.scale,b.z.base] at t
  rw [height,Rows.W]
  linarith

end Heights

def flags (w : Weights) (b : Rows w) (label : ℕ → ℕ) (i : ℕ) :=
  w.avg (fun v => if label v = i then b.weight v else 0)

structure Flags (b : Rows w) where
  label : ℕ → ℕ
  D : ℕ → ℕ → ℝ
  inf : ℕ → ℝ
  pf : ∀ i, inf i + w.avg (D i) = 0
  bound : ∀ i, inf i ≤ b.Uinf + log 2
  near : ∀ i, ∀ v ∈ w.V, (if label v = i then b.weight v else 0) ≤ b.Uv v - D i v

theorem Flags.line (a : Flags b) (i : ℕ) : flags w b a.label i ≤ b.hU + log 2 := by
  have t := w.mono (x:=fun v => if a.label v = i then b.weight v else 0)
    (y:=fun v => b.Uv v - a.D i v) (a.near i)
  rw [w.sub] at t
  rw [flags,Rows.hU]
  linarith [a.pf i,a.bound i]

theorem total_mass : R 1/units.card ≤ 840 := by
  have t := sum_le_sum (s:=units) fun k hk =>
    ((chosen k).order_mass (H_pos hk).le 1).2
  rw [← mul_sum,pow_one] at t
  rw [R,SieveLog.count,Nat.cast_ofNat]
  linarith [H_sum]

theorem stable (h : Heights b) (a : Flags b) (i : ℕ) :
    flags w b a.label i + R 1/units.card < b.W/2 := by
  have u : b.hU ≤ (h.height + 3*log 2)/840 := by
    have he : 8*840+50 ≤ h.height := h.big
    linarith [h.cover,log_nonneg (by norm_num : (1:ℝ) ≤ 2)]
  have t := stability (n:=840) (by norm_num) h.big u h.weights
  linarith [a.line i,total_mass]

end Kashihara.Spectral
#print axioms Kashihara.Spectral.Cover.height
#print axioms Kashihara.Spectral.Heights.cover
#print axioms Kashihara.Spectral.stable
