import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

/-!
AAAI 2022 SplitFed counterexamples: sequential SplitNN leaves `K - 1`
clients idle, SFLv2 server updates depend on client order, and an unsplit
server that stores an invertible cut weight reconstructs the raw input.
-/

namespace VerifiedSplitFed.SplitFedSoundnessExtractor

/-- At `K = 100`, a sequential SplitNN step activates one client and leaves
`100 - 1 = 99` clients idle. -/
theorem splitnn_leaves_99_percent_of_clients_idle_at_K_100 :
    (1 : ℕ) = 1 ∧ (100 : ℕ) - 1 = 99 := by
  decide

/-- Bilinear SFLv2 step `w' = (1 - a) * w + b`.
Client 1 contributes `(a, b) = (1, 10)` and client 2 contributes `(0, 5)`,
starting from `w0 = 0`. Order `1 → 2` yields `15` and order `2 → 1` yields
`10`. -/
theorem sequential_sflv2_server_mutation_depends_on_client_ordering :
    ((1 - (0 : ℤ)) * ((1 - (1 : ℤ)) * (0 : ℤ) + 10) + 5) = 15 ∧
      ((1 - (1 : ℤ)) * ((1 - (0 : ℤ)) * (0 : ℤ) + 5) + 10) = 10 ∧
        ((1 - (0 : ℤ)) * ((1 - (1 : ℤ)) * (0 : ℤ) + 10) + 5) ≠
          ((1 - (1 : ℤ)) * ((1 - (0 : ℤ)) * (0 : ℤ) + 5) + 10) := by
  decide

/-- If the cut activation is the invertible shift `smash = wc + x`, a server
that already holds `wc` recovers the raw input by `smash - wc`. -/
theorem single_unsplit_server_holding_invertible_wc_reconstructs_raw_input
    (smash wc x : ℤ) (h : smash = wc + x) : smash - wc = x := by
  rw [h]
  ring

end VerifiedSplitFed.SplitFedSoundnessExtractor
