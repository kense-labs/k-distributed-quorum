namespace distributed_quorum;
import std;
struct Ack { id: u64, term: i64, index: i64 }
struct Tally { current: i64 = 0, outgoing: i64 = 0 }
inline fn quorum_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "quorum reached"; } if rc == 1 { return "invalid membership"; } if rc == 2 { return "invalid log position or acknowledgement"; } return "no majority";
}
inline fn valid(ids: const u64[:]) -> bool {
    if ids.len > 128 { return false; }
    for i in ids.len { let v = ids[i]; if v == 0 { return false; } for j in i { if v == ids[j] { return false; } } } return true;
}
inline fn votes(ids: const u64[:], acks: const Ack[:], term: i64, index: i64) -> i64 {
    var count = 0;
    for member in ids {
        for a in acks {
            if a.id == member && a.term == term && a.index >= index { count += 1; break; }
        }
    }
    return count;
}
// Each configuration contains voters only. Empty outgoing means stable membership.
inline fn has_quorum(current: const u64[:], outgoing: const u64[:], acks: const Ack[:], term: i64, index: i64, out: Tally&) -> i64 {
    if current.len == 0 || !valid(current) || !valid(outgoing) { return 1; }
    if term < 1 || index < 1 || acks.len > 4096 { return 2; }
    for a in acks { if a.id == 0 || a.term < 1 || a.term > term || a.index < 0 { return 2; } }
    let a = votes(current, acks, term, index); let b = votes(outgoing, acks, term, index);
    if a * 2 <= current.len || (outgoing.len != 0 && b * 2 <= outgoing.len) { return 3; }
    out = Tally { a, b }; return 0;
}
inline fn advance(current: const u64[:], outgoing: const u64[:], acks: const Ack[:], term: i64, entry_term: i64, index: i64, committed: i64&) -> i64 {
    if committed < 0 || index <= committed || term != entry_term { return 2; }
    var t = Tally { .. }; let rc = has_quorum(current, outgoing, acks, term, index, t); if rc == 0 { committed = index; } return rc;
}
