import Compression
import Criterion
import Profile
import Local
import MarkDenominator
import Newton
import Vandermonde
import Polygon
import Hull
import Mahler
import Gauss
import ThreePlaces
import Envelope
import Strip
import Long
import Fibre
import Swept
import Decimal
import Infinite
import Seams
import IntegerBox
import Tree
import Boxes
import Five
import Slab
import Ratios
import Short
import Digits
import Range
import AtOne
import Inertia
import Ramification
import Dominance
import Places
import Valuations
import Global
import Tests
import SieveLog
import Dyadic
import Slope
import Entropy
import Kernel
import ArithCharge
import Bands
import LayerSums
import Budget
import Frequencies
import Joint
import Contact
import Transfer
import Signals
import Readings
import Heights
import Unfolding
import Masses
import Densities
import Jets
import Brackets
import Coupled
import Slots
import Offsets
import Linking
import Towers
import Synthesis
import Losses
import Applied
import Word
import Blocks
import TenPart
import Changes
import Convert
import Coefficients
import Factors
import Invariant
import Ratio
import Selection
import IntegerProduct
import Factorization
import Reduction
import Suffix
import Widths
import Cost
import Tent
import Lattice
import Screen

/- Run #print axioms on the main declarations of this collection.
   The final conditional reduction retains its arithmetic and
   analytic hypotheses. See Word.Remaining and Word.Evidence. -/
#print axioms Kashihara.Runs.polynomial_survives
#print axioms Kashihara.energy_transfer
#print axioms Kashihara.Newton.area_estimate
#print axioms Kashihara.Vandermonde.archimedean
#print axioms Kashihara.Vandermonde.ramification
#print axioms Kashihara.orbit_bound
#print axioms Kashihara.pade_divisibility
#print axioms Kashihara.Marks.pade_coprime
#print axioms Kashihara.Marks.denominator_bound
#print axioms Kashihara.two_layers
#print axioms Kashihara.Local.cover_norms
#print axioms Kashihara.Local.log_contact
#print axioms Kashihara.Local.weight_sum
#print axioms Kashihara.Local.flag_mass
#print axioms Kashihara.Local.one_layer
#print axioms Kashihara.Profile.gain_eval
#print axioms Kashihara.Profile.stability
#print axioms Kashihara.Profile.deduction
#print axioms Kashihara.integrated
#print axioms Kashihara.area_criterion
#print axioms Kashihara.grid_rejection
#print axioms Kashihara.Polygon.rectangle
#print axioms Kashihara.Polygon.support_path
#print axioms Kashihara.Polygon.path_area
#print axioms Kashihara.Polygon.arch_bound
#print axioms Kashihara.Polygon.finite_bound
#print axioms Kashihara.Polygon.gauss_total
#print axioms Kashihara.Polygon.residual_bound
#print axioms Kashihara.Polygon.three_places
#print axioms Kashihara.Polygon.sheared
#print axioms Kashihara.Polygon.strip
#print axioms Kashihara.suffix_rejection
#print axioms Kashihara.Screen.grouped
#print axioms Kashihara.Screen.prime_reduction
#print axioms Kashihara.Screen.binary_exclusion
#print axioms Kashihara.Lattice.long_cut
#print axioms Kashihara.Lattice.long_positions
#print axioms Kashihara.Lattice.fibre_bound
#print axioms Kashihara.Lattice.swept_volume
#print axioms Kashihara.Lattice.decimal_threshold
#print axioms Kashihara.Lattice.decimal_long
#print axioms Kashihara.Lattice.infinite_long
#print axioms Kashihara.Lattice.long_seams
#print axioms Kashihara.Short.corners
#print axioms Kashihara.Short.all_boxes
#print axioms Kashihara.Short.five
#print axioms Kashihara.Short.slab
#print axioms Kashihara.Short.ratio_eq
#print axioms Kashihara.Short.short_seams
#print axioms Kashihara.Decimal.slot_seams
#print axioms Kashihara.Decimal.rounding
#print axioms Kashihara.Decimal.common_properties
#print axioms Kashihara.Decimal.every_rotation
#print axioms Kashihara.Widths.tent_estimate
#print axioms Kashihara.Widths.cross_section
#print axioms Kashihara.Widths.dimensions
#print axioms Kashihara.Widths.volume
#print axioms Kashihara.Widths.contradiction
#print axioms Kashihara.Widths.large_width

