import Polygon
import Newton
import Mathlib.Data.Finset.Max

noncomputable section
namespace Kashihara.Polygon
open Kashihara.Newton Finset

/-!
# From supporting lines to the path certificate

Given any real sequence satisfying all the affine upper bounds from
the point cloud, find a walk with at least its trapezoidal integral.
The proof picks the steepest rightward line from each contact point.
It works for coincident columns and arbitrary gap lengths.
-/

variable {ι : Type*}

def coord (j : ι → ℕ) : ι → ℝ := fun i => j i

def Below (j : ι → ℕ) (y : ι → ℝ) (n : ℕ) (f : ℕ → ℝ) : Prop :=
  ∀ k, k ≤ n → ∀ u : ℝ, ∃ i, f k ≤ y i + (coord j i - k)*u

def rise (j : ι → ℕ) (y : ι → ℝ) (i a : ι) : ℝ :=
  (y a - y i)/(coord j a - coord j i)

def Left (j : ι → ℕ) (y : ι → ℝ) (i : ι) : Prop :=
  ∀ a, j i < j a → ∀ z, j z ≤ j i →
    y z ≤ y i + (coord j z - coord j i)*rise j y i a

variable {j : ι → ℕ} {y : ι → ℝ} {i a s t : ι} {n : ℕ} {f : ℕ → ℝ}

lemma rise_eq (y : ι → ℝ) (ha : j i < j a) :
    (coord j a - coord j i)*rise j y i a = y a - y i := by
  exact mul_div_cancel₀ _ (sub_ne_zero.mpr (ne_of_gt (Nat.cast_lt.mpr ha)))

lemma rise_le {u : ℝ} (ha : j i < j a)
    (h : y a ≤ y i + (coord j a - coord j i)*u) :
    rise j y i a ≤ u := by
  exact (div_le_iff₀ (sub_pos.mpr (Nat.cast_lt.mpr ha))).mpr (by linarith)

lemma line_sum {x u : ℝ} {l r : ℕ} (hlr : l ≤ r) (hrn : r ≤ n)
    (h : ∀ k, k ≤ n → f k ≤ x+((k:ℝ)-l)*u) :
    quad f r - quad f l ≤ ((r:ℝ)-l)*(2*x+((r:ℝ)-l)*u) := by
  induction r,hlr using Nat.le_induction with
  | base => simp
  | succ r _ ih =>
    have hrn' : r ≤ n := le_trans (Nat.le_succ _) hrn
    have g := h (r+1) hrn
    rw [show quad f (r+1) = quad f r + (f r + f (r+1)) from sum_range_succ _ r]
    rw [Nat.cast_succ] at g ⊢
    linarith [ih hrn', h r hrn']

variable [Fintype ι]

