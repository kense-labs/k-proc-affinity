import std;
import proc_affinity from "..";

fn main() {
    var aff = proc_affinity::AffinitySet { num_cpus: 4, active_mask: 15 };
    var cores: i64 = 0;
    // 01: pin to CPUs 0 and 2 (mask 0b0101 = 5)
    assert(proc_affinity::pin_cpu(aff, 5, cores) == 0 && cores == 2 && aff.active_mask == 5);
    assert(proc_affinity::pinned_count(aff) == 2 && proc_affinity::is_cpu_pinned(aff, 0) && !proc_affinity::is_cpu_pinned(aff, 1) && proc_affinity::first_pinned_cpu(aff) == 0);

    // 02: offline CPU bit (bit 4 = 16) and zero mask rejected
    let rc_off = proc_affinity::pin_cpu(aff, 17, cores);
    assert(rc_off == 2 && aff.active_mask == 5 && proc_affinity::affinity_diagnostic(rc_off) == "affinity mask empty or references offline cpu");
    assert(proc_affinity::pin_cpu(aff, 0, cores) == 2);

    // 03: pin to single CPU 3 (mask 8) & reset
    assert(proc_affinity::pin_single_cpu(aff, 3) == 0 && aff.active_mask == 8 && proc_affinity::first_pinned_cpu(aff) == 3);
    assert(proc_affinity::pin_single_cpu(aff, 4) == 2);
    assert(proc_affinity::reset_affinity(aff) == 0 && aff.active_mask == 15 && proc_affinity::pinned_count(aff) == 4);

    // 04: invalid cpu count diagnostic
    var bad_aff = proc_affinity::AffinitySet { num_cpus: 0, active_mask: 0 };
    let rc_cpu = proc_affinity::pin_cpu(bad_aff, 1, cores);
    assert(rc_cpu == 1 && proc_affinity::affinity_diagnostic(rc_cpu) == "invalid cpu count");
    assert(proc_affinity::first_pinned_cpu(bad_aff) == -1);
    assert(proc_affinity::affinity_diagnostic(0) == "ok");
    print("E2E OK");
}
