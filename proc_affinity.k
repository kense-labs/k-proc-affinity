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

inline fn pin_single_cpu(aff: AffinitySet&, cpu_id: i64) -> i64 {
    if aff.num_cpus < 1 || aff.num_cpus > 64 { return 1; }
    if cpu_id < 0 || cpu_id >= aff.num_cpus { return 2; }
    aff.active_mask = (1 as u64) << (cpu_id as u64);
    return 0;
}

inline fn reset_affinity(aff: AffinitySet&) -> i64 {
    if aff.num_cpus < 1 || aff.num_cpus > 64 { return 1; }
    aff.active_mask = proc_affinity_core::online_mask(aff.num_cpus);
    return 0;
}

inline fn is_cpu_pinned(aff: AffinitySet&, cpu_id: i64) -> bool {
    if cpu_id < 0 || cpu_id >= aff.num_cpus || cpu_id >= 64 { return false; }
    return ((aff.active_mask >> (cpu_id as u64)) & 1) != 0;
}

inline fn pinned_count(aff: AffinitySet&) -> i64 {
    return proc_affinity_core::popcount(aff.active_mask);
}

inline fn first_pinned_cpu(aff: AffinitySet&) -> i64 {
    if aff.active_mask == 0 { return -1; }
    var m = aff.active_mask;
    var idx: i64 = 0;
    while (m & 1) == 0 {
        m >>= 1;
        idx += 1;
    }
    return idx;
}
