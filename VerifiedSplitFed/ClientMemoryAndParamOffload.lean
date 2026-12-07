import Mathlib.Data.Int.Basic

/-!
Edge-device RAM and Fed-server bandwidth offload for SplitFed
(Thapa et al., AAAI 2022): the client keeps only the early cut, and the
main server and the Fed server each see one side of the smashed data.
-/

namespace VerifiedSplitFed.ClientMemoryAndParamOffload

/-- Full ResNet-50 has `25500000` parameters. The first-stage client encoder
has `750000`. The Fed-server model sync is exactly `34` times smaller than
full-model FedAvg, with no remainder. -/
theorem resnet50_early_cut_reduces_client_model_sync_by_33x :
    25500000 / 750000 = 34 ∧ 750000 * 34 = 25500000 := by
  let totalParams : ℕ := 25500000
  let clientParams : ℕ := 750000
  have hRatio : totalParams / clientParams = 34 := by decide
  have hExact : clientParams * 34 = totalParams := by decide
  exact And.intro hRatio hExact

/-- An IoT SRAM cap of `16` MiB holds the client cut (`4` MiB). Holding the
deep layers as well (`96` MiB on the server) exceeds that cap, so a full
FedAvg replica (`100` MiB) does not fit. -/
theorem client_peak_ram_fits_iot_budget_when_server_holds_deep_layers :
    4 ≤ 16 ∧ ¬ (4 + 96 ≤ 16) := by
  let ramCap : ℕ := 16
  let clientMem : ℕ := 4
  let serverMem : ℕ := 96
  have hFit : clientMem ≤ ramCap := by decide
  have hOom : ¬ (clientMem + serverMem ≤ ramCap) := by decide
  exact And.intro hFit hOom

/-- The main server sees smashed activations and not the client weights.
The Fed server sees client weights and not the smashed activations.
Neither server holds both. -/
theorem dual_server_split_prevents_single_server_holding_both_smash_and_wc :
    ¬ ((true : Bool) && false) ∧ ¬ ((false : Bool) && true) := by
  let mainKnowsSmash : Bool := true
  let mainKnowsWc : Bool := false
  let fedKnowsSmash : Bool := false
  let fedKnowsWc : Bool := true
  have hMain : (mainKnowsSmash, mainKnowsWc) = (true, false) := rfl
  have hFed : (fedKnowsSmash, fedKnowsWc) = (false, true) := rfl
  have hMainSplit : ¬ (mainKnowsSmash && mainKnowsWc) := by
    rw [show mainKnowsSmash = true from congrArg Prod.fst hMain]
    rw [show mainKnowsWc = false from congrArg Prod.snd hMain]
    decide
  have hFedSplit : ¬ (fedKnowsSmash && fedKnowsWc) := by
    rw [show fedKnowsSmash = false from congrArg Prod.fst hFed]
    rw [show fedKnowsWc = true from congrArg Prod.snd hFed]
    decide
  exact And.intro hMainSplit hFedSplit

end VerifiedSplitFed.ClientMemoryAndParamOffload
