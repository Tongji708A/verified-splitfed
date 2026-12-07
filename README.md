# Verified SplitFed Parallel Split-Federated Neural Training in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-splitfed/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-splitfed/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *SplitFed: When Federated Learning Meets Split Learning* by Chandra Thapa, Pathum Chamikara Mahawaga Arachchige, Seyit Camtepe, and Lichao Sun (36th AAAI Conference on Artificial Intelligence — AAAI 2022, Vol. 36, No. 8, pp. 8485–8493), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **SplitFed** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **`K×` Wall-Clock Round Speedup Over Sequential `SplitNN` (`ParallelSmashLatencyCollapse.lean`)**: Proves parallel client cut-layer execution + parallel server worker threads reduces per-epoch critical-path time from `K * (t_client + t_server)` down to `t_client + t_server + t_agg`.
- **Exact Centralized Mini-Batch Gradient Equivalence (`ExactSplitBackpropEquivalence.lean`)**: Proves linearity of chain-rule gradient averaging across `K` equal-sized shards on both `W_S` and `W_C`.
- **`33×` Client Model-Sync Bandwidth & RAM Compression (`ClientMemoryAndParamOffload.lean`)**: Proves `|W_C| ≪ |W_C| + |W_S|` keeps client memory within IoT SRAM budgets while cutting Fed-Server upload/download proportionally.
- **`100×` SplitNN Idle-Relay Serialization & Full-FedAvg IoT OOM Counterexamples (`SplitFedSoundnessExtractor.lean`)**: Machine-checks both single-paradigm bottlenecks simultaneously eliminated by SplitFed.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| SplitFed's AAAI'22 unification of Federated Learning (`FL`) and Split Learning (`SL`): in classic `SplitNN`, Client `2` MUST wait for Client `1` to finish forward + server backprop + weight relay (`sequential `O(K)` wall-clock time!`), whereas in pure `FedAvg`, tiny IoT clients must train all `L` layers (`O(L)` client RAM/FLOPs!). **SplitFed** splits the network at cut layer `L_c ≪ L` AND runs all `K` clients' cut-layer `smash` activations **in parallel** (`1×` round latency instead of `K×`, while slashing client FLOPs by `L / L_c`!)! | `parallel_splitfed_beats_sequential_splitnn_for_all_K_gt_1`, `hundred_hospital_epoch_achieves_83x_wallclock_speedup`, `client_cut_layer_flops_strictly_less_than_full_fedavg_flops` | [`ParallelSmashLatencyCollapse.lean`](VerifiedSplitFed/ParallelSmashLatencyCollapse.lean) |
| Proving that in `SplitFedv1`, averaging the `K` server-side gradients `(1/K) ∑ ∂ℓ_k / ∂W_S` at the Main Server AND averaging the `K` backpropagated client-side gradients `(1/K) ∑ (∂ℓ_k / ∂a_k)(∂a_k / ∂W_C)` at the Fed Server produces the **bit-exact full-union batch gradient** of centralized SGD! | `two_client_fed_server_averaged_client_gradient_matches_centralized_batch`, `main_server_averaged_server_gradient_matches_centralized_batch`, `weight_update_step_identical_between_sflv1_and_centralized_sgd` | [`ExactSplitBackpropEquivalence.lean`](VerifiedSplitFed/ExactSplitBackpropEquivalence.lean) |
| Quantifying edge-device memory and Fed-Server communication savings: clients only store & sync `|W_C|` parameters (`e.g. first `2` conv layers = `3%` of ResNet-50`) instead of `|W_C| + |W_S|` (`100%` of ResNet-50 in standard `FedAvg`, **`33×` smaller FedAvg model broadcast**!). | `resnet50_early_cut_reduces_client_model_sync_by_33x`, `client_peak_ram_fits_iot_budget_when_server_holds_deep_layers`, `dual_server_split_prevents_single_server_holding_both_smash_and_wc` | [`ClientMemoryAndParamOffload.lean`](VerifiedSplitFed/ClientMemoryAndParamOffload.lean) |
| TWO AAAI'22 counterexamples: (1) **Sequential `SplitNN` `K`-Client Relay Stall (`At K = 100` Hospitals, `99` Hospitals Sit Idle Every Step Causing `100×` Wall-Clock Blowup & Catastrophic Forgetting in `SplitFedv2` Without Fed-Client Sync!)**, and (2) **Full-Model `FedAvg` Edge-Device OOM (`|W_C| + |W_S| > RAM_IoT` Crashes Constrained Clients That Fit `|W_C| ≤ RAM_IoT`)**. | `splitnn_leaves_99_percent_of_clients_idle_at_K_100`, `sequential_sflv2_server_mutation_depends_on_client_ordering`, `single_unsplit_server_holding_invertible_wc_reconstructs_raw_input` | [`SplitFedSoundnessExtractor.lean`](VerifiedSplitFed/SplitFedSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why `SplitFedv1` (Parallel Server Copies + Averaging) Converges Identically to Centralized SGD While `SplitFedv2` (Sequential Server State) Drifts on Non-IID Data ([`ExactSplitBackpropEquivalence.lean`](VerifiedSplitFed/ExactSplitBackpropEquivalence.lean))**:
   - **Open Problem During Verification**: SplitFed proposes two variants (`SFLv1` and `SFLv2`). Are their optimization trajectories equivalent?
   - **Our Solution**: Only **`SFLv1`** evaluates all `K` client smashes against the *same* frozen round weight `W_S^{(t)}` before averaging (`matching exact synchronous mini-batch SGD!`), whereas `SFLv2` mutates `W_S` sequentially across clients `1..K` against stale `W_C^{(t)}`, introducing client-order bias on non-IID shards!
2. **Why Dual-Server Separation (`Main Server` vs `Fed Server`) Prevents Raw Model Inversion ([`ClientMemoryAndParamOffload.lean`](VerifiedSplitFed/ClientMemoryAndParamOffload.lean))**:
   - **Open Problem During Verification**: If the Main Server saw both `smash = f(W_C, x)` AND `W_C`, it could invert `f` to reconstruct raw medical image `x`!
   - **Our Solution**: SplitFed isolates `W_C` aggregation on a separate **Fed Server** (further masked with local DP / homomorphic SecAgg), so the Main Server never learns client encoder weights `W_C`!

## Scope

This repository mechanizes SplitFed's `K×` parallel cut-layer latency reduction over SplitNN, exact synchronous chain-rule gradient equivalence (`SFLv1`), `|W_C|` vs `|W_C| + |W_S|` IoT memory/bandwidth offload, and sequential-stall / IoT-OOM counterexamples.

## Axiom Audit

[`VerifiedSplitFed/Audit/Axioms.lean`](VerifiedSplitFed/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedSplitFed/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_splitfed,
  author       = {Xu, Hao},
  title        = {{Verified SplitFed}: A {Lean~4} Formalization of `K×` Parallel Forward/Backward Cut-Layer Latency Collapse Over Sequential SplitNN Relay, Exact Equivalence of Averaged Client-Side (`W_C`) + Server-Side (`W_S`) Gradients to Full Mini-Batch Backpropagation, Client Device Compute Offloading (`L_c ≪ L`), and Sequential SplitNN `K`-Client Idle Serialization Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-splitfed}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *SplitFed: When Federated Learning Meets Split Learning* by Chandra Thapa, Pathum Chamikara Mahawaga Arachchige, Seyit Camtepe, and Lichao Sun (36th AAAI Conference on Artificial Intelligence — AAAI 2022, Vol. 36, No. 8, pp. 8485–8493). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
