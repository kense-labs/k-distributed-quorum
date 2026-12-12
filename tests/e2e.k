import std;
import distributed_quorum from "..";
fn main() {
    let current: u64[3] = [1, 2, 3]; let old: u64[3] = [2, 3, 4]; let stable: u64[>..] = [];
    var log: distributed_quorum::Ack[>..] = []; var last = 6;
    log.push(distributed_quorum::Ack { 1, 4, 8 }); log.push(log[0]); log.push(distributed_quorum::Ack { 2, 3, 10 }); log.push(distributed_quorum::Ack { 5, 4, 10 });
    assert(distributed_quorum::advance(current, stable, log, 4, 4, 7, last) == 3 && last == 6);
    log.push(distributed_quorum::Ack { 2, 4, 7 });
    assert(distributed_quorum::advance(current, old, log, 4, 4, 7, last) == 3 && last == 6);
    log.push(distributed_quorum::Ack { 4, 4, 7 });
    assert(distributed_quorum::advance(current, old, log, 4, 3, 7, last) == 2 && last == 6);
    assert(distributed_quorum::advance(current, old, log, 4, 4, 7, last) == 0 && last == 7);
    log.clear(); assert(distributed_quorum::advance(current, old, log, 5, 5, 8, last) == 3 && last == 7);
    let dup: u64[3] = [1, 1, 2]; var t = distributed_quorum::Tally { .. }; assert(distributed_quorum::has_quorum(dup, stable, log, 5, 8, t) == 1);
    print("E2E OK");
}
