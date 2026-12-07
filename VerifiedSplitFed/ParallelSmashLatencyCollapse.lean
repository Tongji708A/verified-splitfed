import Mathlib.Data.Int.Basic

/-!
Parallel cut-layer wall-clock collapse of SplitFed (Thapa et al., AAAI 2022)
over sequential SplitNN.
-/

namespace VerifiedSplitFed.ParallelSmashLatencyCollapse

/-- Sequential SplitNN epoch latency is `K` client–server passes.
Parallel SplitFed is one cut-layer pass plus aggregation. The aggregation
budget `tAgg < (K - 1) * (tClient + tServer)` (with `1 ≤ K`) makes the
parallel epoch strictly shorter. -/
theorem parallel_splitfed_beats_sequential_splitnn_for_all_K_gt_1
    (K tClient tServer tAgg : ℕ)
    (hK : 1 ≤ K)
    (hAgg : tAgg < (K - 1) * (tClient + tServer)) :
    (tClient + tServer) + tAgg < K * (tClient + tServer) := by
  have hStep :
      (tClient + tServer) + tAgg <
        (tClient + tServer) + (K - 1) * (tClient + tServer) :=
    Nat.add_lt_add_left hAgg (tClient + tServer)
  have hDist :
      (tClient + tServer) + (K - 1) * (tClient + tServer) =
        K * (tClient + tServer) := by
    let s : ℕ := tClient + tServer
    show s + (K - 1) * s = K * s
    calc
      s + (K - 1) * s = 1 * s + (K - 1) * s := by rw [Nat.one_mul]
      _ = (1 + (K - 1)) * s := by rw [Nat.add_mul]
      _ = K * s := by
        have hCancel : 1 + (K - 1) = K := by omega
        rw [hCancel]
  rw [← hDist]
  exact hStep

/-- One hundred hospitals: SplitNN takes `5000` ms per global step and
SplitFed takes `60` ms, an integer speedup of `83`. -/
theorem hundred_hospital_epoch_achieves_83x_wallclock_speedup :
    100 * (20 + 30) = 5000 ∧
    (20 + 30) + 10 = 60 ∧
    5000 / 60 = 83 := by
  decide

/-- A client that trains only the cut prefix does strictly less work than a
full FedAvg client whenever the server-side remainder has positive FLOPs. -/
theorem client_cut_layer_flops_strictly_less_than_full_fedavg_flops
    (fClientCut fServerRest : ℕ)
    (hRest : 0 < fServerRest) :
    fClientCut < fClientCut + fServerRest := by
  omega

end VerifiedSplitFed.ParallelSmashLatencyCollapse
