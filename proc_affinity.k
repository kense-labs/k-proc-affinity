namespace proc_affinity;
import std;
import .internal.proc_affinity_core;

struct AffinitySet {
    num_cpus:    i64 = 4,
    active_mask: u64 = 15,
}

inline fn affinity_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid cpu count"; }
    return "affinity mask empty or references offline cpu";
}

inline fn pin_cpu(aff: AffinitySet&, req_mask: u64, pinned_cores: i64&) -> i64 {
    pinned_cores = 0;
    if aff.num_cpus < 1 || aff.num_cpus > 64 {
        return 1;
    }
    let valid_mask = proc_affinity_core::online_mask(aff.num_cpus);
    if req_mask == 0 || (req_mask & (~valid_mask)) != 0 {
        return 2;
    }
    aff.active_mask = req_mask;
    pinned_cores = proc_affinity_core::popcount(req_mask);
    return 0;
}
