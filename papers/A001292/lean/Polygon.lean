import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# Corner certificates for a planar hull

A path has weakly increasing abscissas. Its vertical edges contribute
zero. The dynamic program supplies two potentials at each corner,
including a bound on their final difference. Only the edge inequalities
for these potentials are used. Hull.lean proves the supporting-line
version of the area estimate directly. The C++ program is separate.
-/
noncomputable section
namespace Kashihara.Polygon
variable {ι : Type*}

def edge (x y : ι → ℝ) (i j : ι) : ℝ :=
  (x j - x i) * (y i + y j)

inductive Walk (x : ι → ℝ) (s : ι) : ι → List (ι × ι) → Prop where
  | start : Walk x s s []
  | step {i j : ι} {p : List (ι × ι)}
      (prev : Walk x s i p) (order : x i ≤ x j) : Walk x s j ((i,j) :: p)

def score (x y : ι → ℝ) : List (ι × ι) → ℝ
  | [] => 0
  | (i,j) :: p => edge x y i j + score x y p

def Valid (x y : ι → ℝ) (s t : ι) (bound : ℝ) : Prop :=
  ∀ {p q : List (ι × ι)}, Walk x s t p → Walk x s t q →
    score x y p - score x y q ≤ bound

variable {x y z f g : ι → ℝ} {s t : ι} {eps R : ℝ}

theorem upper_walk (e : ∀ i, y i ≤ z i + eps)
    (dp : ∀ i j, x i ≤ x j → f i + edge x z i j ≤ f j)
    {p} (hp : Walk x s t p) :
    score x y p ≤ f t - f s + 2 * eps * (x t - x s) := by
  induction hp with
  | start => simp [score]
  | @step i j p _ hij ih =>
    rw [score]
    have a := dp i j hij
    have b := mul_le_mul_of_nonneg_left (add_le_add (e i) (e j)) (sub_nonneg.mpr hij)
    unfold edge at a ⊢
    linarith

theorem lower_walk (e : ∀ i, z i ≤ y i + eps)
    (dp : ∀ i j, x i ≤ x j → g j ≤ g i + edge x z i j)
    {p} (hp : Walk x s t p) :
    g t - g s - 2 * eps * (x t - x s) ≤ score x y p := by
  induction hp with
  | start => simp [score]
  | @step i j p _ hij ih =>
    rw [score]
    have a := dp i j hij
    have b := mul_le_mul_of_nonneg_left (add_le_add (e i) (e j)) (sub_nonneg.mpr hij)
    unfold edge at a ⊢
    linarith

/-- An upper certificate on the path difference, allowing errors eps
in all ordinates. The potentials may be shifted independently. -/
def Cert (x y : ι → ℝ) (s t : ι) (eps R : ℝ) : Prop :=
  ∃ z f g : ι → ℝ, (∀ i, |y i - z i| ≤ eps) ∧
    (∀ i j, x i ≤ x j → f i + edge x z i j ≤ f j) ∧
    (∀ i j, x i ≤ x j → g j ≤ g i + edge x z i j) ∧
    (f t - f s) - (g t - g s) ≤ R

theorem from_cert (h : Cert x y s t eps R) :
    Valid x y s t (R + 4 * eps * (x t - x s)) := by
  obtain ⟨z,f,g,hz,hf,hg,hd⟩ := h
  have up (i) : y i ≤ z i + eps := by linarith [(abs_le.mp (hz i)).2]
  have lo (i) : z i ≤ y i + eps := by linarith [(abs_le.mp (hz i)).1]
  intro p q hp hq
  linarith [upper_walk up hf hp, lower_walk lo hg hq]

def mix (a : ℝ) (y z : ι → ℝ) : ι → ℝ := fun i => (1-a)*y i + a*z i

theorem score_mix (a : ℝ) (p : List (ι × ι)) :
    score x (mix a y z) p = (1-a) * score x y p + a * score x z p := by
  induction p with
  | nil => simp [score]
  | cons ij p ih =>
    obtain ⟨i,j⟩ := ij
    rw [score, score, score, ih]
    unfold edge mix
    ring

theorem blend {a : ℝ} (ha : 0 ≤ a) (ha' : a ≤ 1)
    (hy : Valid x y s t R) (hz : Valid x z s t R) :
    Valid x (mix a y z) s t R := by
  intro p q hp hq
  rw [score_mix, score_mix]
  linarith [mul_le_mul_of_nonneg_left (hy hp hq) (sub_nonneg.mpr ha'),
            mul_le_mul_of_nonneg_left (hz hp hq) ha]

/-- Two parameters independently interpolated. Use eps = 1/(10 S),
x t - x s = N, R = N (tolerance + 30) / S in the application. -/
theorem rectangle {a b : ℝ} {u v : ι → ℝ}
    (ha : 0 ≤ a) (ha' : a ≤ 1) (hb : 0 ≤ b) (hb' : b ≤ 1)
    (h₀₀ : Cert x y s t eps R) (h₁₀ : Cert x z s t eps R)
    (h₀₁ : Cert x u s t eps R) (h₁₁ : Cert x v s t eps R) :
    Valid x (mix b (mix a y z) (mix a u v)) s t (R + 4 * eps * (x t - x s)) :=
  blend hb hb' (blend ha ha' (from_cert h₀₀) (from_cert h₁₀))
    (blend ha ha' (from_cert h₀₁) (from_cert h₁₁))

end Kashihara.Polygon
#print axioms Kashihara.Polygon.rectangle
