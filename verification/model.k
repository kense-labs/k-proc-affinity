import std;
import proc_affinity from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for ncpu in 2..5 {
        let limit: u64 = ((1 as u64) << (ncpu as u64)) - 1;
        for m in 0..16 {
            let mu = m as u64;
            var aff = proc_affinity::AffinitySet { num_cpus: ncpu, active_mask: 1 };
            let want = mu != 0 && (mu & (~limit)) == 0;
            var cnt: i64 = -1;
            let rc = proc_affinity::pin_cpu(aff, mu, cnt);
            var ok = true;
            if want {
                if rc != 0 || aff.active_mask != mu || cnt < 1 || cnt > ncpu { ok = false; }
            } else {
                if rc == 0 || aff.active_mask != 1 || cnt != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var aff = proc_affinity::AffinitySet { num_cpus: 4, active_mask: 15 };
    let rc1 = proc_affinity::pin_single_cpu(aff, 2);
    law(k, true, rc1 == 0 && proc_affinity::is_cpu_pinned(aff, 2), proc_affinity::first_pinned_cpu(aff) == 2 && proc_affinity::pinned_count(aff) == 1); k += 1;
    let rc2 = proc_affinity::reset_affinity(aff);
    law(k, true, rc2 == 0, proc_affinity::pinned_count(aff) == 4 && proc_affinity::first_pinned_cpu(aff) == 0); k += 1;
}
