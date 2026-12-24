# Lean proofs for A001292

The project uses Lean 4.33.1 and [Mathlib at the pinned revision](https://github.com/leanprover-community/mathlib4/tree/0df444a360eaa60ab8c11dca51a86af692955474). From this directory, run

```sh
lake exe cache get
lake build
lake env lean Kashihara.lean
```

[Kashihara.lean](Kashihara.lean) imports the modules and prints axiom dependencies for 185 declarations. `Short.corners` uses kernel computation alone, `Word.early_table` uses `propext`, and the other outputs list `propext`, `Classical.choice` and `Quot.sound`. The arguments of each declaration specify its mathematical hypotheses.

## Main implication

Start with [Reduction.lean](Reduction.lean) and Appendix D of the [paper](../main.pdf). The names below belong to the namespace `Kashihara`.

For $d\ge39$, $10^{d-1}\le m<10^d$ and $0\le k<m$, `Word.reduce_large` starts with the rotation defined by appending the individual integers. It gives a common degree $N$, a vector of $d+2$ integer coefficients and a primitive factorization. If the rotation equals $y^p$ for a prime $p$, the retained degree $g$ lies between $1$ and $N$, and the local and spectral data in `Word.Evidence` imply a contradiction.

`Word.exclusion` extends this implication to arbitrary integer exponents $e\ge2$, assuming `Word.Remaining`. That predicate asks for the following data under the power hypothesis.

1. **Roots and places.** In a Galois extension of the rationals give the local splittings, the absolute values of the endpoint coefficients and content, the root orders and the selected root set. Use normalized absolute values at the finite places and include the prime divisors of the rational quantities in the product formulas. See [Global](Global.lean) and [Selection](Selection.lean).
2. **Ramification.** Give the inertia partitions, local valuations, different and derivative estimates, the grouping at $1$, the bounds at $2,3,5,7$ and the identification of the mean loss. See [Losses](Losses.lean).
3. **Spectral inequality.** The hypothesis `Spectral.Test.external` in [Synthesis](Synthesis.lean) uses [the independent-orders theorem](https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Absolute-spectral-height-inequalities-on-the-projective-line-December-14-2026/build/main.tex#L16271-L16285) with the archimedean upper bound of Section 4. Supply the local height identities, the lower bound $h\ge8n+50$, row norms and contacts, and the pointwise matrix, uniformizer and integrability data of Appendix F. See [Heights](Heights.lean), [Readings](Readings.lean) and [Towers](Towers.lean).

The paper constructs these data using number fields and the spectral input. The [arithmetic programs](../verification/README.md) handle the finite searches, including the independent result through one million.

## Selected proofs

| Part of the paper | Entry points and conclusions |
| --- | --- |
| Sections 2 and 3 | [Word](Word.lean), [Changes](Changes.lean), [Convert](Convert.lean) and [Coefficients](Coefficients.lean) derive the sparse polynomial from the decimal recurrence. [TenPart](TenPart.lean) bounds the 2- and 5-adic valuations for all $d\ge5$. |
| Factorization | [IntegerProduct](IntegerProduct.lean) and [Factorization](Factorization.lean) separate the sign and content, apply Gauss's lemma and prove that the retained subproduct is separable, divides the polynomial and has degree $g$. [Factors](Factors.lean) proves $1\le g\le N$ under the prime-power hypothesis. |
| Product formula | [Invariant](Invariant.lean) proves rationality of the normalized squared Vandermonde by Galois invariance. [Ratio](Ratio.lean) derives the formula from integer factorization. [Selection](Selection.lean) proves `Places.Roots.product` and `Places.Roots.ultra` for the selected roots. |
| Height and area | [Vandermonde](Vandermonde.lean), [Energy](Energy.lean), [ThreePlaces](ThreePlaces.lean) and [Global](Global.lean) combine the determinant, energy transfer, supporting lines and Gauss norm estimates. |
| Section 5 | [Inertia](Inertia.lean) and [Orbits](Orbits.lean) bound the excess for one or several orbits. [Divisibility](Divisibility.lean), [Coprimality](Coprimality.lean) and [MarkDenominator](MarkDenominator.lean) check the polynomial contact, coprimality and denominator estimates. |
| Sections 7 through 9 | [Lattice](Lattice.lean), [Widths](Widths.lean) and [Cost](Cost.lean) give the Minkowski step and the numerical comparisons. [Polygon](Polygon.lean) propagates corner bounds to rectangles. [Screen](Screen.lean) and [Suffix](Suffix.lean) prove the prime reduction, subgroup test and long-suffix rule. |
| Appendix C | `Decimal.every_rotation` in [Range](Range.lean) constructs the degree certificate for every $d\ge39$. [Seams](Seams.lean) treats long cuts. [Tree](Tree.lean) and [Short](Short.lean) use 169 leaves with 1,352 corners checked by kernel reduction. |
| Appendix E | `Tests.parameter_bounds` in [Frequencies](Frequencies.lean) derives $S/X\ge0.2488$ and $V/X\le30\,000\,000$ for $n=840$, $J=9\,999\,999$ and $\eta=1/250$. [Slope](Slope.lean) replaces the slope sum by differences of logarithms of factorials. |
| Appendix F | [Jets](Jets.lean), [Coupled](Coupled.lean) and [Joint](Joint.lean) derive the layer bounds. [Linking](Linking.lean) and [Towers](Towers.lean) sum the contacts and integrate the local inequalities. [Synthesis](Synthesis.lean) deduces the mean estimate $0.2488 h_T\le\mathcal L+30\,000\,000$. |
