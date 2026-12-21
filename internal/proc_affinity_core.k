namespace proc_affinity_core;
import std;

inline fn online_mask(n_cpus: i64) -> u64 {
    if n_cpus >= 64 { return 0xffffffffffffffff; }
    return ((1 as u64) << (n_cpus as u64)) - 1;
}

inline fn popcount(m: u64) -> i64 {
    var v = m;
    var c: i64 = 0;
    while v != 0 {
        c += (v & 1) as i64;
        v >>= 1;
    }
    return c;
}