#print axioms Kashihara.AtOne.gauss_at_one
#print axioms Kashihara.AtOne.orbit_value
#print axioms Kashihara.AtOne.congruence
#print axioms Kashihara.Inertia.good_prime
#print axioms Kashihara.Inertia.radical
#print axioms Kashihara.Inertia.average
#print axioms Kashihara.Dominance.splitting
#print axioms Kashihara.Decimal.Certificate.arch
#print axioms Kashihara.Places.energy_sum
#print axioms Kashihara.Places.selected
#print axioms Kashihara.Places.sum_nu
#print axioms Kashihara.Places.content_bound
#print axioms Kashihara.Places.FiniteForm.total_eq
#print axioms Kashihara.Places.full_energy
#print axioms Kashihara.Places.full_height
#print axioms Kashihara.SieveLog.dyadic
#print axioms Kashihara.SieveLog.count
#print axioms Kashihara.SieveLog.combine
#print axioms Kashihara.SieveLog.expand
#print axioms Kashihara.SieveLog.truncation
#print axioms Kashihara.Tests.slope
#print axioms Kashihara.Tests.slope_upper
#print axioms Kashihara.Kernel.gaps
#print axioms Kashihara.Kernel.majorize
#print axioms Kashihara.Kernel.Bands.arch
#print axioms Kashihara.Charge.psi_le
#print axioms Kashihara.Charge.K_le
#print axioms Kashihara.Kernel.Bands.bound
#print axioms Kashihara.Tests.integers
#print axioms Kashihara.Tests.H_sum
#print axioms Kashihara.Tests.layer_sum
#print axioms Kashihara.Tests.mass_le
#print axioms Kashihara.Tests.moment_le
#print axioms Kashihara.Tests.B_bound
#print axioms Kashihara.Tests.budget
#print axioms Kashihara.Tests.partition
#print axioms Kashihara.Tests.parameter_bounds
#print axioms Kashihara.Tests.valid
#print axioms Kashihara.Tests.mean
#print axioms Kashihara.Joint.all_zero
#print axioms Kashihara.Joint.layer
#print axioms Kashihara.Joint.double
#print axioms Kashihara.Joint.simultaneous
#print axioms Kashihara.Joint.shifted
#print axioms Kashihara.Joint.correction
#print axioms Kashihara.Spectral.Weights.shift_sum
#print axioms Kashihara.Spectral.charge_eq
#print axioms Kashihara.Spectral.Volumes.transfer
#print axioms Kashihara.Spectral.second_bound
#print axioms Kashihara.Spectral.read_le
#print axioms Kashihara.Spectral.Denoms.cost
#print axioms Kashihara.Spectral.Rows.analytic
#print axioms Kashihara.Spectral.Cover.parametrization
#print axioms Kashihara.Spectral.Cover.height
#print axioms Kashihara.Spectral.Heights.cover
#print axioms Kashihara.Spectral.Heights.weights
#print axioms Kashihara.Spectral.Flags.line
#print axioms Kashihara.Spectral.stable
#print axioms Kashihara.Spectral.endpoints
#print axioms Kashihara.Spectral.span
#print axioms Kashihara.Spectral.unpack
#print axioms Kashihara.Spectral.factor_sum
#print axioms Kashihara.Spectral.count_integral
#print axioms Kashihara.Spectral.combined_integral
#print axioms Kashihara.Spectral.combine_eq
#print axioms Kashihara.Joint.divide_pair
#print axioms Kashihara.Joint.first_size
#print axioms Kashihara.Joint.cancelled
#print axioms Kashihara.Joint.next_size
#print axioms Kashihara.Joint.Columns.bound
#print axioms Kashihara.Spectral.predicted_change
#print axioms Kashihara.Spectral.Frame.read
#print axioms Kashihara.Spectral.approximate
#print axioms Kashihara.Spectral.Block.sum
#print axioms Kashihara.Spectral.close
#print axioms Kashihara.Spectral.Groups.bound
#print axioms Kashihara.Spectral.slots_sum
#print axioms Kashihara.Spectral.both_fees
#print axioms Kashihara.Spectral.relevant
#print axioms Kashihara.Spectral.Contacts.equal_bound
#print axioms Kashihara.Spectral.Contacts.later_bound
#print axioms Kashihara.Spectral.Towers.isolated
#print axioms Kashihara.Spectral.Towers.aligned
#print axioms Kashihara.Spectral.Towers.shifted
#print axioms Kashihara.Spectral.Towers.terms
#print axioms Kashihara.Spectral.Family.data
#print axioms Kashihara.Spectral.Family.estimate
#print axioms Kashihara.Losses.Orbits.bound
#print axioms Kashihara.Losses.mean_bound
#print axioms Kashihara.Applied.incompatible
#print axioms Kashihara.Applied.all_large
#print axioms Kashihara.Word.length
#print axioms Kashihara.Word.Occurs.split
#print axioms Kashihara.Word.valuation
#print axioms Kashihara.Word.early_table
#print axioms Kashihara.Word.ten_part
#print axioms Kashihara.Word.actual
#print axioms Kashihara.Word.changes
#print axioms Kashihara.Word.interval
#print axioms Kashihara.Word.sparse_formula
#print axioms Kashihara.Word.clear
#print axioms Kashihara.Word.identify
#print axioms Kashihara.Word.sparse_value
#print axioms Kashihara.Word.Factors.eval
#print axioms Kashihara.Word.Factors.size_le
#print axioms Kashihara.Word.Factors.size_pos
#print axioms Kashihara.Integers.factor
#print axioms Kashihara.Word.eval_zero
#print axioms Kashihara.Word.eval_unit
#print axioms Kashihara.Word.factorization
#print axioms Kashihara.Word.Primitive.separable
#print axioms Kashihara.Word.Primitive.degree
#print axioms Kashihara.Word.Factors.divides
#print axioms Kashihara.Places.invariant_reindex
#print axioms Kashihara.Places.distinct_of_product
#print axioms Kashihara.Places.permuted
#print axioms Kashihara.Places.rational
#print axioms Kashihara.Places.rat_local
#print axioms Kashihara.Places.rat_product
#print axioms Kashihara.Places.logdet
#print axioms Kashihara.Places.inv_log
#print axioms Kashihara.Places.Roots.ultra
#print axioms Kashihara.Places.Roots.product
#print axioms Kashihara.Places.Roots.selected
#print axioms Kashihara.Word.reduce_large
#print axioms Kashihara.Word.exclusion