lemma advance (hh : Left j y i) (ht : j i < j t) :
    ∃ a, j i < j a ∧ Left j y a ∧
      ∀ z, y z ≤ y i + (coord j z - coord j i)*rise j y i a := by
  classical
  let S := univ.filter (fun a => j i < j a)
  have hS : S.Nonempty := ⟨t, mem_filter.mpr ⟨mem_univ _,ht⟩⟩
  obtain ⟨a,ha,hmax⟩ := S.exists_max_image (rise j y i) hS
  have ha' := (mem_filter.mp ha).2
  have hline (z : ι) : y z ≤ y i + (coord j z - coord j i)*rise j y i a := by
    rcases lt_or_ge (j i) (j z) with hz|hz
    · have h := mul_le_mul_of_nonneg_left
        (hmax z (mem_filter.mpr ⟨mem_univ _,hz⟩))
        (sub_nonneg.mpr (Nat.cast_le.mpr hz.le) : 0 ≤ coord j z - coord j i)
      rw [rise_eq y hz] at h
      linarith
    · exact hh a ha' z hz
  refine ⟨a,ha',?_,hline⟩
  intro b hb z hz
  have hb' : rise j y a b ≤ rise j y i a := by
    apply rise_le hb
    linarith [hline b, rise_eq y ha']
  have d := mul_le_mul_of_nonpos_left hb'
    (sub_nonpos.mpr (Nat.cast_le.mpr hz) : coord j z - coord j a ≤ 0)
  linarith [hline z, rise_eq y ha']

theorem walk_aux (h : Below j y n f) (ht : j t = n)
    (hj : ∀ a, j a ≤ n) (fuel : ℕ)
    (hfuel : n ≤ j i + fuel) (hi : Left j y i)
    {p} (hp : Walk (coord j) s i p) :
    ∃ w, Walk (coord j) s t w ∧
      score (coord j) y p + (quad f n - quad f (j i)) ≤ score (coord j) y w := by
  induction fuel generalizing i p with
  | zero =>
    have h' : j i = n := le_antisymm (hj i) (by simpa using hfuel)
    refine ⟨_, Walk.step (j:=t) hp (by simp [coord,ht,h']), ?_⟩
    simp [score,edge,coord,ht,h']
  | succ c ih =>
    rcases lt_or_eq_of_le (hj i) with hlt|he
    · obtain ⟨a,ha,hleft,line⟩ := advance hi (show j i < j t by omega)
      obtain ⟨w,hw,hw'⟩ := ih (i:=a) (by omega) hleft
        (Walk.step (j:=a) hp (Nat.cast_le.mpr ha.le))
      have upper (k) (hk : k ≤ n) :
          f k ≤ y i + ((k:ℝ)-j i)*rise j y i a := by
        obtain ⟨z,hz⟩ := h k hk (-rise j y i a)
        change f k ≤ y i + ((k:ℝ)-coord j i)*rise j y i a
        linarith [line z]
      have e := line_sum ha.le (hj a) upper
      have he : quad f (j a) - quad f (j i) ≤ edge (coord j) y i a := by
        change quad f (j a) - quad f (j i) ≤ (coord j a-coord j i)*
          (2*y i+(coord j a-coord j i)*rise j y i a) at e
        rw [rise_eq y ha] at e
        unfold edge
        linarith
      rw [score] at hw'
      exact ⟨w,hw,by linarith⟩
    · refine ⟨_, Walk.step (j:=t) hp (by simp [coord,ht,he]), ?_⟩
      simp [score,edge,coord,ht,he]

theorem support_path (h : Below j y n f) (hs : j s = 0) (ht : j t = n)
    (hj : ∀ a, j a ≤ n) :
    ∃ w, Walk (coord j) s t w ∧ quad f n ≤ score (coord j) y w := by
  classical
  let S := univ.filter (fun a => j a = 0)
  obtain ⟨i,hi,hmax⟩ := S.exists_max_image y
    ⟨s,mem_filter.mpr ⟨mem_univ _,hs⟩⟩
  have hi' := (mem_filter.mp hi).2
  have hleft : Left j y i := by
    intro a _ z hz
    have he : j z = 0 := by omega
    simpa [coord,he,hi'] using hmax z (mem_filter.mpr ⟨mem_univ _,he⟩)
  obtain ⟨w,hw,hw'⟩ := walk_aux h ht hj n (Nat.le_add_left _ _) hleft
    (Walk.step (i:=s) (j:=i) Walk.start (by simp [coord,hs,hi']))
  refine ⟨w,hw,?_⟩
  simpa [score,quad,edge,coord,hs,hi'] using hw'

omit [Fintype ι] in
lemma score_affine {x y : ι → ℝ} (a b c : ℝ) {w} (hw : Walk x s t w) :
    score x (fun i => a*y i + b*x i + c) w =
      a*score x y w + b*(x t^2-x s^2) + 2*c*(x t-x s) := by
  induction hw with
  | start => simp [score]
  | step _ _ ih =>
    rw [score,score,ih]
    unfold edge
    ring

theorem quad_path (a b c : ℝ)
    (h : Below j (fun i => a*y i + b*coord j i + c) n f)
    (hs : j s = 0) (ht : j t = n) (hj : ∀ i, j i ≤ n) :
    ∃ w, Walk (coord j) s t w ∧ quad f n ≤
       a*score (coord j) y w + b*(n:ℝ)^2 + 2*c*n := by
  obtain ⟨w,hw,hw'⟩ := support_path h hs ht hj
  rw [score_affine a b c hw] at hw'
  exact ⟨w,hw,by simpa [coord,hs,ht] using hw'⟩

/-- The original ordinate is (j + y) times the number of digits per
degree. Upon scaling by log 10 this is (j + y)*Y. The two finite
polygons use multipliers -Y₂ and -Y₅ with Y₂ + Y₅ = Y. -/
def readings (j : ι → ℕ) (y : ι → ℝ) (a c : ℝ) (i : ι) :=
  (coord j i + y i)*a + c

theorem from_readings {a c : ℝ} (h : Below j (readings j y a c) n f)
    (hs : j s = 0) (ht : j t = n) (hj : ∀ i, j i ≤ n) :
    ∃ w, Walk (coord j) s t w ∧ quad f n ≤
       a*score (coord j) y w + a*(n:ℝ)^2 + 2*c*n := by
  have e : readings j y a c = fun i => a*y i + a*coord j i + c := by
    funext i
    unfold readings
    ring
  rw [e] at h
  exact quad_path a a c h hs ht hj

set_option maxHeartbeats 600000 in
/-- A discrete version of the area estimate. The analytic inputs at
infinity, 2 and 5 are the individual supporting-line inequalities
for every real log radius. -/
theorem path_area {A Y Y₂ Y₅ K C c a b d : ℝ} {x u v : ℕ → ℝ}
    (hn : 0 < (n:ℝ)) (hs : j s = 0) (ht : j t = n) (hj : ∀ i, j i ≤ n)
    (ok : Valid (coord j) y s t (n*A))
    (hx : Monotone x) (hu : Monotone u) (hv : Monotone v)
    (h₂ : 0 ≤ Y₂) (h₅ : 0 ≤ Y₅) (hY : Y = Y₂+Y₅)
    (arch : Below j (readings j y Y K) n (profile x a n))
    (two : Below j (readings j y (-Y₂) 0) n (profile u b n))
    (five : Below j (readings j y (-Y₅) 0) n (profile v d n))
    (off : C = profile x a n 0 + profile x a n n +
               profile u b n 0 + profile u b n n +
               profile v d n 0 + profile v d n n - 2*c) :
    C + (pairs x n + pairs u n + pairs v n) / n ≤ A*Y + 2*K - 2*c := by
  obtain ⟨p,hp,hp'⟩ := from_readings arch hs ht hj
  obtain ⟨p₂,hp₂,hp₂'⟩ := from_readings two hs ht hj
  obtain ⟨p₅,hp₅,hp₅'⟩ := from_readings five hs ht hj
  rw [← quadrature _ _ _ hx] at hp'
  rw [← quadrature _ _ _ hu] at hp₂'
  rw [← quadrature _ _ _ hv] at hp₅'
  subst Y
  rw [off, ← le_sub_iff_add_le', div_le_iff₀ hn]
  linarith [mul_le_mul_of_nonneg_left (ok hp hp₂) h₂,
    mul_le_mul_of_nonneg_left (ok hp hp₅) h₅]

end Kashihara.Polygon
#print axioms Kashihara.Polygon.support_path
#print axioms Kashihara.Polygon.path_area
