import std;
import proc_affinity from "..";

fn main() {
    var aff = proc_affinity::AffinitySet { num_cpus: 4, active_mask: 15 };
    var cores: i64 = 0;
    // 01: pin to CPUs 0 and 2 (mask 0b0101 = 5)
    assert(proc_affinity::pin_cpu(aff, 5, cores) == 0 && cores == 2 && aff.active_mask == 5);

    // 02: offline CPU bit (bit 4 = 16) and zero mask rejected
    let rc_off = proc_affinity::pin_cpu(aff, 17, cores);
    assert(rc_off == 2 && aff.active_mask == 5 && proc_affinity::affinity_diagnostic(rc_off) == "affinity mask empty or references offline cpu");
    assert(proc_affinity::pin_cpu(aff, 0, cores) == 2);

    // 03: pin to single CPU 3 (mask 8)
    assert(proc_affinity::pin_cpu(aff, 8, cores) == 0 && cores == 1 && aff.active_mask == 8);
    print("E2E OK");
}
