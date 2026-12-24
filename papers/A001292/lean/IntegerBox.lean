import Mathlib.Data.Int.Basic
import Mathlib.Algebra.Order.Ring.Defs

/-!
# Integer certificates on five columns

There are three labelled points between two vertical sides.
The dynamic program uses the columns in the displayed order.
At coincident abscissas a later proof will use the highest point
for each upper bound, allowing this fixed order even for vertical
walks. The scale is 10⁶ × 10⁴ × 1000 × 16.
-/
namespace Kashihara.Short

def optimum {R : Type*} [Add R] [Mul R] [Sub R] [Max R]
    (a b c n y₀ y₁ y₂ y₃ y₄ : R) : R :=
  let p := a*(y₀+y₁)
  let q := max (b*(y₀+y₂)) (p+(b-a)*(y₁+y₂))
  let r := max (max (c*(y₀+y₃)) (p+(c-a)*(y₁+y₃))) (q+(c-b)*(y₂+y₃))
  max (max (n*(y₀+y₄)) (p+(n-a)*(y₁+y₄)))
      (max (q+(n-b)*(y₂+y₄)) (r+(n-c)*(y₃+y₄)))

def test {R : Type*} [Add R] [Mul R] [Sub R] [Max R] [Neg R] [Zero R] [NatCast R]
    (n i j k q h s : R) : R :=
  let a := n-i
  let b := n-j
  let c := n-k
  let z := n*q
  let x := z*s*(10000:ℕ)
  let t := z*(160000:ℕ)
  let u := x+i*(160000000000000:ℕ)-z*(160000000:ℕ)
  let v := x+j*(160000000000000:ℕ)-z*((10000:ℕ)-h)*(1600:ℕ)
  let w := x+k*(160000000000000:ℕ)-z*((10000:ℕ)-h-h)*(160:ℕ)
  optimum a b c n x u v w 0 + optimum a b c n 0 (-u) (-v) (-w) (t-x)

def point (n i j k q h s : ℕ) : Bool :=
  decide (test (n:ℤ) i j k q h s ≤ n * (39680000000000:ℤ))

def box (p q e h f s n i j k : ℕ) : Bool :=
  decide (0 < n ∧ n ≤ 180 ∧ i ≤ n ∧ j ≤ i ∧ k ≤ j) &&
  point n i j k p e f && point n i j k p e s &&
  point n i j k p h f && point n i j k p h s &&
  point n i j k q e f && point n i j k q e s &&
  point n i j k q h f && point n i j k q h s

inductive Tree where
  | leaf (n i j k : ℕ)
  | width (m : ℕ) (left right : Tree)
  | slope (m : ℕ) (left right : Tree)
  | cut (m : ℕ) (left right : Tree)

def check (p q e h f s : ℕ) : Tree → Bool
  | .leaf n i j k => box p q e h f s n i j k
  | .width m l r => check p m e h f s l && check m q e h f s r
  | .slope m l r => check p q e m f s l && check p q m h f s r
  | .cut m l r => check p q e h f m l && check p q e h m s r

end Kashihara.Short
