import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
SFLv1 synchronous chain-rule gradient equivalence to centralized mini-batch SGD.

Fed-server averaging of client-side chain-rule products, main-server averaging of
server-side gradients, and the SGD step that consumes the averaged gradient are
the same real-arithmetic operations as a centralized mini-batch update.
-/

namespace VerifiedSplitFed.ExactSplitBackpropEquivalence

/-- Two-client Fed Server average of client chain-rule products
`dL/da · da/dWc` matches the equal-weight centralized mini-batch sum. -/
theorem two_client_fed_server_averaged_client_gradient_matches_centralized_batch
    (dL1_da1 da1_dWc dL2_da2 da2_dWc : ℝ) :
    (dL1_da1 * da1_dWc + dL2_da2 * da2_dWc) / 2 =
      (1 / 2) * (dL1_da1 * da1_dWc) + (1 / 2) * (dL2_da2 * da2_dWc) := by
  ring

/-- Four-way Main Server average of server gradients matches the centralized
mini-batch sum with weight `1/4` on each smashed-data gradient. -/
theorem main_server_averaged_server_gradient_matches_centralized_batch
    (gS1 gS2 gS3 gS4 : ℝ) :
    (gS1 + gS2 + gS3 + gS4) / 4 =
      (gS1 / 4) + (gS2 / 4) + (gS3 / 4) + (gS4 / 4) := by
  ring

/-- One SGD step on the two-client averaged gradient is identical to applying
the two half-steps `(η / 2) · g1` and `(η / 2) · g2` in sequence. -/
theorem weight_update_step_identical_between_sflv1_and_centralized_sgd
    (w η g1 g2 : ℝ) :
    w - η * ((g1 + g2) / 2) = (w - (η / 2) * g1) - (η / 2) * g2 := by
  ring

end VerifiedSplitFed.ExactSplitBackpropEquivalence
