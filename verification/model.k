import std;
import distributed_quorum from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let members: u64[4] = [1, 2, 3, 4]; let old: u64[3] = [3, 4, 5]; let thresholds = [1, 2, 2, 3]; var n = 0;
    for width in 4 { for mask in 32 { for joint in 2 { for kind in 3 {
        var acks: distributed_quorum::Ack[>..] = []; var left = 0; var right = 0;
        for j in 5 {
            let seen = (mask & (1 << j)) != 0;
            let id = (j + 1) as u64;
            if seen {
                if j <= width { left += 1; } if j >= 2 { right += 1; }
                acks.push(distributed_quorum::Ack { id, 2, 7 });
            }
            if kind == 0 { acks.push(distributed_quorum::Ack { id, 1, 9 }); }
            if kind == 1 { acks.push(distributed_quorum::Ack { id, 2, 6 }); }
            if kind == 2 && seen { acks.push(distributed_quorum::Ack { id, 2, 8 }); }
        }
        var t = distributed_quorum::Tally { 77, 88 };
        let rc = distributed_quorum::has_quorum(members[0..width + 1], old[0..joint * 3], acks, 2, 7, t);
        let ok = left >= thresholds[width] && (joint == 0 || right >= 2);
        law(n, ok, rc == 0, if ok { t.current == left && t.outgoing == right * joint } else { t.current == 77 && t.outgoing == 88 }); n += 1;
    } } } }
}
